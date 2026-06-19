# Distributed Data And Joins

## Core Idea

Distributed data management stores and processes data across multiple nodes. The main new cost is communication, and the main new correctness issue is consistency under failures.

Main exam question: how should data be partitioned, replicated, queried, and joined across nodes?

## Architectures

| Architecture | Meaning | Strength | Weakness |
|---|---|---|---|
| Shared memory | CPUs share memory and disks | Fast communication | Does not scale far |
| Shared disk | CPUs have private memory but shared disks | Fault tolerance if CPU fails | Disk/interconnect bottleneck |
| Shared nothing | Each node owns CPU, memory, disk | Scales to many nodes | Remote data movement is expensive |

Modern scale-out systems usually prefer shared-nothing clusters.

Scale-up:

- buy bigger machine
- simpler but expensive and limited

Scale-out:

- add commodity nodes
- cheaper/incremental but needs distributed software for consistency, failure handling, and communication

## CAP Theorem

CAP says a networked shared-data system cannot fully guarantee all three during a network partition.

| Letter | Meaning |
|---|---|
| C - Consistency | Reads see the latest agreed value |
| A - Availability | Every request receives a response |
| P - Partition tolerance | System continues despite network split |

Key exam wording:

```text
When a network partition occurs, a distributed system that tolerates partitions must choose whether to preserve consistency by rejecting/stalling some operations, or preserve availability by allowing operations that may see stale/divergent data.
```

## Partitioning And Sharding

Partitioning splits a relation into fragments. Sharding usually means storing horizontal partitions on different sites/nodes.

| Technique | Meaning | Best for | Weakness |
|---|---|---|---|
| Horizontal partitioning | Split rows | Predicates that prune row groups | Skew if key distribution uneven |
| Vertical partitioning | Split columns | Queries needing few attributes | Reconstruction joins may be needed |
| Range partitioning | Partition by value ranges | Range queries and ordered locality | Hot ranges/skew |
| Hash partitioning | Hash key to node | Equality lookup, balanced equi-joins | Poor range locality |
| Round-robin | Deal rows evenly across nodes | Load balance and parallel scan | No predicate locality |
| Hybrid | Combine row and column splits | Complex workloads | More complex management |
| Co-partitioning | Partition related tables on same join key/method | Local joins | Works mainly for equi-joins and chosen join path |

Decision rules:

| Workload clue | Strategy |
|---|---|
| `WHERE state = ...` | Horizontal partition by `state` |
| Query reads only `stationId, commence, state` | Vertical partition so those columns are together |
| Frequent join on `stationId` | Co-partition both tables on `stationId` |
| Equality lookups by key | Hash partition |
| Range queries by salary/date | Range partition |
| Mostly full scans in parallel | Round-robin can help balance |

## Replication

Replication stores copies of data at multiple nodes.

Benefits:

- availability
- fault tolerance
- read load balancing
- local reads

Costs:

- update propagation
- consistency conflicts
- storage overhead
- slower writes if synchronous

## Replication Design Space

| Choice | Meaning | Good for | Trade-off |
|---|---|---|---|
| Total replication | Every site has full copy | Local reads everywhere | Every update everywhere |
| Partial replication | Some fragments copied | Targeted availability/performance | Complex placement metadata |
| Synchronous/eager | Update all required copies before commit | Strong consistency | Slower writes, lower availability under failures |
| Asynchronous/lazy | Commit first, replicas catch up later | Faster writes/availability | Temporary inconsistency |
| Primary-copy | One authoritative writer | Simpler conflict control | Primary bottleneck/failure point |
| Update-anywhere | Any replica accepts writes | Flexibility/local writes | Conflict resolution needed |

Sample exam MC:

```text
Synchronous replication is good for consistency, not performance.
```

Common practical design:

```text
lazy primary-copy replication
```

because it is simpler and performs well, though replicas may be stale.

## HDFS

HDFS is a distributed file system used by Hadoop-style analytics.

Key ideas:

- files split into large blocks, often 64 MB in the lecture
- blocks are replicated, default replication factor 3
- NameNode stores metadata
- DataNodes store actual blocks
- reads ask NameNode for block locations, then read from DataNodes
- NameNode is not in the main data path after metadata lookup

Sample MC from exam:

```text
HDFS uses eager primary-copy style replication and range/block partitioning.
```

Interpretation: files are partitioned into blocks and each block has coordinated replicated copies.

## Distributed Data Independence

Definition:

```text
Users should not have to know where data is located.
```

This extends data independence to distributed placement.

## Distributed Query Processing

New costs compared with centralised DBMS:

- network transfer
- remote reads
- repartition/shuffle
- local site autonomy
- skew and load imbalance

Two execution styles:

| Style | Meaning | Example |
|---|---|---|
| Materialisation | Write full intermediate results, then send/read them | MapReduce |
| Pipelining | Send tuples as they are produced through exchange operators | Volcano model, Flink-like pipelines |

## Distributed Join Algorithms

Main question:

```text
Where are the matching tuples now, and what must move so they meet on the same node?
```

| Strategy | How it works | Use when | Trade-off |
|---|---|---|---|
| Local replicated reference table | Keep small stable table copied to all nodes | Small dimension/reference table | Update cost for replicated table |
| Broadcast join | Send small/filtered relation to all nodes holding large relation | One side small after filters | Copies data to many nodes |
| Distributed shuffle join | Repartition both relations by join key | Large equi-joins | Network shuffle of both sides |
| Distributed parallel hash join | Shuffle by hash on join key, then local hash joins | Large equi-joins | Skew/memory issues |
| Fragment-and-replicate | Partition both sides into grid and replicate fragments | Non-equi joins | High communication cost |

## Representative Distributed Join Costs

### Centralised BNLJ

Given:

- `R = 45,000` pages
- `S = 450` pages
- buffer `B = 46`, so outer block pages = 45 in tutorial convention

Choose smaller `S` as outer:

```text
450 + ceil(450/45) * 45000
= 450 + 10*45000
= 450,450
```

### Broadcast Join With 1 Percent Filter

Given 9 nodes, `S` filters to 1 percent:

```text
filtered S = 1% * 450 = about 5 pages
broadcast cost = 9 * 5 = 45 pages
if R not partitioned, distribute R = 45,000 pages
total movement = 45,045 pages
```

Local join per node:

```text
S_filtered = 5 pages
R_i = 45000 / 9 = 5000 pages
cost = 5 + ceil(5/45)*5000 = 5005
```

### Shuffle Join

Move both relations:

```text
movement = 45000 + 450 = 45,450 pages
R_i = 5000 pages per node
S_i = 50 pages per node
local hash join cost = 5000 + 50 = 5050 per node
```

### Fragment-And-Replicate

If grid is `3 x 3`:

```text
movement = 3 * (45000 + 450) = 136,350 pages
local R_i = 45000 / 3 = 15000
local S_i = 450 / 3 = 150
local BNLJ = 150 + ceil(150/45)*15000 = 60,150
total approx = 136,350 + 60,150 = 196,500
```

Still better than centralised in the tutorial because local joins run in parallel.

## Representative Problems

### Problem 1 - Partition Employee By Location

Relation:

```text
Employee(tfn, name, salary, title, location)
```

Question: partition by `location` and maybe replicate.

Answer pattern:

```text
If queries often filter by location, range/list partitioning by location lets the system route them to the relevant location partition. If salary range queries dominate, salary range partitioning may be better. If point lookups by tfn dominate, hash partitioning by tfn is possible. Replication should be higher for read-heavy stable partitions and lower for frequently updated partitions, because updates to replicas add consistency and propagation cost.
```

### Problem 2 - Primary Copy vs Update Anywhere

```text
Primary-copy replication has one authoritative replica for writes. It simplifies consistency and conflict handling but can bottleneck writes and reduce availability if the primary is unreachable.

Update-anywhere replication allows writes at multiple replicas. It improves flexibility/local writes but needs conflict detection and resolution, especially with lazy propagation.
```

### Problem 3 - Which Distributed Join?

| Scenario | Answer |
|---|---|
| One relation tiny after filter | Broadcast join |
| Both relations large, equi-join | Distributed shuffle/hash join |
| Tables already co-partitioned on join key | Local joins only |
| Non-equi join such as `R.a < S.x` | Fragment-and-replicate |
| Small stable reference table | Replicate reference table |

## Core Things To Memorise

- Partitioning = scale/locality; replication = availability/read performance.
- Range = range locality; hash = equality/balance; round-robin = balanced scans.
- Co-partitioning makes joins local only if both tables use same join key and method.
- CAP trade-off matters during network partitions.
- Synchronous/eager replication favours consistency; asynchronous/lazy favours performance/availability.
- Distributed joins are mostly about reducing network movement.

