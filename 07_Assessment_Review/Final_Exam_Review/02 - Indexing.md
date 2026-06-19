# Indexing

## Core Idea

An index is an auxiliary access path. It stores search keys plus pointers so the DBMS can find relevant rows without scanning the whole table.

Main exam question: when is an index good, when is it bad, and which index fits the workload?

## When Indexes Are Good Or Bad

| Situation | Index likely good? | Reason |
|---|---|---|
| Highly selective equality predicate | Yes | Few rows/pages fetched |
| Range predicate on ordered attribute | B+ tree yes | Leaf pages can be scanned in order |
| Query returns almost all rows | Usually no | Sequential scan avoids index overhead/random I/O |
| Frequent updates/inserts/deletes | Be careful | Every index must be maintained |
| `ORDER BY` or `ORDER BY ... LIMIT` | Often yes | Index order can avoid sort and stop early |
| Join inner relation has index on join key | Yes for index nested-loop join | One lookup per outer tuple |
| Low-cardinality analytical filters | Bitmap index yes | Bitwise AND/OR is fast |
| High-cardinality frequent updates | Bitmap usually no | Many bitmaps and expensive maintenance |

Fair justification:

```text
An index helps only if it reduces enough I/O to compensate for reading index pages and maintaining the index. If many rows qualify, especially through an unclustered index, a sequential scan can be cheaper.
```

## Index Classification

| Classification            | Meaning                                         | Key point                                              |
| ------------------------- | ----------------------------------------------- | ------------------------------------------------------ |
| Primary/main/integrated   | Data file itself is organised by the search key | At most one physical order                             |
| Secondary                 | Separate structure points to data records       | Many possible, but maintenance cost                    |
| Clustered                 | Data rows are physically close to index order   | Excellent for ranges; at most one per table/file       |
| Unclustered               | Index order differs from data-page order        | Fine for selective lookup; bad for many random fetches |
| Dense                     | One index entry per data record                 | Required for unclustered indexes                       |
| Sparse                    | One entry per data page/range                   | Works only when data is sorted/clustered               |
| Unique                    | Search key has no duplicates                    | Better cardinality estimates                           |
| Composite/multi-attribute | Search key is a sequence of attributes          | Leftmost-prefix rule matters                           |
| Covering                  | Index contains all columns needed by query      | Enables index-only scan                                |

## B+ Tree

A B+ tree is a balanced, sorted, dynamic tree index. Internal nodes guide search; all data entries live at leaf level; leaf pages are linked in order.

Best for:

- equality predicates
- range predicates
- `ORDER BY`
- `BETWEEN`, `<`, `>`, `>=`, `<=`
- prefix of composite keys
- join lookups

Weaknesses:

- extra storage
- update maintenance
- unclustered range scans may cause many random data-page reads

Range search recipe:

1. Search from root to first matching leaf.
2. Scan linked leaf pages until the range ends.
3. Fetch data pages if the index is not covering.

Insertion idea:

- insert into leaf
- if leaf overflows, split leaf and copy up first key of new right leaf
- if parent overflows, split internal node and push up middle key
- root split increases height

## B+ Tree Height Estimation

For order `d`:

- leaf entries: `d` to `2d`
- internal keys: `d` to `2d`
- internal children: `d+1` to `2d+1`
- root is special and can have fewer entries/children

Minimum height assumes full nodes.

```text
leaf pages = ceil(N / (2d))
h_min roughly = ceil(log_(2d+1)(leaf pages))
```

Maximum height assumes half-full non-root nodes and sparse root.

```text
leaf pages = ceil(N / d)
h_max roughly = ceil(log_(d+1)(N / (2d))) + 1
```

Always state the convention: some slides define height as number of edges from root to leaf, so levels = height + 1.

## Hash Indexes

A hash index maps a search key through a hash function to a bucket.

Best for:

- equality lookups, e.g. `id = 50`
- exact key/value access

Bad for:

- range queries
- ordered output
- prefix/ranking
- skewed keys or poor hash functions

### Static vs Extendible vs Linear Hashing

| Method | Growth style | Overflow handling | Trade-off |
|---|---|---|---|
| Static hashing | Fixed bucket count | Overflow pages/chains | Simple but long chains can grow |
| Extendible hashing | Directory doubles when needed | Split bucket; maybe double directory | Fast equality if directory fits in memory; directory overhead |
| Linear hashing | Splits one bucket at a time | Split pointer advances gradually | Avoids sudden doubling; lookup logic more complex |

Extendible hashing terms:

- global depth = number of hash bits used by directory
- local depth = number of hash bits used to distinguish one bucket
- multiple directory entries may point to one bucket
- count unique buckets, not directory entries

## Bitmap Indexes

A bitmap index stores one bit vector per distinct value. One bit corresponds to one row.

Best for:

- low-cardinality attributes, e.g. gender, status, rating
- analytical workloads
- combining predicates with `AND`, `OR`, `NOT`

Bad for:

- high-cardinality attributes
- frequent updates
- OLTP-heavy systems

Example:

```text
Sex = M AND Rating < 4
Rating < 4 = bitmap(Rating=1) OR bitmap(Rating=2) OR bitmap(Rating=3)
Final = bitmap(Sex=M) AND bitmap(Rating<4)
Count 1-bits for answer.
```

## LSM Tree

An LSM tree is a log-structured storage/index design used by systems like RocksDB.

How it works:

- writes go to an in-memory memtable and a write-ahead log
- full memtables flush to immutable sorted files (SSTables)
- background compaction merge-sorts levels and removes obsolete versions/deletes

Best for:

- write-heavy workloads
- SSD-friendly append-style writes
- key-value stores

Trade-offs:

- reads may check multiple levels/files
- compaction consumes background I/O
- range scans depend on level organisation and compaction state

## Composite Index Rule

For a composite B+ tree `(A, B, C)`, the index is ordered lexicographically.

Useful for:

- `A = ...`
- `A = ... AND B = ...`
- `A = ... AND B BETWEEN ...`

Less useful for:

- predicate only on `B`
- predicate only on `C`

Rule of thumb from the slides: EGSR.

| Priority | Meaning | Example |
|---|---|---|
| E | Equality predicates first | `floor = 10` |
| G | Grouping keys if relevant | `GROUP BY city` |
| S | Sorting keys if relevant | `ORDER BY date` |
| R | Range predicates last | `budget < 15000` |

For:

```sql
WHERE floor = 10 AND budget < 15000
```

Use:

```sql
B+ tree on (floor, budget)
```

If index-only scan is possible and output needs `did`, use:

```sql
B+ tree on (floor, budget, did)
```

## Representative Problems

### Problem 1 - Is Unclustered B+ Tree Always Best?

`Emp` is heap file with unclustered B+ tree on `sal`. Query:

```sql
WHERE sal > 100000
```

Answer:

```text
No. If many employees qualify, each unclustered index entry may point to a different data page, causing many random page I/Os. A sequential scan can be cheaper because it reads each page once.
```

### Problem 2 - Range Threshold

Given:

- `Emp`: 100,000 tuples in 2,000 pages
- salary values from 50,100 to 150,000 in increments of 100
- B+ tree height 2 excluding root
- leaf page holds 100 entries

Find smallest `v` such that `sal > v` should use the index.

Sample-exam logic:

```text
index cost approx = 2 + x + x*100
file scan cost = 2000
2 + x + 100x < 2000
x = 19
v = 150000 - 19*100 = 148100
```

Meaning: use the index only for very selective high-end salary ranges.

### Problem 3 - Recommend Indexes

Queries:

```sql
SELECT name, age, sal FROM Emp;
SELECT did FROM Dept WHERE floor=10 AND budget<15000;
```

Answer:

```text
First query: no index if index-only scans are not supported, because all records are visited.
Second query: clustered B+ tree on Dept(floor, budget). Equality on floor comes first, range on budget comes second.
```

If index-only scans are supported:

```text
First query could use covering index Emp(name, age, sal), but benefit may be small versus full scan.
Second query should use Dept(floor, budget, did) so the query can be answered from the index.
```

### Problem 4 - Extendible Hashing

Keys `{2,3,5,7,11,17,19,23,29,31}`, hash `h(v)=v mod 8`, bucket capacity 3.

Final idea:

- global depth `g = 3`
- unique buckets = 4
- bucket `(5,17,29)` has local depth 2
- directory entries can share bucket pointers

Justification: use suffix bits of the 3-bit hash values to place keys; split only overflowing buckets; double directory only when local depth needs more bits than global depth.

### Problem 5 - Bitmap Calculation

`Sex=M AND Rating<4`.

```text
Rating<4 = Rating=1 OR Rating=2 OR Rating=3
Final bitmap = Sex=M AND Rating<4
Count 1-bits.
```

In the tutorial example, final bitmap `00101001` gives 3 matching customers.

## Core Things To Memorise

- Hash = equality only.
- B+ tree = equality plus range plus order.
- Bitmap = low-cardinality analytical combinations.
- LSM = write-heavy key-value storage.
- Unclustered indexes can be bad when many rows qualify.
- Covering index can avoid heap/table fetches.
- Clustered index improves locality but usually only one physical order is possible.
- Always justify index choice using workload, selectivity, clustering, update cost, and alternatives.

