# Batch, Stream, Platforms, and NoSQL

## Batch vs Stream

| Aspect | Batch processing | Stream processing |
|---|---|---|
| Input | Finite dataset | Unbounded event flow |
| Latency | Minutes to hours, sometimes seconds | Milliseconds to seconds |
| Typical operation | ETL, reports, historical analytics | Monitoring, alerts, fraud detection, live dashboards |
| Main challenge | Throughput and efficient scans/shuffles | Ordering, late events, state, fault tolerance |
| Platforms | Spark, MapReduce, Databricks jobs | Kafka + Flink, Spark Structured Streaming |

Use batch when the result can wait and the input has a clear boundary. Use stream processing when the system must react continuously as events arrive.

## Platform Table

| Platform | What it actually does | Best for | Trade-off |
|---|---|---|---|
| PostgreSQL | Relational DBMS with SQL, indexes, transactions, optimiser | Structured data, joins, constraints, OLTP/OLAP on one server | Scaling large distributed workloads is harder |
| HDFS | Distributed file system for large files | Durable storage for batch analytics | Not a database; poor for random updates |
| Hadoop MapReduce | Batch processing model: map, shuffle, reduce | Huge fault-tolerant batch jobs | Materialises between stages; less interactive |
| Spark | Distributed compute engine with DataFrames/RDDs | Batch ETL, analytics, ML pipelines | Shuffles are expensive; not OLTP |
| Databricks | Managed Spark workspace/platform | Notebooks, jobs, clusters, Delta Lake workflows | Platform abstraction and cost |
| Kafka | Distributed append-only event log | Durable event ingestion, replay, decoupling producers/consumers | Does not itself compute complex analytics |
| Flink | Stateful stream/dataflow processing engine | Event-time windows, continuous queries, low-latency pipelines | More operational complexity |
| MongoDB | Document database | JSON-like nested data and flexible schema | Embed/reference trade-offs; weaker relational joins |

## Spark Concepts

| Concept | Meaning | Why it matters |
|---|---|---|
| Lazy evaluation | Transformations build a plan; execution starts at an action | Spark can optimise the plan before running |
| Transformation | Builds a new DataFrame/RDD logically | `filter`, `select`, `join`, `groupBy` |
| Action | Triggers execution | `count`, `collect`, `write`, `show` |
| Narrow dependency | Each output partition reads from one/few input partitions | Can pipeline without shuffle |
| Wide dependency | Output depends on many input partitions | Requires shuffle |
| Shuffle | Redistribute data across workers by key | Expensive network/disk step |
| Cache/persist | Keep reused data in memory/disk | Helps repeated work, costs memory |

Common Spark justification:

```text
Spark is suitable because the workload is a large analytical/batch transformation over files.
DataFrames allow declarative optimisation, and the cluster can process partitions in parallel.
The main trade-off is shuffle cost, so joins/groupBy operations should use good partition keys and early filtering/projection.
```

## File Formats

| Format/system | Meaning | Advantage | Weakness |
|---|---|---|---|
| CSV | Text rows with delimiters | Simple and portable | No types, no compression by default, expensive parsing |
| JSON | Text nested objects | Flexible nested data | Verbose and slow for analytics |
| Parquet | Columnar binary file format | Compression, predicate pushdown, column pruning | Less convenient for row-by-row updates |
| Delta Lake | Transactional table layer over files, often Parquet | ACID-like table operations, versioning, time travel | Extra metadata/management layer |
| HDFS blocks | Distributed storage blocks | Fault tolerance and data locality | Not a query format by itself |

Use Parquet/Delta for repeated analytics because column pruning and compression reduce I/O compared with CSV.

## Kafka and Flink

Kafka is a durable event log. Flink is a stream processing engine. They are often used together:

```text
Producers -> Kafka topics -> Flink job -> sinks such as database, dashboard, lake
```

| Concept | Meaning |
|---|---|
| Topic | Named stream of events in Kafka |
| Partition | Ordered subset of a topic; enables parallelism |
| Offset | Event position in a partition |
| Consumer group | Consumers sharing work over topic partitions |
| Event time | Time when event actually happened |
| Processing time | Time when system processes event |
| Watermark | Progress estimate for event time; handles late events |
| Window | Bounded slice of an unbounded stream |

Choose event time when correctness depends on when events happened. Choose processing time for simpler low-latency operational monitoring.

## NoSQL and CAP Examples

| System/type | Model / fit | Main trade-off |
|---|---|---|
| Dynamo-style KV | Key -> opaque value; cart/session/shopping cart; high availability | AP/eventual consistency, conflict/version handling |
| Cassandra | Distributed wide-column; high write throughput, query-driven schema | Tunable consistency; limited ad-hoc joins/queries |
| HBase | Sorted sparse wide-column over HDFS; row-key/range, time-versioned cells | CP-style; key design crucial; no rich relational joins |
| MongoDB | Document store; nested profiles/catalogues/content | Embed vs reference; duplication and update trade-offs |
| RocksDB | Embedded LSM key-value engine; write-heavy local state | Compaction/read amplification; not a distributed DB alone |

## NoSQL Data Model Choices

| Model | Core idea | Use when |
|---|---|---|
| Key-value | Lookup by key returns opaque value | Very fast simple access by ID |
| Wide-column | Rows have sparse, sorted column families | Large scale writes and range access by row key |
| Document | Store nested JSON-like documents | Application objects are naturally nested |
| Graph | Store nodes/edges | Relationship traversal dominates |

## Embed vs Reference In Documents

| Choice | Use when | Trade-off |
|---|---|---|
| Embed | Child data is read with parent and updated together | Duplicates data if shared |
| Reference | Data is shared or independently updated | Requires extra lookup or application-side join |

Good MongoDB design starts from query patterns, not from normalising everything like a relational schema.

