# Answer Templates And Mini Problems

This sheet is for fast revision after reading the topic notes.

## Formula Sheet

### Storage

```text
record size = record header + attribute offsets + stored non-null attributes
usable page space = page size - page header
records/page = floor(usable page space / (record size + slot pointer size))
pages = ceil(number of records / records/page)
```

### External Sort

```text
initial runs = ceil(N / B)
merge fan-in = B - 1
merge passes = ceil(log_(B-1)(ceil(N/B)))
total passes = 1 + merge passes
I/O = 2N * total passes
two-pass condition = ceil(N/B) <= B - 1
```

### Joins

```text
Simple NLJ, R outer = bR + |R| * bS
BNLJ, R outer = bR + ceil(bR/(M-2)) * bS
BNLJ pipelined variant = bR + ceil(bR/(M-1)) * bS
Index NLJ = bOuter + |Outer| * index_lookup_cost
Merge join if sorted = bR + bS
Sort-merge = sort(R) + sort(S) + bR + bS
Hash join approx = 3 * (bR + bS)
```

### Distributed Joins

```text
Broadcast = send small/filtered side to all large-side nodes
Shuffle = move both relations by join key
Fragment-and-replicate = grid replication for non-equi/general joins
Local cost still matters after movement
```

## Keyword To Answer Pattern

| Keyword | What to write |
|---|---|
| "index good or bad" | Discuss selectivity, clustering, random I/O, update/storage cost |
| "hash vs B+ tree" | Hash equality only; B+ tree equality/range/order |
| "bitmap" | Low-cardinality analytical filters; bitwise AND/OR; bad for updates/high cardinality |
| "LSM" | Write-heavy key-value; memtable/WAL/SST/compaction; read/compaction trade-off |
| "slotted page" | Stable slot ID, movable records, variable-length updates |
| "buffer manager" | Cache pages, pin/unpin, dirty pages, replacement |
| "row vs column" | Row for full-record OLTP; column for analytical few-column scans |
| "pipelining vs materialisation" | Direct tuple flow vs write/read intermediate; reuse/blocking trade-off |
| "logical vs physical plan" | Algebra rewrite vs concrete operator/access algorithm |
| "cost-based optimiser" | Estimates alternatives using statistics; chooses lowest estimated cost |
| "left-deep" | Practical search space, pipeline-friendly, right inputs base relations |
| "CAP" | During network partition choose C or A if P is required |
| "partitioning vs replication" | Partitioning = scale/locality; replication = availability/read speed |
| "Spark lazy evaluation" | Transformations build plan, actions execute |
| "Exchange in Spark" | Shuffle/data movement by key |
| "Kafka" | Pub/sub log and stream storage, not main stream processor |
| "watermark" | Event-time progress marker for late/out-of-order data |
| "MongoDB vs RDBMS" | Flexible nested documents vs fixed relational schema/joins/ACID |

## Short Answer Templates

### Fair Index Justification

```text
I would use [index] on [attributes] because the workload has [predicate/order/join] on those attributes. This reduces [page scans/random lookups/sort cost] by [mechanism]. The trade-off is [extra storage/update cost]. I would not use [alternative] because [range/equality/selectivity/clustering reason].
```

### Fair Platform Justification

```text
I would use [platform] because the workload needs [ACID/indexes/distributed batch/streaming/flexible documents]. It handles this by [SQL optimiser/partitioned execution/pub-sub log/document model]. The trade-off is [shuffle cost/consistency/update cost/schema constraints]. I would avoid [alternative] because [mismatch].
```

### Fair Distributed Design Justification

```text
I would partition by [key] because the frequent queries filter/join on [key], so irrelevant partitions can be skipped or matching rows stay local. I would replicate [data] only if it is read-heavy or stable, because updates to replicas add consistency and propagation cost.
```

### Fair Query Plan Justification

```text
The better plan filters early, projects unused columns away, and joins smaller/selective inputs first. It uses [index/hash join/merge join] because [predicate/index/sortedness/size]. The optimiser needs statistics such as relation sizes, distinct values, selectivity, and index height to estimate this cost.
```

## Common MC Traps From Sample Exam

| Question style | Correct idea |
|---|---|
| Cost-based query optimisation | Chooses between execution alternatives using estimated lowest cost |
| Invalid heuristic | "Always sort after table scans" is not valid |
| Synchronous replication | Good for consistency |
| Distributed data independence | Users should not need to know where data is located |
| HDFS partition/replication | Files split into blocks and replicated across DataNodes |
| DBMS vs DSPS | DBMS bounded/exact/transient; DSPS unbounded/windowed/continuous |

## Mini Problems

### 1. External Sort

`N=10000`, `B=30`.

```text
initial runs = ceil(10000/30) = 334
merge fan-in = 29
merge passes = ceil(log_29(334)) = 2
total passes = 3
I/O = 2*10000*3 = 60000
```

If the question asks only first merge pass cost:

```text
2N = 20000 page I/Os
```

### 2. Index Choice

Query:

```sql
SELECT did FROM Dept WHERE floor=10 AND budget<15000;
```

Answer:

```text
Clustered B+ tree on (floor, budget), or covering B+ tree on (floor, budget, did) if index-only scans are supported. Equality first, range second. Hash is not enough because budget is a range predicate.
```

### 3. Scan Beats Index

Query returns most rows.

```text
Sequential scan may be cheaper because it reads each page once. An index adds index-page reads and, if unclustered, many random data-page reads.
```

### 4. Join Algorithm

Large unsorted equi-join, no index:

```text
Hash join, because it avoids sorting and is designed for large equality joins. Mention skew/memory trade-off.
```

Already sorted inputs:

```text
Merge join, because it scans both sorted relations once.
```

Small outer and inner has index:

```text
Index nested-loop join, because each outer tuple probes the inner index.
```

### 5. Partitioning Strategy

Frequent query:

```sql
SELECT sensor, value
FROM Stations NATURAL JOIN Measurements
WHERE when = :date AND state = 'NSW';
```

Answer:

```text
Co-partition Stations and Measurements on stationId using the same hash or range method so matching rows are local. Also consider horizontal partitioning by state or date if those filters dominate. The key point is matching the partitioning to join/filter predicates.
```

### 6. Broadcast vs Shuffle

One side tiny after filtering:

```text
Broadcast the small filtered side to all nodes holding the large side.
```

Both sides large equi-join:

```text
Shuffle both relations by join key, then run local joins.
```

Non-equi join:

```text
Use fragment-and-replicate because no single equality partition guarantees all matches.
```

### 7. Spark Plan Explanation

Plan has:

```text
FileScan -> Filter -> HashAggregate -> Exchange -> HashAggregate -> Sort -> Limit
```

Answer:

```text
Spark scans files, filters rows, does partial aggregation in each partition, shuffles by group key using Exchange, combines final aggregates, sorts the result, and applies the limit.
```

### 8. Kafka vs Flink

```text
Kafka stores and delivers event streams through topics and partitions. Flink processes streams with continuous operators, windows, state, and event-time handling. They are often used together: Kafka as ingestion/log, Flink as processor.
```

### 9. NoSQL Choice

Shopping cart/session store:

```text
Dynamo-style key-value store: simple key lookup, high availability, eventual consistency acceptable.
```

Nested profile documents:

```text
MongoDB: flexible document schema and indexes over nested fields.
```

Huge sparse time-versioned table:

```text
HBase: wide-column row-key access with sparse columns and timestamped cells.
```

## Last-Minute Core

If time is short, master these:

1. Storage/page calculations.
2. B+ tree vs hash vs bitmap and index choice.
3. External sort formulas.
4. Join cost formulas and when to use each join.
5. Relational algebra rewrites: cross product -> join, push selection down.
6. Partitioning vs replication and CAP.
7. Broadcast vs shuffle vs fragment-and-replicate joins.
8. Spark lazy evaluation and shuffle/Exchange.
9. Kafka vs Flink.
10. Dynamo/HBase/MongoDB differences.

