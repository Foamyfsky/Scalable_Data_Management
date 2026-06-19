# Query Execution - Sort And Join

## Core Idea

Logical SQL operations such as selection, projection, join, sort, and aggregation must be executed by physical algorithms. The same logical query can have many physical plans.

Main exam question: compare algorithms using page I/O, memory buffers, sortedness, indexes, and materialisation.

## Query Processing Steps

```mermaid
flowchart TD
    A["SQL query"] --> B["Parser"]
    B --> C["Logical plan / relational algebra"]
    C --> D["Optimizer"]
    D --> E["Physical query plan"]
    E --> F["Execution operators"]
    F --> G["Access methods and buffer manager"]
```

Logical operation:

```text
R join S
```

Physical choices:

- nested-loop join
- block nested-loop join
- index nested-loop join
- sort-merge join
- hash join

## Pipelining vs Materialisation

| Technique | Meaning | Use when | Trade-off |
|---|---|---|---|
| Pipelining | Tuples pass directly from one operator to the next | Consumer can use output immediately, result not reused | Lower I/O, but operators must be compatible |
| Materialisation | Intermediate result is written to disk, then read by next operator | Result is reused, blocking operator needed, or plan boundary requires it | Extra write/read I/O |

Example answer:

```text
Pipelining is better when a filter consumes join output immediately because it avoids writing the full join result. Materialisation is useful if the intermediate result is reused or if the next operator requires the complete input, but it costs extra I/O.
```

Blocking operators often include sort and some aggregates because they need much or all input before producing final output.

## Internal vs External Sort

| Type | Meaning | Use when |
|---|---|---|
| Internal sort | Entire data fits in memory | Small relation/intermediate result |
| External sort | Data is larger than memory and must use disk runs | Large table or intermediate result |

Sorting is needed for:

- `ORDER BY`
- duplicate elimination
- some `GROUP BY` strategies
- sort-merge join
- creating sorted runs for other operators

## External Merge Sort

Let:

- `N` = number of pages
- `B` = number of available buffer pages

Formulas:

```text
initial runs R = ceil(N / B)
merge fan-in = B - 1
merge passes = ceil(log_(B-1)(R))
total passes including run generation = 1 + merge passes
total I/O including output = 2N * (1 + merge passes)
two-pass condition = ceil(N / B) <= B - 1
quick two-pass check = B(B - 1) >= N, then verify ceilings
```

Why `B-1`?

One buffer is reserved for output, so at most `B-1` input runs can be merged at a time.

### Sample Exam External Sort

Given `N = 250,000`, `B = 250`.

```text
initial runs = 250000 / 250 = 1000
merge passes = ceil(log_249(1000)) = 2
total I/O = 2 * 250000 * (2 + 1) = 1,500,000
```

## Join Algorithms

| Join | How it works | Best when | Weakness |
|---|---|---|---|
| Simple nested-loop join | For each outer tuple, scan all inner pages | Very small outer or teaching baseline | Very expensive |
| Block nested-loop join | Use memory buffers to hold outer blocks | No index and one relation smaller | Still scans inner repeatedly |
| Index nested-loop join | Scan outer, probe index on inner join key | Outer is small and inner has useful index | Many index probes if outer is large |
| Merge join | Scan both already-sorted inputs together | Inputs already sorted on join key | Needs sorted inputs |
| Sort-merge join | Sort inputs, then merge | Sorting also useful later or no hash option | Sort cost can dominate |
| Hash join | Partition/build/probe by hash on join key | Large unsorted equi-joins | Not for non-equi joins; sensitive to skew/memory |

## Join Cost Formulas

Notation:

- `|R|` = tuples in R
- `bR` = pages in R
- `bS` = pages in S
- `M` = buffer pages
- `c` = cost of one index lookup and data fetch

### Simple Nested-Loop Join

If `R` is outer:

```text
cost = bR + |R| * bS
```

Use fewer tuples as outer.

### Block Nested-Loop Join

If output buffer is reserved:

```text
cost = bR + ceil(bR / (M - 2)) * bS
```

If pipelined and no output buffer is reserved, some worksheets use:

```text
cost = bR + ceil(bR / (M - 1)) * bS
```

Always check the convention in the question.

Use fewer pages as outer.

### Index Nested-Loop Join

If `R` is outer and `S` has index on join key:

```text
cost = bR + |R| * c
```

Index must be on the inner relation's join key.

### Merge Join

If inputs already sorted:

```text
cost = bR + bS
```

If unsorted:

```text
cost = sort(R) + sort(S) + bR + bS
```

### Hash Join

Common approximation:

```text
cost = 3 * (bR + bS)
```

Reason: partition read/write plus final read/probe.

## Internal vs External Join

| Term | Meaning |
|---|---|
| Internal join | Working structure fits in memory, e.g. hash table fits RAM |
| External join | Data exceeds memory, so partitions/runs spill to disk |

For justification:

```text
Use an internal algorithm if the build side fits in memory. Use an external algorithm if the relation is larger than memory and the algorithm must partition or sort on disk.
```

## Representative Problems

### Problem 1 - Join Cost Comparison

Given:

- `R`: 20,000 tuples, 25 tuples/page -> `bR = 800`
- `S`: 45,000 tuples, 30 tuples/page -> `bS = 1500`
- `M = 22`
- join on `C`

Simple NLJ:

```text
R outer = 800 + 20000*1500 = 30,000,800
S outer = 1500 + 45000*800 = 36,001,500
```

Block NLJ with `R` outer, `M-2 = 20`:

```text
800 + ceil(800/20)*1500 = 800 + 40*1500 = 60,800
```

Merge join if already sorted:

```text
800 + 1500 = 2300
```

Sort-merge if unsorted and sort costs are `4800` and `9000`:

```text
4800 + 9000 + 2300 = 16,100
```

Hash join:

```text
3*(800 + 1500) = 6900
```

Ranking in this scenario:

```text
already-sorted merge < hash join < sort-merge < block nested-loop < simple nested-loop
```

### Problem 2 - Which Join To Use?

Question says: large unsorted equi-join, no useful indexes.

Answer:

```text
Hash join is a strong choice because the join is an equality join and the inputs are large and unsorted. It avoids the full sorting cost of sort-merge join. The trade-off is memory pressure and possible skew; if the build side does not fit, an external hash join partitions to disk.
```

Question says: both inputs already sorted on join key.

Answer:

```text
Merge join is best because it can scan both sorted inputs once. Sorting first is unnecessary, so cost is about bR + bS.
```

Question says: small outer relation, index on inner join key.

Answer:

```text
Index nested-loop join is suitable because each outer tuple can probe the inner index. It becomes bad if the outer relation is large, because many index probes and random fetches accumulate.
```

## Core Things To Memorise

- Sort formulas: `ceil(N/B)`, `ceil(log_(B-1)(ceil(N/B)))`, `2N * passes`.
- Join choice depends on size, sortedness, index availability, memory, and equality vs non-equality.
- Simple NLJ uses tuple count; BNLJ uses page blocks.
- Hash join is for large unsorted equi-joins.
- Merge join is excellent if already sorted.
- Pipelining saves intermediate I/O; materialisation costs write plus read.

