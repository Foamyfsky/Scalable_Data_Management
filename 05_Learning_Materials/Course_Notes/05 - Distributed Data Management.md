# Distributed Data Management

## Why Distribute Data

Data is distributed to improve scale, fault tolerance, availability, locality, or throughput. The cost is coordination, network traffic, consistency complexity, and harder query planning.

## CAP Theorem

CAP says that under a network partition, a distributed system must choose between:

| Letter | Meaning |
|---|---|
| C - Consistency | Every read sees the latest committed value or a well-defined error |
| A - Availability | Every request receives a non-error response |
| P - Partition tolerance | The system continues operating despite network splits |

Since real distributed systems must tolerate partitions, the practical choice is usually CP or AP during a partition.

| Choice | Behaviour | Example fit |
|---|---|---|
| CP | Preserve consistency, may reject/delay requests | Financial updates, metadata, systems like HBase-style designs |
| AP | Preserve availability, allow temporary inconsistency | Shopping carts, user sessions, Dynamo-style systems |

## Partitioning and Sharding

Partitioning splits data across machines. Sharding is application-visible horizontal partitioning.

| Strategy | How it works | Best for | Risk |
|---|---|---|---|
| Hash partitioning | `hash(key) mod nodes` | Equality lookups, balanced spread | Bad for range queries |
| Range partitioning | Split by ordered key ranges | Range scans and ordered data | Hot ranges and skew |
| List/location partitioning | Split by category/site/region | Locality and governance | Uneven partitions |
| Vertical partitioning | Split columns | Column-specific access | Reconstruction joins |

Decision rule: choose the partition key that most often appears in filters, joins, grouping, or locality requirements.

## Replication

| Replication style | Meaning | Strength | Weakness |
|---|---|---|---|
| Primary-copy | One replica handles writes | Simpler consistency | Primary can bottleneck |
| Update-anywhere | Any replica accepts writes | Flexible and available | Conflict resolution needed |
| Synchronous | Replicas updated before commit returns | Stronger consistency | Slower writes and lower availability |
| Asynchronous | Commit first, propagate later | Faster and more available | Temporary inconsistency |

Use more replication for read-heavy, stable data. Use fewer replicas or stricter coordination for write-heavy, consistency-critical data.

## Distributed Joins

Distributed joins add network cost to normal join cost.

| Algorithm | How it works | Use when | Trade-off |
|---|---|---|---|
| Local join | Data already co-partitioned on join key | Best case for large joins | Requires matching partitioning |
| Broadcast join | Send small side to all nodes | One side is small after filtering | Duplicates small side across network |
| Shuffle/hash join | Repartition both sides by join key | Large equi-join | Expensive shuffle and skew risk |
| Fragment-and-replicate | Partition one/both sides and replicate fragments | Non-equi or general joins | Very expensive network cost |

## Choosing A Distributed Join

```text
If relations are co-partitioned on join key -> local join.
Else if one side is small -> broadcast join.
Else if it is a large equi-join -> shuffle/hash join.
Else -> fragment-and-replicate or rethink data layout.
```

## HDFS In Distributed Data Management

HDFS stores very large files across machines using blocks and replication.

| Feature | Meaning |
|---|---|
| Large blocks | Reduce metadata overhead and favour streaming reads |
| Replication | Provides fault tolerance |
| Data locality | Processing can run near data blocks |
| Write-once/read-many pattern | Good for batch analytics, not random OLTP updates |

HDFS is storage, not a full relational DBMS. It pairs naturally with batch processing engines such as MapReduce and Spark.

