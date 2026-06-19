# Query Optimization And Plans

## Core Idea

SQL is declarative: it specifies what result is wanted. The optimiser decides how to compute it efficiently.

Main exam question: transform a logical query into better relational algebra and justify a physical plan using statistics, indexes, and operator costs.

## Query Optimisation Steps

| Stage | What happens |
|---|---|
| Parsing | Check syntax and build an internal representation |
| Query rewriting | Expand views, simplify expressions, apply logical rewrites |
| Logical optimisation | Use algebraic equivalences without choosing algorithms |
| Physical optimisation | Choose scans, joins, sorts, indexes, pipelining/materialisation |
| Execution | Run the chosen physical plan |

## Logical vs Physical Optimisation

| Type | Meaning | Examples |
|---|---|---|
| Logical | Rewrite expression while preserving meaning | selection pushdown, projection pushdown, replace cross product + selection with join |
| Physical | Choose concrete execution algorithms | sequential scan vs index scan, hash join vs merge join, sort vs index order |

Good short answer:

```text
Logical optimisation changes the relational algebra expression but not the result. Physical optimisation chooses actual algorithms and access paths for that expression.
```

## Heuristic Optimisations

Common heuristics:

- push selections early
- push projections early
- replace cross product plus predicate with join
- perform most restrictive selections/joins early
- avoid unnecessary sorting
- use indexes when selective and useful

Exam trap:

```text
"Always sort after table scans" is not a valid heuristic.
```

Sorting is useful only if required by later operators or final output.

## Cost-Based Query Optimisation

Cost-based optimisation estimates alternative plan costs and chooses a low-cost plan.

Goal:

```text
Choose the plan with estimated lowest execution cost, often measured in page I/O, CPU, memory, network I/O, and sometimes response time.
```

Statistics needed:

| Statistic | Used for |
|---|---|
| Number of tuples | Estimate scan and join size |
| Number of pages | Estimate I/O |
| Distinct values | Estimate equality selectivity |
| Histograms | Estimate range selectivity |
| Null fraction | Estimate predicates on NULL/non-NULL |
| Most common values | Estimate skewed predicates |
| Index height | Estimate index lookup cost |
| Clustering/locality | Estimate random vs sequential data-page reads |

## Relational Algebra Operators

| Operator | Meaning | SQL intuition |
|---|---|---|
| `pi` | projection | `SELECT columns` |
| `sigma` | selection | `WHERE condition` |
| `x` | cross product | every pair of rows |
| `join` | matching rows from two inputs | `JOIN ... ON` |
| `rho` | rename | aliases / disambiguating attributes |

Join equivalence:

```text
R join_theta S = sigma_theta(R x S)
```

## Sample Exam Query

SQL:

```sql
SELECT e.name, b.building
FROM Employee e, Dept d, Building b
WHERE e.dept_id = d.id
  AND d.bldg_id = b.id
  AND e.sal > 10000;
```

### E1 - Cross Products, Selections, Projections

Use rename to avoid ambiguous `id` attributes.

```text
pi_name,building(
  sigma_dept_id=did AND bldg_id=bid AND sal>10K(
    Employee x rho_did/id(Dept) x rho_bid/id(Building)
  )
)
```

Correct but wasteful because the cross product creates a huge intermediate result.

### E2 - Use Joins

```text
pi_name,building(
  sigma_sal>10K(
    Employee join_dept_id=did
    (rho_did/id(Dept) join_bldg_id=bid rho_bid/id(Building))
  )
)
```

This expresses the real join structure.

### E3 - Push Selection Down

```text
pi_name,building(
  (sigma_sal>10K(Employee) join_dept_id=did rho_did/id(Dept))
  join_bldg_id=bid rho_bid/id(Building)
)
```

This is better because the salary filter reduces `Employee` before joins.

## Left-Deep Query Trees

A left-deep tree has each join's left input as either a base relation or a previous join result, and the right input usually as a base relation.

Why optimisers like left-deep trees:

- smaller search space than all bushy trees
- supports pipelining
- works well with nested-loop style plans
- easy to enumerate in dynamic programming optimisers

Exam answer:

```text
Left-deep is not always globally optimal, but optimisers often consider it because it gives practical plans and a manageable optimisation search space.
```

## PostgreSQL Plan Reading

Use:

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT ...;
```

Look for:

| Plan item | Meaning |
|---|---|
| Sequential Scan | Reads whole table |
| Index Scan | Uses index to find rows or useful order |
| Bitmap Index/Heap Scan | Uses index to identify candidate row locations, then fetches heap pages |
| Nested Loop | Outer tuples probe/scan inner |
| Hash Join | Build/probe hash table for equi-join |
| Merge Join | Inputs sorted on join key |
| Sort | Blocking sort operation |
| Limit | Stops after enough rows if placed early |
| Estimated vs actual rows | Whether statistics/selectivity estimates were accurate |
| Buffers | Disk vs cache activity |

## ORDER BY + LIMIT Optimisation Pattern

If a query joins many rows, sorts them, then keeps only top 30, it may do too much work.

Bad pattern:

```text
join many rows -> sort huge result -> LIMIT 30
```

Better if an index can provide order:

```text
use index to find top 30 rows first -> join only 30 rows
```

Example from tutorial:

- date index alone barely helped because the plan still joined/sorted large data first
- rewriting with subquery `ORDER BY date DESC LIMIT 30` let PostgreSQL use the date index early
- runtime improved strongly

Fair justification:

```text
The index is useful only if the plan can exploit it before expensive joins and sorts. Query structure can block or enable this optimisation.
```

## Representative Problems

### Problem 1 - What Indexes Could A Plan Use?

For the Employee/Dept/Building query:

Useful indexes:

- `Employee(sal)` for salary selection if selective
- `Dept(id)` or renamed `did` for join lookup
- `Building(id)` or renamed `bid` for join lookup
- possibly composite or covering indexes if output columns are included

Statistics needed:

- sizes/pages of all three relations
- selectivity of `sal > 10000`
- distinct values on join keys
- index heights and clustering
- expected join output sizes

### Problem 2 - Car/Trip Optimisation

Query:

```sql
SELECT C.cid, T.tid
FROM Car C, Trip T
WHERE T.cid = C.cid AND C.pod = 7;
```

Logical improvement:

```text
Filter Car by pod=7 before joining to Trip.
```

Why:

- if `pod=7` is very selective, only a few cars remain
- then using `Trip(cid)` for those cars is cheap

Tutorial conclusion:

```text
Reduce first, then join. A selective secondary-index path can beat plans that join large tables first.
```

### Problem 3 - Explain Cost-Based Optimisation

Short answer:

```text
Cost-based query optimisation generates alternative physical plans for the same logical query, estimates their execution cost using statistics such as relation size, selectivity, index height, and join cardinality, and chooses the plan with the lowest estimated cost.
```

## Core Things To Memorise

- SQL says what; optimiser chooses how.
- Logical rewrites preserve meaning.
- Cost-based optimisation needs statistics.
- Push selections/projections early, but do not blindly sort.
- Left-deep plans are common because they are practical to search and pipeline.
- `EXPLAIN ANALYZE` reveals actual plan, runtime, row counts, and buffers.
- A useful index must be used at the right point in the plan.

