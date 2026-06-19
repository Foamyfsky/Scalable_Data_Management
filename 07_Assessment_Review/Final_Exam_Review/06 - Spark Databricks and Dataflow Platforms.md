# Spark, Databricks, And Dataflow Platforms

## Core Idea

Distributed dataflow platforms turn high-level data-processing code into a graph of operators that run across partitions and worker nodes.

Main exam question: when should you use Spark/Databricks/Flink/MapReduce, what does lazy evaluation mean, and what physical work appears in the plan?

## Platform Summary

| Platform | What it is | Best for | Weakness |
|---|---|---|---|
| PostgreSQL | Relational DBMS with indexes, SQL, transactions | Structured data, ACID, joins, selective indexed queries | Scaling very large analytics requires care |
| Hadoop MapReduce | Batch programming model over HDFS | Fault-tolerant large batch scans/aggregations | Materialises intermediate results; low-level and rigid |
| Apache Spark | Distributed data-processing engine | Batch analytics, ETL, SQL/DataFrames, ML, iterative workloads | Shuffles can be expensive; not OLTP |
| Databricks | Managed Spark-based platform | Notebooks, clusters, Photon, Delta Lake, Spark SQL | Platform cost; details can be hidden |
| Apache Flink | Distributed pipelined dataflow engine | Streaming, low-latency stateful pipelines, dataflows | More complex operational model |
| Kafka | Distributed pub/sub log for streams | Durable event ingestion and replay | Not itself a stream query processor |
| MongoDB | Document database | JSON-like flexible documents and app workloads | Joins/transactions less central than RDBMS |

## MapReduce

MapReduce model:

```text
map(input_key, input_value) -> list(intermediate_key, value)
shuffle/sort by intermediate_key
reduce(intermediate_key, list(values)) -> output
```

Strengths:

- parallelism
- fault tolerance
- data locality with HDFS
- simple large batch scans

Weaknesses:

- always scans input files
- no indexes in basic model
- intermediate results materialised to disk
- joins and complex workflows require extra programming
- lower-level than SQL/DataFrame APIs

Sample exam difference from distributed DBMS:

```text
Distributed DBMSs can push different subqueries to different nodes, use local indexes, and pipeline results. MapReduce typically has all nodes run the same map/reduce functions, scans input files, and materialises intermediate results between phases.
```

## Spark

Spark is an in-memory-focused distributed dataflow engine.

Key concepts:

| Concept | Meaning |
|---|---|
| RDD | Immutable partitioned collection that can be recomputed from lineage |
| DataFrame | Table-like dataset with named columns and schema |
| Transformation | Builds a new dataset/plan; lazy |
| Action | Triggers execution and returns/writes result |
| Lineage | Recipe of transformations used for fault tolerance |
| Shuffle/Exchange | Redistributes data by key across partitions |
| Catalyst | Spark SQL/DataFrame logical optimiser |
| AQE | Adaptive Query Execution uses runtime statistics to adjust plans |

## Lazy Evaluation

Lazy evaluation means transformations are recorded but not executed until an action requires a result.

Transformations:

- `select`
- `filter`
- `groupBy`
- `join`
- `orderBy`
- `map`
- `flatMap`

Actions:

- `show`
- `display`
- `count`
- `collect`
- `take`
- `write/save`

Good answer:

```text
Spark builds a logical plan from transformations and delays execution until an action is called. This lets Spark optimise the whole plan, combine operations, push filters, choose join strategies, and schedule distributed tasks.
```

## Spark Plan Reading

`df.explain(True)` shows:

| Section | Meaning |
|---|---|
| Parsed Logical Plan | Initial reading of query/code |
| Analyzed Logical Plan | Resolve tables, columns, and types |
| Optimized Logical Plan | Apply logical optimisations |
| Physical Plan | Actual operators Spark will run |

Common physical keywords:

| Keyword | Meaning |
|---|---|
| `FileScan csv/parquet` | Reads files |
| `Filter` | Keeps rows matching condition |
| `Project` | Selects/computes columns |
| `HashAggregate` | Grouping/aggregation |
| `Exchange` | Shuffle/data movement |
| `Sort` | Sorts rows |
| `GlobalLimit`/`LocalLimit` | Limit across partitions or within partitions |
| `TakeOrderedAndProject`/`TopK` | Efficient `ORDER BY ... LIMIT` |

Why `Exchange` matters:

```text
Rows with the same group/join key may start on different partitions. Spark shuffles them so matching keys meet. This is often expensive.
```

## Spark Join Strategies

| Strategy | Meaning | Use when |
|---|---|---|
| Broadcast hash join | Broadcast small side, hash join locally | One side under broadcast threshold or hinted |
| Shuffle sort-merge join | Shuffle both sides by key, sort, merge locally | Large equi-joins; Spark default in many cases |
| Shuffle hash join | Shuffle both sides, local hash join | Build side fits per partition |
| Shuffle replicate nested-loop | Generic fragment-and-replicate style | Non-equi joins or cross joins |

## Databricks

Databricks is a managed Spark environment with notebooks, clusters/serverless compute, Spark SQL, query profiles, Photon, and Delta Lake workflows.

In tutorial/assignment context:

- CSV files can be read from Databricks Volumes.
- SQL and PySpark both compile to Spark plans.
- Query profile shows scans, filters, joins, shuffles, aggregates, memory, files, bytes.
- `display()` triggers execution in notebooks.

### Partition Filters vs Data Filters

If a Delta/Parquet table is partitioned by `year, month`:

```sql
WHERE year = 2024 AND month = 1
```

Plan shows `PartitionFilters`. Spark can skip irrelevant folders/files.

If:

```sql
WHERE amount > 150
```

Plan shows `DataFilters`. Spark must read relevant files first, then filter rows.

Rule:

```text
Partition filters reduce files read. Data filters reduce rows after reading.
```

## Delta/Parquet vs CSV

CSV:

- text format
- row-oriented
- parse cost every read
- weak metadata

Delta/Parquet:

- columnar storage
- table metadata
- skip unused columns
- better compression
- faster repeated analytical reads

Assignment 2 lesson:

```text
Converting CSV to Delta/Parquet improves Spark analytics when repeated queries read only selected columns. The trade-off is one-off conversion/storage overhead.
```

## Flink

Flink is a distributed dataflow engine with strong pipelined execution and stream-processing emphasis.

Key points:

- supports batch and stream processing
- DataSet/DataStream/Table APIs
- lazy evaluation in batch-style programs until `execute`, `print`, or `collect`
- pipelined operators forward tuples as soon as possible
- cost-based optimiser for batch DataSet API
- chooses ship strategy and local join strategy

Flink join strategy dimensions:

| Distributed ship strategy | Meaning |
|---|---|
| Repartition-repartition | Shuffle both inputs by join key |
| Broadcast-forward | Broadcast one input, keep other local |

| Local join algorithm | Meaning |
|---|---|
| Sort-merge join | Sort local inputs, merge |
| Hybrid hash join | Build/probe, spilling if needed |

Sample exam relation:

```text
A Flink data transformation operator corresponds roughly to a logical query operator, such as join or map. A DBMS physical query execution operator usually already specifies the algorithm, such as merge-join or hash-join.
```

## Spark vs Flink

| Question | Spark | Flink |
|---|---|---|
| Main emphasis | Distributed analytics, DataFrame/SQL, batch ETL, ML | Pipelined dataflow and low-latency streaming |
| Execution | Distributed stages; shuffles between stages | Pipelined operators, overlapping stages |
| Streaming model | Historically micro-batching in Spark Streaming | Native pipelined stream processing |
| Optimisation | Catalyst, cost-based pieces, AQE | Built-in dataflow optimiser, especially batch/DataSet |
| Common use | Databricks notebooks, large SQL/ETL analytics | Continuous event processing, stateful windows |

Do not say one is always better. Say the choice depends on workload and latency.

## Representative Problems

### Problem 1 - Explain Lazy Evaluation

```text
Lazy evaluation means Spark/Flink records transformations as a plan and only executes when an action or execute call requests output. This lets the engine optimise the whole plan and improves fault tolerance because lost partitions can be recomputed from lineage.
```

### Problem 2 - Why Did A Spark Plan Show Exchange?

```text
Exchange means Spark must redistribute rows across partitions. It appears for groupBy, joins, repartitioning, and some sorts because matching keys need to be processed together. It is expensive because data moves across workers.
```

### Problem 3 - PostgreSQL vs Spark/Databricks

Use this answer shape:

```text
PostgreSQL is strong for selective indexed SQL and transactional consistency. Spark/Databricks is stronger when the workload is a large analytical scan/aggregation that can be parallelised across workers. Spark may be faster even without PostgreSQL-style indexes because it scans and processes partitions in parallel, but shuffles and startup overhead can be expensive.
```

### Problem 4 - MapReduce vs DBMS

Two differences:

```text
Distributed DBMSs can use local indexes and query optimisers, while MapReduce usually scans input files.
Distributed DBMSs can pipeline operators, while MapReduce materialises intermediate results between map and reduce phases.
```

## Core Things To Memorise

- Transformations build plans; actions trigger execution.
- `Exchange` means shuffle, often expensive.
- Spark SQL and PySpark DataFrames compile into logical/physical plans.
- Broadcast small side; shuffle large equi-joins.
- Partition filters skip files; data filters filter rows after file read.
- Spark = strong analytics/DataFrame ecosystem; Flink = strong pipelined/streaming emphasis.
- MapReduce is scalable and fault-tolerant but rigid and materialisation-heavy.

