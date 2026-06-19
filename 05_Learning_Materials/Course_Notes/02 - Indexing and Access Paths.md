# Indexing and Access Paths

## What An Index Is

An index is an auxiliary data structure that maps search keys to record locations. It trades storage and update cost for faster reads.

## When Indexes Help Or Hurt

| Situation | Good or bad? | Reason |
|---|---|---|
| Highly selective predicate | Usually good | Few data pages need to be read |
| Range predicate on ordered key | B+ tree is good | Leaf pages are sorted and linked |
| Exact lookup on key | Hash or B+ tree can help | Avoids full scan |
| Query returns large fraction of table | Often bad | Unclustered index may cause many random I/Os |
| Heavy insert/update workload | Use carefully | Every relevant index must be maintained |
| `ORDER BY` or merge join needs order | B+ tree may help | Can avoid sorting |

## Index Types

| Index | How it works | Use when | Trade-off |
|---|---|---|---|
| B+ tree | Balanced tree; leaf nodes sorted and linked | Equality, range, prefix, order, join lookup | Extra storage and update cost |
| Static hash | Hash key to fixed bucket set | Equality lookup on stable data | Overflow chains if data grows/skews |
| Extensible hash | Directory grows by hash prefixes | Dynamic equality workloads | Directory overhead |
| Linear hash | Splits buckets gradually | Dynamic equality workloads without full directory doubling | More complex split logic |
| Bitmap index | One bit vector per value | Low-cardinality analytical filters | Bad for high cardinality and frequent updates |
| LSM tree | Write to memory, flush sorted files, compact later | Write-heavy stores and KV engines | Read and compaction amplification |

## B+ Tree vs Hash Index

| Feature | B+ tree | Hash index |
|---|---|---|
| Equality lookup | Good | Very good |
| Range query | Good | Not suitable |
| Ordering | Maintains sorted order | No useful order |
| Prefix/composite range | Good if left-prefix rule fits | Not suitable |
| Insert/delete | Balanced maintenance | Bucket split/overflow handling |
| Typical use | General-purpose DBMS index | Point lookup and hash join support |

Rule: if the question contains `<`, `>`, `BETWEEN`, `ORDER BY`, or range joins, think B+ tree before hash.

## Clustered, Unclustered, Covering, Composite

| Classification | Meaning | Why it matters |
|---|---|---|
| Clustered index | Data records stored close to index order | Range scans can be very efficient |
| Unclustered index | Index points to records scattered in heap | Many matches can cause random I/O |
| Covering index | Index contains all columns needed by query | Enables index-only scan |
| Composite index | Search key has multiple attributes | Column order must match predicates |

Composite index rule:

```text
Use equality columns first, then range/order column.
```

Example:

```sql
WHERE floor = 10 AND budget < 15000
```

Good access path:

```text
B+ tree on (floor, budget)
```

Reason: equality on `floor` narrows the tree search; range on `budget` can then scan the sorted leaf entries.

## LSM Trees

An LSM tree writes updates to memory first, flushes sorted immutable files to disk, and later compacts those files.

| Strength | Weakness |
|---|---|
| Very high write throughput | Reads may check multiple levels/files |
| Sequential disk writes | Compaction uses background I/O |
| Good for key-value stores | Range reads depend on compaction and bloom filters |

Use LSM designs for write-heavy workloads, logs, local state stores, and key-value engines such as RocksDB.

## Index Justification Template

```text
I would use [index type] on [columns] because the workload has [predicate/order/join].
This helps by reducing [full scan/random I/O/sort cost/join probe cost].
It is suitable because [selectivity/order/range/covering/clustering].
The trade-off is [storage/update/maintenance/random I/O].
I would not use [alternative] because [range not supported/too many matches/no order/etc.].
```

