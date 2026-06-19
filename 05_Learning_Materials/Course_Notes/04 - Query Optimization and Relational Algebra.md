# Query Optimization and Relational Algebra

## What Query Optimisation Does

Query optimisation chooses an efficient physical plan for a logical query. The same SQL query can be executed by many equivalent plans with very different costs.

Two broad approaches:

| Optimisation type | Meaning | Example |
|---|---|---|
| Heuristic/rule-based | Apply generally good rewrite rules | Push selections below joins |
| Cost-based | Estimate alternative plan costs using statistics | Choose join order and join algorithms |

## Statistics Used By Cost-Based Optimisers

| Statistic | Used for |
|---|---|
| Number of tuples | Estimate result and join sizes |
| Number of pages | Estimate scan I/O |
| Distinct values | Estimate equality selectivity |
| Histograms | Estimate skew and range selectivity |
| Index height/leaf pages | Estimate index access |
| Clustering factor | Estimate random I/O for unclustered access |

## Common Heuristic Rules

| Rule | Why it helps |
|---|---|
| Push selections early | Reduces rows before joins |
| Push projections early | Reduces tuple width and memory/shuffle cost |
| Join selective/small relations earlier | Reduces intermediate results |
| Replace Cartesian product plus predicate with join | Avoids huge intermediate product |
| Avoid unnecessary sorting | Sorting is expensive unless useful for order, grouping, or merge join |

## Relational Algebra Symbols

| Symbol | Name | Meaning | SQL idea |
|---|---|---|---|
| `R` | relation | A table/relation | `FROM R` |
| `sigma_condition(R)` or `sigma` | selection | Keep rows satisfying condition | `WHERE` |
| `pi_attrs(R)` or `pi` | projection | Keep selected columns | `SELECT attrs` |
| `rho_new(R)` or `rho` | rename | Rename relation/attributes | table aliases |
| `R x S` | Cartesian product | All row pairs | comma join before predicate |
| `R join_condition S` | theta/equi join | Combine rows matching condition | `JOIN ... ON` |
| `R natural join S` | natural join | Join on same-named attributes | `NATURAL JOIN` |
| `R union S` | union | Rows in either relation | `UNION` |
| `R intersect S` | intersection | Rows in both | `INTERSECT` |
| `R - S` | difference | Rows in R but not S | `EXCEPT` |
| `gamma_group;agg(R)` | grouping/aggregation | Group and aggregate | `GROUP BY` |
| `tau_order(R)` | sorting | Order result | `ORDER BY` |
| `delta(R)` | duplicate removal | Remove duplicates | `DISTINCT` |

Note: many lecture notes use Greek symbols such as σ, π, ρ, γ, τ, and δ. The ASCII forms above are easier to type, but the meaning is the same.

## How To Translate SQL Into Relational Algebra

Use this order:

1. Start from `FROM`: list base relations and aliases.
2. Convert `JOIN ... ON` or join predicates into join operators.
3. Convert `WHERE` filters into selections.
4. Push each selection as close as possible to the relation it references.
5. Convert `GROUP BY` and aggregate functions into grouping.
6. Convert `SELECT` list into projection.
7. Add duplicate removal, ordering, or limit if the algebra notation supports it.

## Example Translation

SQL:

```sql
SELECT e.name, d.name
FROM Employee e
JOIN Dept d ON e.dept_id = d.id
WHERE e.salary > 100000 AND d.floor = 10;
```

Direct logical expression:

```text
pi_{e.name, d.name}(
  sigma_{e.salary > 100000 AND d.floor = 10}(
    Employee e join_{e.dept_id = d.id} Dept d
  )
)
```

Optimised logical expression:

```text
pi_{e.name, d.name}(
  sigma_{e.salary > 100000}(Employee e)
    join_{e.dept_id = d.id}
  sigma_{d.floor = 10}(Dept d)
)
```

Why the second is better: it filters both tables before joining, which usually reduces the join input size.

## Left-Deep Plans

A left-deep join plan joins one new base relation at each step, with the previous intermediate result on the left.

Why optimisers like them:

- easier search space than all bushy plans;
- can pipeline intermediate results;
- fit nested-loop and index nested-loop patterns well.

Trade-off: bushy plans can be better for some parallel or independent sub-joins, but they are harder to search exhaustively.

## Plan Justification Template

```text
I first apply selections on [relations] because they reduce cardinality.
Then I join [order] because [small/selective/indexed] inputs reduce intermediate size.
For physical operators, I use [index scan/hash join/sort-merge/etc.] because [predicate/order/memory].
The optimiser would need statistics such as [tuple count/distinct values/histogram/index clustering].
The trade-off is [sort cost/shuffle/random I/O/materialisation/update overhead].
```

