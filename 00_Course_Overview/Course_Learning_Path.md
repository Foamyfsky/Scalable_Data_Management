# DATA3404 Course Learning Path

## One-Sentence Course Summary

DATA3404 studies how data systems store, find, process, optimise, distribute, and stream data when the workload becomes too large or too complex for a simple single-machine design.

## Main Idea

Most topics are different answers to the same design question:

> Given a workload, data size, latency target, update pattern, and consistency requirement, what physical design or platform should we use?

Good answers normally mention:

- what the technique is;
- what workload it helps;
- what cost it reduces;
- what trade-off it introduces;
- why a nearby alternative is less suitable.

## Concept Dependency Map

```mermaid
flowchart TD
    A["Workload and data model"] --> B["Storage layout: pages, records, files"]
    B --> C["Indexes and access paths"]
    C --> D["Logical query: SQL and relational algebra"]
    D --> E["Optimiser: rewrites, statistics, costs"]
    E --> F["Physical execution: scans, joins, sorts, aggregates"]
    F --> G["Distributed execution: partition, replicate, shuffle"]
    G --> H["Platforms: PostgreSQL, HDFS, Spark, Databricks, Flink, Kafka"]
    H --> I["NoSQL designs: KV, wide-column, document, LSM"]
```

## Weekly Development

| Stage | Main question | Knowledge included |
|---|---|---|
| Introduction | Why do data platforms hide physical layout? | Data independence, declarative SQL, optimiser, space-time trade-off |
| Storage layer | How are tables physically stored? | Pages, records, slotted pages, buffers, row vs column stores |
| Indexing | How do we avoid full scans? | B+ tree, hash indexes, bitmap indexes, clustered/unclustered indexes, LSM trees |
| Query execution | How does a query actually run? | Operators, pipelining, materialisation, external sort, join algorithms |
| Query optimisation | How does the DBMS choose a plan? | Relational algebra, heuristic rewrites, cost-based optimisation, statistics |
| Distributed data | How do we place and replicate data? | CAP, sharding, partitioning, replication, distributed joins |
| Distributed processing | How do we process large files? | HDFS, MapReduce, Spark, Databricks, lazy evaluation, shuffles, file formats |
| Stream processing | How do we process live data? | Kafka, Flink, windows, watermarks, event time, state |
| NoSQL stores | How do non-relational systems trade consistency and query power? | Dynamo, Cassandra, HBase, MongoDB, RocksDB, CAP examples |

## Recommended Reading Order

1. Read the matching course note in `../05_Learning_Materials/Course_Notes`.
2. Skim the lecture PDF in `../01_Lecture_Slides`.
3. Work through the tutorial in `../02_Tutorials/Weekly_Tutorials`.
4. Check the applied assignment files in `../03_Assignments` if the topic appears in SQL, PostgreSQL, Spark, or Databricks.
5. Use `../07_Assessment_Review` only after the concept is understood; it is intentionally assessment-focused.

## How To Read The Review Files

The old review files are preserved because they contain useful problem patterns. Read them as a checklist, not as the main explanation:

- use them to identify what types of questions were considered important;
- map each question back to the learning note;
- prefer the learning notes for concept definitions and trade-offs;
- use the review notes for answer templates and quick recall.

