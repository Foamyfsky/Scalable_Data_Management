Overall Review Map:
flowchart TD
    A[Data Model / Workload] --> B[Physical Storage]
    B --> C[Index / Access Method]
    C --> D[Query Processing]
    D --> E[Query Optimisation]
    E --> F[Physical Operators: Scan / Join / Sort / Aggregate]
    F --> G[Distributed Execution]
    G --> H[Platform Choice: PostgreSQL / Spark / Hadoop / Flink / MongoDB]

|Priority|Topic|Why important|
|---|---|---|
|1|Distributed data + NoSQL + platforms|Sample exam Q5 has 23/80 marks.|
|2|Index choices|Sample exam Q3 has 15/80 marks and tests judgement, not only definitions.|
|3|Query optimisation + query plan|Sample exam Q4 has 15/80 marks.|
|4|Storage + buffer + physical organisation|Q1 tests calculation and physical understanding.|
|5|External sorting + join algorithms|Q2 is only 5 marks, but formulas are easy marks.|
|6|Review MCQ concepts|Q6 checks precise definitions: cost-based optimisation, synchronous replication, HDFS, stream processing.|
DBMS Structure and Query Plan
flowchart TD
    SQL[SQL Query] --> Parser[Parser]
    Parser --> Logical[Logical Plan / Relational Algebra]
    Logical --> Optimizer[Optimizer]
    Optimizer --> Physical[Physical Query Plan]
    Physical --> Executor[Plan Executor]
    Executor --> Operators[Scan / Join / Sort / Aggregate]
    Operators --> Access[Index / Heap / File Access]
    Access --> Buffer[Buffer Manager]
    Buffer --> Disk[Disk / SSD / Storage]
Core query-processing questions: how the query is ***represented internally***, how it is ***optimised*,** and how it is ***executed***.
### What is a query plan?

A **query plan** is the DBMS’s concrete execution strategy for a SQL query.

Example SQL:
```
SELECT e.name, b.building
FROM Employee e, Dept d, Building b
WHERE e.dept_id = d.id  AND d.bldg_id = b.id  AND e.sal > 10000;
```
Logical meaning:
```
Filter employees by salary
Join Employee with Dept AND Join result with Building
Project name and building
```
Physical plan choices:
```
Should Employee be scanned sequentially or by salary index?
Should the join use nested-loop, index nested-loop, hash join, or sort-merge join?
Should Dept or Building be joined first?
Should intermediate results be materialised or pipelined?
```
### Optimizer: what it actually needs

A cost-based optimizer needs:

|Statistic|Used for|
|---|---|
|Number of tuples|Estimate scan and join size|
|Number of pages|Estimate I/O cost|
|Distinct values|Estimate selectivity|
|Histograms|Better range predicate estimates|
|Index height / leaf pages|Estimate index scan cost|
|Clustering factor|Estimate whether index access becomes random I/O|

Core heuristic rules:

|Rule|Reason|
|---|---|
|Push selections early|Reduce number of tuples|
|Push projections early|Reduce tuple width|
|Join smaller / more selective relations earlier|Reduce intermediate result size|
|Avoid unnecessary sorting|Sorting is expensive unless needed for ORDER BY, GROUP BY, merge join, or duplicate removal|
## Physical Storage and Buffer Management

Physical storage is about how logical rows become bytes on pages.
flowchart TD
    Tuple[Tuple / Record] --> Page[Page]
    Page --> File[Data File]
    File --> Buffer[Buffer Pool]
    Buffer --> Disk[Disk / SSD]

| Concept        | Meaning                                                             | Exam use                                        |
| -------------- | ------------------------------------------------------------------- | ----------------------------------------------- |
| Tuple / record | Physical representation of one row                                  | Storage size calculation                        |
| Page           | Fixed-size storage block                                            | Page count / I/O cost                           |
| Slotted page   | Page layout with slot directory pointing to variable-length records | Handles deletion and variable-length attributes |
| Buffer pool    | In-memory cache of disk pages                                       | Explains why DBMS manages pages itself          |
| Dirty page     | Modified page not yet written back                                  | Recovery and write-back logic                   |
| Pin count      | Number of active users of a page                                    | Prevents eviction                               |
Slotted page architecture:
- **Insertions:** When a new row is added, it is written at the end of the free space, and a new slot is appended to the slot array pointing to it.
- **Deletions:** If a row is deleted, the database simply removes its slot and nullifies the pointer. The space is reclaimed, and a simple memory compaction can be triggered to merge remaining data.
- **Updates:** If a row's size changes, it can be moved to a new memory location within the page, and only the 2-byte slot offset needs to be updated.
- **No Broken References:** External references (like a Record ID or Tuple ID pointing to a `Page ID` + `Slot Number`) remain valid even if the actual data shifts around inside the page.
![[Pasted image 20260614025548.png]]
**To minimize the number of times we have to move data back and forth**:
- **External sorting** is a class of sorting algorithms used when the dataset is too large to fit entirely in the computer's main memory (RAM). It handles **massive** amounts of data by processing it in ==smaller, manageable chunks==

The Sorting Phase (Run Generation)
- Data is read into the main memory in blocks (or chunks) that fit within the available RAM.
==Q: How many initial runs will be generated in the initital sort phase?==
A: $[N/B]$, where N=Database Pages, B=RAM Buffers
- Each block of data is sorted using a standard, fast internal sorting algorithm like **Quicksort** or **Mergesort**.
==Q:How many merge passes will the external merge sort algorithm need?
=>how many times do we have to divide by B-1 to get down to 1 final run?==
A: $[\log_{B-1}(N/B)]$
B-1 as input tray--->We have $B$ buffers on our desk. We reserve **1 buffer** as the output tray to *write data back to the disk*
-->we can pull the top book from $B-1$ different runs at the same time and merge them
- The now-sorted chunks (called **runs**) are written back to slower, secondary storage devices like hard drives or SSDs
==Q:How much total I/O will the sort perform including the cost of writing the output?==
A: $2*N([\log_{B-1}(N/B)]+1)$, where the log term is "The merge passes", the 1 is the initial sort, hence what's inside the parenthesis is the total num of pass.
**I/O per pass:** $2N$ (This accounts for $N$ reads AND $N$ writes)

The Merging Phase
- The algorithm reads the initial sorted runs back into memory.
- It uses a **K-way merge** strategy (combining multiple sorted runs at once) to merge them into larger, continuously sorted runs.
- This process is repeated in passes over multiple stages until all chunks have been combined into a single, completely sorted file.

### Formula pattern for storage questions

For one record:

```
record size =record header+ attribute directory+ stored non-null attributes
```

For pages:

```
usable page space = page size - page headerrecords per page = floor(usable page space / (record size + slot pointer size))pages needed = ceil(number of records / records per page)
```

## Indexes: What They Are and When to Use Them

An index is an auxiliary access structure. It stores ==search keys== plus ==pointers==, so the DBMS can avoid scanning the whole table.

flowchart TD
    Query[WHERE / JOIN / ORDER BY condition] --> Selectivity{Selective?}
    Selectivity -- Low selectivity / many rows --> Scan[Sequential Scan may be better]
    Selectivity -- High selectivity / few rows --> Index[Index likely useful]
    Index --> Type{Condition type}
    ==Type -- Equality --> Hash[Hash Index]==
    ==Type -- Range / Order --> BTree[B+ Tree]==
    ==Type -- Low-cardinality boolean combination --> Bitmap[Bitmap Index]==

| Index              | How it works                                                                           | Best for                                                             | Weakness                                                                           |
| ------------------ | -------------------------------------------------------------------------------------- | -------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| B+ tree            | Balanced tree; internal nodes guide search; leaves store sorted entries and are linked | Equality, range, ORDER BY, prefix search, join key lookup            | Extra storage and update cost; unclustered range scans can be worse than full scan |
| Hash index         | Hash function maps key to bucket                                                       | Equality lookup: `WHERE id = ?`                                      | No range query, no ordering, bad with skew/collisions                              |
| Extensible hashing | Uses directory with hash-prefix depth; splits buckets dynamically                      | Dynamic equality workloads                                           | Directory overhead                                                                 |
| Linear hashing     | Splits buckets gradually without global directory                                      | Dynamic equality workloads with better space usage                   | More complex lookup due to split pointer / overflow handling                       |
| Bitmap index       | One bit-vector per distinct value                                                      | Low-cardinality columns, analytical filtering, `AND/OR` combinations | Bad for high-cardinality and frequent updates                                      |
| Clustered index    | Table rows physically ordered close to index order                                     | Range scans, locality-sensitive queries                              | Usually only one; updates may be expensive                                         |
| Unclustered index  | Index points to heap rows scattered across pages                                       | Selective lookup                                                     | Many random I/Os when many rows qualify                                            |
| Covering index     | Index contains all needed columns                                                      | Index-only scan                                                      | Larger index; more update overhead                                                 |
### B+ tree: what is improved?

B+ tree improves:

```
Full table scan: O(N pages)
B+ tree lookup: O(tree height + matching leaf/data pages)
```

Speciality:
- Keeps keys sorted.
- Supports range scan by walking linked leaf pages.
- Handles insertion/deletion dynamically.
- Useful for `WHERE salary > 100000`, `ORDER BY salary`, `BETWEEN`, and join lookups.
Important exam trap:
An index is not always better. The sample exam explicitly says an **unclustered B+ tree** on `sal` may be worse than a file scan when many records satisfy `sal > 100000`, because each matching entry may require a separate data-page I/O.

### Composite index rule

For:

```
WHERE floor = 10 AND budget < 15000
```

Good index:

```
B+ tree on (floor, budget)
```

Reason:

- `floor = 10` is equality.
- `budget < 15000` is range.
- Put equality attributes first, range attribute last.

With index-only scan support, add selected output columns:

```
B+ tree on (floor, budget, did)
```

The sample exam gives this exact idea.

---

## Join Algorithms

A join ==combines tuples from two relations== according to a condition.

### Main join algorithms

|Join algorithm|How it works|Use when|Weakness|
|---|---|---|---|
|Simple nested-loop join|For each tuple/page in outer, scan inner|Very small data or fallback|Very expensive|
|Block nested-loop join|Use memory buffers to process outer blocks|No useful index; one table smaller|Still scans inner repeatedly|
|Index nested-loop join|For each outer tuple, probe index on inner join key|Outer is small, inner has index|Bad if many outer tuples|
|Sort-merge join|Sort both inputs on join key, then merge|Inputs already sorted or sorting useful later|Sorting cost|
|Hash join|Partition/build/probe by join key|Large equi-joins|Not for non-equi joins; sensitive to skew/memory|

### Internal vs external join

|Type|Meaning|
|---|---|
|Internal join|Required data structures fit in memory, e.g. hash table fits in RAM|
|External join|Data is larger than memory, so the algorithm writes partitions/runs to disk|

The point is not just “implementing join.” The point is reducing:

```
disk I/O + memory pressure + intermediate result size
```

For distributed systems, also reduce:

```
network shuffle + data skew + remote reads
```

## Sorting and External Sorting

Sorting is needed for:

- `ORDER BY`
- `GROUP BY`
- duplicate elimination
- sort-merge join
- some aggregation strategies

### Internal vs external sort

| Type          | Meaning                     | Example                              |
| ------------- | --------------------------- | ------------------------------------ |
| Internal sort | Data fits in memory         | Sort array/table in RAM              |
| External sort | Data does not fit in memory | External merge sort using disk pages |
flowchart TD
    A[Input table: N pages] --> B[Initial run generation]
    B --> C[Sort each B-page chunk in memory]
    C --> D[Write sorted runs]
    D --> E[Merge B-1 runs per pass]
    E --> F{One run left?}
    F -- No --> E
    F -- Yes --> G[Sorted output]
Important formulas:

```
Initial runs = ceil(N / B)Merge passes = ceil(log_{B-1}(ceil(N / B)))Total I/O including output = 2N × (merge passes + 1)
```

Sample exam Q2 gives `N = 250,000 pages`, `B = 250 buffers`, so:

```
Initial runs = 250000 / 250 = 1000Merge passes = ceil(log_249 1000) = 2Total I/O = 2 × 250000 × (2 + 1) = 1,500,000
```

## Distributed Data: Partitioning, Sharding, Replication

Distributed data means the logical dataset is stored across multiple machines/sites.

![[Pasted image 20260612190519.png]]

| Method                     | How it works           | Best for                               | Risk                  |
| -------------------------- | ---------------------- | -------------------------------------- | --------------------- |
| Hash partitioning          | `hash(key) mod nodes`  | Equality lookup, balanced distribution | Bad for range queries |
| Range partitioning         | Split by value ranges  | Range queries, ordered data            | Skew/hot ranges       |
| List/location partitioning | Split by category/site | Locality, regional data                | Uneven partition size |
| Vertical partitioning      | Split columns          | Column-specific access                 | Reconstruction joins  |
Exam-style answer pattern:

```
Choose partitioning based on query predicates.
Use hash for point/equality queries.
Use range for range queries.
Consider update frequency before replication.
High update frequency -> low replication.
Read-heavy stable data -> more replication.
```

| Type                     | Meaning                                       | Advantage                       | Cost                                            |
| ------------------------ | --------------------------------------------- | ------------------------------- | ----------------------------------------------- |
| Synchronous replication  | All replicas updated before commit            | Strong consistency              | Slower writes, lower availability under failure |
| Asynchronous replication | Primary commits first, replicas updated later | Better performance/availability | Temporary inconsistency                         |
| Primary-copy             | One primary handles updates                   | Simpler consistency             | Primary bottleneck                              |
| Update-anywhere          | Any replica can accept updates                | Flexible                        | Conflict resolution needed                      |
## Distributed Joins and Sorting

Distributed systems add one more cost dimension:

```
network I/O
```

### Distributed join types

|Join type|How it works|Use when|
|---|---|---|
|Local replicated join|Small reference table replicated to every node|Dimension table small and stable|
|Broadcast join|Send small/filtered table to all nodes|One side small after filtering|
|Shuffle/hash join|Repartition both relations by join key|Large equi-join|
|Fragment-and-replicate join|Split both inputs and replicate fragments|General join condition, but expensive|

Your notes describe broadcast join, distributed-shuffle join, and fragment-and-replicate join as core distributed join strategies.

### Distributed sort

Distributed sort usually means:

```
local sort + range partition / shuffle + merge
```

Main concerns:

- avoid huge shuffle;
- avoid skewed partitions;
- choose partition key carefully;
- exploit existing partitioning/order;
- compress or project columns before shuffle.
## Platform Comparison

### PostgreSQL vs Spark/Databricks vs Hadoop vs Flink vs MongoDB

|Platform|Core idea|Strength|Weakness|Use when|
|---|---|---|---|---|
|PostgreSQL|Relational DBMS with SQL, indexes, transactions, optimizer|ACID, joins, indexes, strong consistency|Single-node by default; scaling writes is harder|Structured data, OLTP, SQL analytics, integrity constraints|
|Apache Spark|Distributed data processing engine|Batch ETL, large-scale analytics, ML pipelines, DataFrame API|Expensive shuffle; not designed as OLTP DB|Data too large for one machine; analytics over files/lakes|
|Databricks|Managed Spark-based platform|Notebooks, jobs, clusters, Delta Lake-style workflow|Platform cost; abstraction hides some details|Production Spark/analytics/ML workflow|
|Hadoop MapReduce|Distributed storage + map/reduce processing|Fault tolerance, large batch jobs|Materialises intermediate results; verbose; less interactive|Legacy large-scale batch processing|
|Apache Flink|Distributed stream/dataflow processing|Continuous queries, event-time processing, stateful streams|More complex operational model|Real-time streams, windows, event pipelines|
|MongoDB / NoSQL document DB|Stores flexible documents|Semi-structured data, flexible schema, app development|Joins/transactions less central than RDBMS|JSON-like data, fast app iteration, nested objects|

Important clarification: **Apache** itself is not one platform. It is an ecosystem/foundation. In this course, the relevant Apache systems are mainly **Hadoop, Spark, and Flink**.

### Decision checklist
flowchart TD
    A[Choose platform] --> B{Need ACID transactions and relational joins?}
    B -- Yes --> PG[PostgreSQL]
    B -- No --> C{Data too large for one machine?}
    C -- Yes --> D{Batch or Streaming?}
    D -- Batch --> Spark[Spark / Databricks]
    D -- Streaming --> Flink[Flink]
    C -- No --> E{Flexible nested documents?}
    E -- Yes --> Mongo[MongoDB]
    E -- No --> PG2[PostgreSQL]
