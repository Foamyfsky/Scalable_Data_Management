# Query Execution: Sort and Join

## Logical vs Physical Operations

SQL describes what result is wanted. A physical query plan describes how the DBMS will compute it.

| Layer | Example | Meaning |
|---|---|---|
| SQL | `SELECT ... FROM ... WHERE ...` | User-level declarative query |
| Logical algebra | selection, projection, join | Equivalent relational expression |
| Physical plan | index scan, hash join, external sort | Concrete algorithms and access paths |

## Pipelining vs Materialisation

| Method | Meaning | Use when | Trade-off |
|---|---|---|---|
| Pipelining | Operator passes tuples directly to next operator | Intermediate output can stream forward | Not possible if next operator needs all input |
| Materialisation | Write intermediate result before next operator | Needed for blocking operators or reuse | Extra I/O and storage |

Blocking operators include sorting, grouping, duplicate elimination, and some joins. They often need all input before producing final output.

## Internal vs External Algorithms

| Term | Meaning | Example |
|---|---|---|
| Internal sort/join | Data structures fit in memory | In-memory sort or hash table |
| External sort/join | Data exceeds memory and uses disk partitions/runs | External merge sort, grace hash join |

The justification is about memory. If all needed pages fit in available buffers, an internal algorithm is cheaper. If not, use an external algorithm designed to minimise disk I/O.

## External Merge Sort

External sorting is used when data is too large to fit in memory.

Given:

- `N` = number of input pages;
- `B` = number of available buffer pages.

Formulas:

```text
initial_runs = ceil(N / B)
merge_fan_in = B - 1
merge_passes = ceil(log_{B-1}(initial_runs))
total_IO = 2N * (1 + merge_passes)
```

The first pass reads chunks of `B` pages, sorts them in memory, and writes sorted runs. Each merge pass reads and writes all `N` pages again.

## Join Algorithms

| Join | How it works | Use when | Weakness |
|---|---|---|---|
| Simple nested-loop | For each tuple in outer, scan inner | Very small data or fallback | Usually very expensive |
| Block nested-loop | Use memory buffers for blocks of outer relation | No index, one relation smaller | Inner is scanned repeatedly |
| Index nested-loop | For each outer tuple, probe inner index | Outer small and inner has useful index | Many random index/data lookups if outer is large |
| Sort-merge join | Sort both sides by join key, then merge | Inputs already sorted or sorting also needed | Sorting cost |
| Hash join | Build hash table on smaller side, probe with larger side | Large equi-joins | Not for non-equi joins; sensitive to skew/memory |

## Cost Intuition

| Workload clue | Likely operator |
|---|---|
| Equi-join and enough memory for smaller side | Hash join |
| Inputs already sorted on join key | Sort-merge join |
| Inner table has index and outer side is small | Index nested-loop join |
| No indexes and one side small enough in blocks | Block nested-loop join |
| Join condition is `<`, `>`, `!=`, or complex | Nested-loop or specialised method; hash join will not fit |

## Worked Example: External Sort

Question: Sort `N = 250,000` pages using `B = 250` buffers.

```text
initial_runs = ceil(250000 / 250) = 1000
merge_fan_in = 249
merge_passes = ceil(log_249(1000)) = 2
total_IO = 2 * 250000 * (1 + 2) = 1,500,000 page I/Os
```

How to explain: because only 250 pages fit in memory at once, the DBMS first creates 1000 sorted runs, then uses 249 input buffers and 1 output buffer to merge runs over two passes.

