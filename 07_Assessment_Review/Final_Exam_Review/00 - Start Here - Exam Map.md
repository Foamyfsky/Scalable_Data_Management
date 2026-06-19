# DATA3404 Final Exam Review Map

Use this folder as the clean assessment-review layer of the vault. The original rough note is preserved as `../Original_Final_Review_Note.md`.

## Source Coverage

Main sources used:

- Lecture slides: `../../01_Lecture_Slides/01_Introduction.pdf` to `../../01_Lecture_Slides/12_NoSQL-Stores.pdf`
- Tutor material: `../../02_Tutorials/Weekly_Tutorials`
- `week13_sampleexam-solution.pdf`
- Existing rough note: `../Original_Final_Review_Note.md`
- Assignment 2 notes on PostgreSQL, Spark, Databricks, indexes, query plans, and Delta/Parquet

The sample exam strongly suggests the highest-value themes:

| Priority | Topic                                                 | Why it matters                                                   |
| -------: | ----------------------------------------------------- | ---------------------------------------------------------------- |
|        1 | Distributed data management, distributed joins, NoSQL | Largest sample-exam block, broad design/justification questions  |
|        2 | Index selection and access paths                      | Tests judgement, not only definitions                            |
|        3 | Query optimisation and execution plans                | Requires relational algebra, plan trees, indexes, and statistics |
|        4 | Storage layer and page calculations                   | Easy calculation marks if formulas are clear                     |
|        5 | External sorting and join costs                       | Formula-heavy, often short-answer                                |
|        6 | Spark, Databricks, Flink, Kafka, streams              | Platform comparison and concept clarity                          |

## Big Picture

```mermaid
flowchart TD
    A["Workload and data model"] --> B["Physical storage: pages, files, row/column layout"]
    B --> C["Access paths: indexes, scans, partitioning"]
    C --> D["Logical query: SQL / relational algebra"]
    D --> E["Optimiser: rewrites, statistics, cost estimates"]
    E --> F["Physical execution: scan, sort, join, aggregate"]
    F --> G["Distributed execution: partition, replicate, shuffle, broadcast"]
    G --> H["Platform choice: PostgreSQL, Spark/Databricks, Flink, Kafka, MongoDB, HDFS"]
```

Core principle from Week 1:

| Principle | Meaning | Exam use |
|---|---|---|
| Data independence | Applications are decoupled from physical data layout | You can change indexes, clustering, partitions, or storage format without changing application logic |
| Declarative interface | SQL/DataFrame APIs say what result is wanted, not exactly how to compute it | Leads to query optimisation and possible "fighting the optimiser" cases |
| Space can be reused but not time | Extra structures can speed reads, but cannot recover wasted execution time | Indexes, replicas, materialised layouts trade space and update cost for faster reads |
| Scale-agnostic design | Work should be easy to parallelise, clone, partition, or restart | Explains MapReduce, Spark, Flink, HDFS, NoSQL designs |

## How To Write Fair Justifications

For almost every short/long answer, use this structure:

1. Define the technique in one sentence.
2. Link it to the workload: predicate, join key, data size, update frequency, latency, consistency, or platform.
3. Explain the benefit using the main cost dimension: disk I/O, random I/O, network shuffle, memory, update cost, or consistency.
4. Mention the trade-off.
5. Mention why alternatives are less suitable.

Example:

```text
I would use a clustered B+ tree on (floor, budget) because the query has equality on floor and range on budget. The tree supports ordered range traversal, and clustering improves locality for qualifying rows. A hash index would only help exact matches and cannot support budget < 15000. The trade-off is extra storage and slower updates to indexed columns.
```

## Topic Files

| File                                             | Focus                                                                                             |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------------- |
| [[01 - Storage Layer]]                           | pages, records, slotted pages, row vs column stores, buffers, storage calculations                |
| [[02 - Indexing]]                                | B+ trees, hash indexes, bitmap indexes, LSM trees, index classification and workload-based choice |
| [[03 - Query Execution - Sort and Join]]         | external sort, pipelining/materialisation, join algorithms and cost formulas                      |
| [[04 - Query Optimization and Plans]]            | relational algebra rewrites, cost-based optimisation, statistics, plan trees                      |
| [[05 - Distributed Data and Joins]]              | CAP, partitioning, replication, HDFS, distributed join algorithms                                 |
| [[06 - Spark Databricks and Dataflow Platforms]] | Spark, Databricks, MapReduce, Flink, lazy evaluation, shuffles, partition filters                 |
| [[07 - Stream Processing Kafka and Flink]]       | batch vs stream, Kafka, windows, watermarks, stream joins                                         |
| [[08 - NoSQL Stores]]                            | RocksDB, Dynamo, Cassandra, HBase, MongoDB, CAP and data model trade-offs                         |
| [[09 - Answer Templates and Mini Problems]]      | quick formula sheet, traps, keyword-to-answer patterns                                            |

## What To Look For In Exam Keywords

| Keyword in question | Think about |
|---|---|
| `WHERE attr = value` | Hash index or B+ tree; selectivity decides scan vs index |
| `WHERE attr BETWEEN ...`, `<`, `>` | B+ tree, sorted file, clustered range scan |
| `ORDER BY ... LIMIT` | Index order may avoid sorting and allow early limit |
| `GROUP BY`, `JOIN`, `repartition`, `Exchange` | Shuffle or grouping by key; local partial + final aggregation |
| `unclustered index` and many matches | Random data-page I/O can be worse than full scan |
| `data too large for memory` | External sort/join, partitioning, buffer pages |
| `small relation in distributed join` | Broadcast/local reference table join |
| `large equi-join` | Hash join locally; distributed shuffle join across nodes |
| `non-equi distributed join` | Fragment-and-replicate |
| `network partition` | CAP trade-off: consistency vs availability under partition tolerance |
| `read-heavy with few updates` | Replication and indexes are more attractive |
| `write-heavy key lookup` | LSM/key-value store may be attractive |
| `unbounded/live events` | Stream processing, Kafka, windows, watermarks |
