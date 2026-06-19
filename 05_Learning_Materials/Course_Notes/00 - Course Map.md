# Course Map

## Core Pattern

Most scalable data management decisions follow this pattern:

1. Identify the workload: lookup, range scan, join, aggregation, batch job, stream, transaction, or document access.
2. Identify the bottleneck: disk I/O, memory, random reads, network shuffle, write throughput, latency, or consistency.
3. Choose the physical design or platform that reduces the bottleneck.
4. State the trade-off clearly.

## Main Trade-Offs

| Design choice | Helps | Costs |
|---|---|---|
| Indexes | Faster lookups, joins, ranges, ordering | Extra storage, slower inserts/updates, maintenance |
| Column store | Analytical scans over few columns | Slower row reconstruction and OLTP-style updates |
| Replication | Read availability, fault tolerance | Storage overhead, consistency/update complexity |
| Partitioning | Parallelism, locality, scale | Skew, cross-partition joins, repartition cost |
| Materialisation | Reuse and simpler downstream work | Extra storage and refresh cost |
| Streaming | Low-latency continuous results | State, ordering, late data, exactly-once complexity |
| NoSQL schema | Scale and application-fit data model | Weaker joins, denormalisation, consistency trade-offs |

## The Mental Model

```mermaid
flowchart TD
    A["Logical data: tables/documents/events"] --> B["Physical storage"]
    B --> C["Access paths"]
    C --> D["Query plan"]
    D --> E["Execution operators"]
    E --> F["Distributed execution"]
    F --> G["Platform choice"]
```

## Quick Decision Table

| If the workload says... | Think first about... |
|---|---|
| `WHERE key = value` | Hash index, B+ tree, key-value store |
| `BETWEEN`, `<`, `>`, `ORDER BY` | B+ tree, sorted file, range partition |
| many columns but query reads few | Column store, Parquet |
| many row updates and point lookups | Row store, B+ tree/hash index |
| equi-join on large data | Hash join, sort-merge join, distributed shuffle join |
| one join side is small | Index nested-loop or broadcast join |
| data does not fit memory | External sort/join, partitioning |
| live event stream | Kafka plus Flink/Spark Streaming |
| flexible nested app objects | Document store such as MongoDB |
| high availability under network partitions | AP-style NoSQL with eventual consistency |

