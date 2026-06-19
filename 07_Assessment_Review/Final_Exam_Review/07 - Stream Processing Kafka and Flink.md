# Stream Processing, Kafka, And Flink

## Core Idea

Stream processing handles unbounded data in motion. Instead of running one-time queries over stored tables, stream systems run continuous queries over arriving events.

Main exam question: distinguish DBMS vs stream processing, explain Kafka's role, and justify windows/watermarks/stream joins.

## Batch vs Stream

| Dimension | Batch / DBMS | Stream / DSMS |
|---|---|---|
| Data | Bounded stored relations | Potentially unbounded event sequences |
| Query | Transient one-time query | Continuous/persistent query |
| Updates | Inserts/updates/deletes | Mostly appends |
| Answer | Exact over stored data | Often incremental/approximate or windowed |
| Evaluation | Arbitrary plan over finite input | Usually one-pass or stateful online processing |
| Time | Query time over data at rest | Event/ingestion/processing time over data in motion |

Use stream processing when:

- events arrive continuously
- low latency matters
- results must update as data arrives
- data is too fast or unbounded to wait for batch loading

Examples:

- fraud detection
- cybersecurity logs
- IoT sensor data
- online advertising
- clickstream analytics

## Kafka

Kafka is a distributed publish/subscribe messaging and storage system for event streams. It is not itself the main stream query processor.

Terms:

| Term | Meaning |
|---|---|
| Producer | Publishes records |
| Consumer | Reads records |
| Broker | Kafka server storing/serving topic partitions |
| Topic | Named stream/feed |
| Partition | Ordered log segment for a topic |
| Consumer group | Consumers cooperate; each record delivered to one consumer in group |
| Offset | Position in a partition log |
| Replication factor | Number of copies of partition data |

Kafka properties:

- append-only log
- messages ordered within a partition
- durable disk storage
- replication for fault tolerance
- replay possible from offsets
- decouples producers from consumers

Kafka is storage/messaging. Spark Streaming or Flink can process the stream.

## Message Guarantees

| Guarantee | Meaning | Trade-off |
|---|---|---|
| At most once | Message processed zero or one time | Can lose messages |
| At least once | Message processed one or more times | Can duplicate messages |
| Exactly once | Each message effect appears once | Hardest and most expensive |

Lecture note: Kafka commonly provides at-least-once semantics depending on producer/consumer handling. Failures make guarantees complex because producers, brokers, or consumers may crash at awkward times.

## Stream Query Processing

Operators:

| Type | Meaning | Example |
|---|---|---|
| Stateless | Processes each event independently | filter, projection |
| Stateful | Keeps state across multiple events | aggregation, join, window |

State is necessary for:

- counts
- sums/averages
- joins
- deduplication
- windows

Trade-off: state consumes memory/storage and must be checkpointed/recovered.

## Windows

A window turns an infinite stream into a finite relation that can be queried.

| Window type | Meaning | Use case |
|---|---|---|
| Tumbling | Fixed, non-overlapping windows | Count events per minute |
| Sliding | Fixed size, overlapping windows with slide interval | Rolling average |
| Session | Variable windows separated by inactivity | User sessions |
| Tuple-count | Last N tuples | Count-based monitoring |
| Punctuation/marker | End indicated by special marker | Domain-defined completion |

Exam answer:

```text
Windows are needed because aggregations and joins require finite input, but a stream is unbounded.
```

## Time Semantics

| Time notion | Meaning |
|---|---|
| Event time | When event actually happened |
| Ingestion time | When system received event |
| Processing time | Worker wall-clock time when processed |

Event time is best when correctness depends on when events occurred, but it must handle out-of-order and late events.

## Watermarks

A watermark estimates progress in event time.

Meaning:

```text
The system believes that events up to timestamp T have mostly arrived, so event-time windows up to T can be closed or advanced.
```

Why needed:

- out-of-order events
- late data
- deciding when to emit window results
- bounding how long state must be kept

Trade-off:

- aggressive watermark = lower latency but more late events
- conservative watermark = more complete results but higher latency/state

## Stream Joins

Types:

| Join type | Meaning | Key issue |
|---|---|---|
| Stream-table join | Enrich events with stored reference data | Keep reference data fresh without slow lookups |
| Stream-stream join | Join two event streams | Need windows/state to bound matches |
| Symmetric hash join | Maintain hash tables for both streams and probe opposite side on arrival | State can grow unless bounded by windows |

Stream-table example:

```text
Transaction stream join product/user table to enrich events.
```

Stream-stream example:

```text
Click stream join impression stream within 15 seconds.
```

## Spark Streaming vs Flink

| Feature | Spark Streaming | Flink |
|---|---|---|
| Traditional model | Micro-batches / DStreams | Native pipelined streams |
| Latency | Good, but batch interval matters | Lower-latency continuous pipeline |
| Windows | Fixed/sliding/tumbling windows | Rich event-time/session/window support |
| Time | Supported, especially in structured streaming | Strong event-time/watermark model |
| Fit | Spark ecosystem and batch+stream integration | Stateful low-latency stream processing |

## Representative Problems

### Problem 1 - DBMS vs DSMS

Question: give two differences between data stream processing systems and DBMS.

Answer:

```text
DBMS queries are usually transient queries over bounded stored relations; stream systems run continuous queries over unbounded streams.
DBMS answers are exact over the stored data; stream systems often produce windowed or approximate/incremental answers and must process data in one pass.
```

### Problem 2 - Is Kafka A Stream Processor?

Answer:

```text
No. Kafka is mainly the distributed pub/sub log and storage layer for streams. It stores, orders, replicates, and delivers records. Stream processors such as Flink or Spark read from Kafka and execute continuous queries, windows, joins, and aggregations.
```

### Problem 3 - Why Watermarks?

Answer:

```text
Watermarks let event-time stream processors decide when a window is complete enough to emit results, even if events arrive out of order. They trade result latency against tolerance for late data.
```

### Problem 4 - Batch Or Stream?

Scenario: nightly report over all sales.

```text
Use batch processing because the data is bounded and latency is not immediate.
```

Scenario: detect card fraud within seconds.

```text
Use stream processing because events are unbounded and low-latency response is required.
```

## Core Things To Memorise

- Stream = unbounded sequence of tuples.
- Kafka = pub/sub log and stream storage, not the full processor.
- Stream processors run continuous queries.
- Windowing makes unbounded streams finite enough for aggregation/join.
- Event time differs from processing time.
- Watermarks manage out-of-order/late data.
- Flink is strongly associated with pipelined low-latency stream processing.

