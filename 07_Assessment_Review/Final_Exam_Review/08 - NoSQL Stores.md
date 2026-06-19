# NoSQL Stores

## Core Idea

NoSQL systems relax or reshape parts of the traditional relational DBMS model to improve scalability, availability, schema flexibility, or workload-specific performance.

Main exam question: compare NoSQL categories, explain CAP trade-offs, and decide which system fits a scenario.

## NoSQL Classification

| Category | Data model | Query style | Examples | Best for |
|---|---|---|---|---|
| Key-value | `(key, value)` pairs | Get/put/delete by key | RocksDB, Dynamo, Redis | Fast key lookup, write-heavy services |
| Wide-column | `(row-key, column, timestamp) -> value` | Row-key point/range scans, sparse columns | HBase, BigTable, Cassandra-style systems | Very wide sparse tables, distributed storage |
| Document | JSON-like nested documents | Predicates on fields, aggregation pipelines | MongoDB | Flexible semi-structured app data |
| Graph | Nodes/edges/properties | Graph traversal | Neo4j | Relationship-heavy data |
| Relational DBMS | Fixed-schema tuples | SQL, joins, transactions | PostgreSQL | ACID, integrity, relational analytics |

Important:

```text
NoSQL has no single standard data model or API.
```

## RDBMS vs NoSQL

| Dimension | RDBMS | NoSQL |
|---|---|---|
| Schema | Schema first | Often schema on read/flexible |
| Data model | Tables/tuples, 1NF | Key-value, documents, column families, graph |
| Joins | Central feature | Often limited or denormalised |
| Transactions | ACID central | Often weaker or scoped |
| Scaling | Strong single-node + some distributed systems | Often designed for horizontal scaling |
| Consistency | Strong by default | Often tunable/eventual |
| Best use | Integrity-heavy relational workloads | Scale, availability, flexible data, simple access patterns |

Fair answer:

```text
Use an RDBMS when relationships, constraints, joins, and ACID transactions matter. Use a NoSQL store when the access pattern is simpler or more specialised and the priority is scale, availability, flexible schema, or write throughput.
```

## RocksDB And LSM Trees

RocksDB is an embedded persistent key-value store.

Operations:

- `Put(key, value)`
- `Get(key)`
- `Delete(key)`

Architecture:

- writes go to memtable and write-ahead log
- full memtable flushes to immutable SST files
- background compaction merges SST files across levels
- values are opaque to storage engine

Best for:

- high-throughput writes
- SSD/RAM-oriented storage
- application-embedded key-value workloads

Trade-offs:

- no rich querying by value
- reads may consult memtable and multiple SST levels
- compaction cost

## Dynamo

Dynamo is a distributed key-value design prioritising availability and partition tolerance.

Core ideas:

- key-value API
- consistent hashing ring
- virtual nodes for load balancing
- replication to `N` successor nodes
- quorum reads/writes with `R + W > N`
- vector clocks to track causality
- eventual consistency and conflict resolution

CAP:

```text
Dynamo favours availability and partition tolerance, so it weakens immediate consistency and uses eventual consistency plus conflict resolution.
```

Best for:

- always-writable services
- simple primary-key access
- high availability

Bad for:

- complex SQL queries
- secondary lookups
- multi-key transactions
- strong consistency by default

## Cassandra

Cassandra combines Dynamo-like distribution with a BigTable-inspired wide-column model.

Key points:

- consistent hashing/ring
- replication factor, often 3
- quorum-based operations
- gossip membership
- column-family style model

Use when:

- high availability and write scalability are important
- access patterns can be modelled by partition keys

Trade-off:

- data modelling must match query patterns
- joins and ad hoc relational queries are not the focus

## HBase

HBase is a distributed wide-column store on HDFS.

Data model:

```text
(row-key, column, timestamp) -> byte[]
```

Properties:

- sparse rows
- arbitrary columns grouped into column families
- cells versioned by timestamp
- regions partition tables by row-key ranges
- RegionServers manage regions
- HDFS provides replicated storage

Operations:

- `Get`
- `Put`
- `Scan`
- `Delete`
- `CheckAndPut`

Limitations:

- row key is the main index
- no joins
- no rich integrity constraints
- no secondary indexes in the basic model
- data values are byte arrays

Best for:

- huge sparse tables
- row-key point lookup and range scans
- workloads designed around row-key access

## MongoDB

MongoDB is a document store.

RDBMS mapping:

| RDBMS | MongoDB |
|---|---|
| Database | Database |
| Table | Collection |
| Row | Document |
| Column | Field |
| Join-normalised schema | Often denormalised nested document |

Features:

- flexible JSON-like documents
- nested fields and arrays
- secondary indexes, compound indexes, multikey indexes, text/geospatial/hashed indexes
- aggregation pipeline
- auto-sharding
- replica sets
- asynchronous primary-copy replication

MongoDB CAP-ish answer:

```text
MongoDB replica sets use a primary for writes and secondaries for replication. This favours a practical balance: strong writes through the primary by default, high availability through failover, and possible stale reads if clients read from secondaries.
```

## MongoDB Query Optimiser - FPTP

MongoDB has a distinctive first-past-the-post optimiser style in the lecture.

Idea:

- generate candidate plans
- run them step-wise in parallel
- first plan reaching a progress threshold wins

Contrast with classic DBMS:

```text
Traditional cost-based optimisers estimate costs using statistics before execution. MongoDB's FPTP approach empirically races candidate plans for early progress.
```

Pros:

- reflects actual hardware/load
- less dependent on perfect statistics

Cons:

- extra work while candidates race
- may favour plans that return first rows quickly but not always globally best

## NoSQL System Comparison

| System | Category | Main access path | CAP tendency | Good scenario |
|---|---|---|---|---|
| RocksDB | Embedded key-value / LSM | key lookup | Local engine, not a distributed CAP system by itself | Fast embedded storage with write-heavy workload |
| Dynamo | Distributed key-value | key lookup via consistent hash | AP/eventual consistency | Shopping cart/session-like always-writable service |
| Cassandra | Distributed wide-column/key-value hybrid | partition key | Tunable/AP-style | High-write distributed app with predictable queries |
| HBase | Wide-column on HDFS | row key, range scan | HDFS-backed availability; no SQL/transactions | Massive sparse time/versioned data |
| MongoDB | Document store | document fields and indexes | Primary-copy replication with tunable read preference | Flexible JSON app data with indexed fields |
| PostgreSQL | RDBMS | SQL, indexes, joins | Strong consistency on one DBMS | Relational integrity, joins, transactions |

## Representative Problems

### Problem 1 - Give Two Different NoSQL Systems

Example answer:

```text
Dynamo is a distributed key-value store. It supports simple get/put by key, uses consistent hashing and replication, and prioritises high availability with eventual consistency. It is suitable for a shopping cart or session store where writes should remain available and conflicts can be reconciled.

MongoDB is a document store. It stores nested JSON-like documents in collections, supports indexes on document fields, and offers flexible schema. It is suitable for an application profile/content system where records have nested fields and schema evolves over time.

They differ in data model and query capability: Dynamo treats values as opaque objects and has key-based access, while MongoDB understands document fields and can query/index them.
```

### Problem 2 - CAP For Those Systems

```text
Dynamo favours availability and partition tolerance, accepting eventual consistency and possible multiple versions.
MongoDB replica sets use primary-copy replication; writes normally go to the primary. It can provide stronger consistency when reading from primary, while read preference to secondaries can improve availability/read scaling at the cost of possible staleness.
```

### Problem 3 - Dynamo vs HBase vs MongoDB

| Feature | Dynamo | HBase | MongoDB |
|---|---|---|---|
| Category | Key-value | Wide-column | Document |
| Data model | Opaque value by key | Row key, column family, timestamp | JSON-like document |
| Query | Get/put by key | Get/scan by row key | Field predicates, indexes, aggregation |
| Joins | No | No | Limited/not central |
| Distribution | Consistent hashing + replication | HDFS regions + RegionServers | Sharding + replica sets |
| Best for | Always-writable key access | Huge sparse row-key data | Flexible nested documents |

### Problem 4 - PostgreSQL vs MongoDB

```text
PostgreSQL uses fixed relational schemas, SQL, joins, constraints, and ACID transactions. MongoDB stores flexible nested documents in collections and often denormalises related data into one document. PostgreSQL is better for integrity-heavy relational workloads; MongoDB is better when document shape varies and application queries naturally fetch/update whole nested objects.
```

## Core Things To Memorise

- Key-value = simple key lookup, high scale, limited queries.
- Wide-column = row-key oriented sparse/versioned data.
- Document = flexible nested JSON-style records with field indexes.
- Dynamo = AP/eventual consistency, consistent hashing, vector clocks.
- HBase = row-key range access on HDFS, no joins.
- MongoDB = flexible documents, secondary indexes, primary-copy async replication.
- NoSQL justification must mention data model, access pattern, consistency, and trade-off.

