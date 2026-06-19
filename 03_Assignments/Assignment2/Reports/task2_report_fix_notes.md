# Task 2 Report Fix Notes

Use this as the Task 2 source of truth for the report/demo. These values come from:

- `task2_final_output.txt` for PostgreSQL output tables, timing runs, averages, and EXPLAIN ANALYZE.
- `data3404_y26s1_assignment2_TUT05-AssignmentGroup-07.ipynb` for Databricks/Spark output and runtime.
- `data3404_y26s1_assignment2_queries.sql` for the final PostgreSQL query and index definitions.

## Files Created For Report Figures

Insert these figures in the Task 2 report section:

- `report_assets/task2_pg_runtime_avg_bar.png`
- `report_assets/task2_pg_runtime_runs_dot.png`
- `report_assets/task2_pg_speedup_bar.png`
- `report_assets/task2_large_pg_vs_databricks.png`
- `report_assets/task2_execution_flow_summary.png`

The raw values behind the plots are also saved here:

- `report_assets/task2_runtime_summary.csv`
- `report_assets/task2_runtime_runs.csv`

## Main Correction

The current PDF still contains old Task 2 numbers from the earlier partial-index experiment. Replace those. The final group version uses:

- GIN on `Listings_*.amenities`
- B-tree on `Listings_*(city_id, neighbourhood)`
- B-tree on `Reviews_*(listing_id)`
- GIN trigram on `Reviews_*.comments`

The final measured result is mixed:

- Small improves from 1.944s to 1.320s.
- Medium becomes slower from 12.211s to 15.553s.
- Large slightly improves from 24.911s to 24.451s.
- Databricks Large averages 9.589s, faster than PostgreSQL Large in this final run.

Do not say PostgreSQL with indexes ran in 0.419s. Do not say Databricks averaged 28.325s. Do not mention the old partial indexes `idx_t2_reviews_*_positive_listing_date`, `idx_t2_listings_*_wifi_join`, or `idx_t2_hosts_*_verified` as the final index set.

## PostgreSQL Query Output Tables

### Small Dataset

| Rank | City | Neighbourhood | Listings | Positive Reviews | Avg Rating | Most Recent Review |
|---:|---|---|---:|---:|---:|---|
| 1 | Melbourne | Melbourne | 363 | 1874 | 4.75 | 2025-09-08 |
| 2 | Sydney | Sydney | 227 | 1222 | 4.71 | 2025-09-11 |

### Medium Dataset

| Rank | City | Neighbourhood | Listings | Positive Reviews | Avg Rating | Most Recent Review |
|---:|---|---|---:|---:|---:|---|
| 1 | Melbourne | Melbourne | 1913 | 10670 | 4.74 | 2025-09-09 |
| 2 | Sydney | Sydney | 1030 | 5506 | 4.73 | 2025-09-11 |
| 3 | Melbourne | Port Phillip | 515 | 2542 | 4.81 | 2025-09-02 |
| 4 | Melbourne | Yarra | 423 | 2166 | 4.82 | 2025-09-09 |
| 5 | Melbourne | Yarra Ranges | 278 | 1613 | 4.89 | 2025-08-31 |
| 6 | Sydney | Waverley | 317 | 1373 | 4.81 | 2025-09-09 |
| 7 | Brisbane | South Brisbane | 156 | 1285 | 4.73 | 2026-01-15 |
| 8 | Melbourne | Stonnington | 242 | 1042 | 4.80 | 2025-09-11 |
| 9 | Brisbane | Brisbane City | 203 | 875 | 4.78 | 2026-01-13 |
| 10 | Sydney | Randwick | 189 | 827 | 4.80 | 2025-09-09 |

### Large Dataset

| Rank | City | Neighbourhood | Listings | Positive Reviews | Avg Rating | Most Recent Review |
|---:|---|---|---:|---:|---:|---|
| 1 | Melbourne | Melbourne | 3688 | 20250 | 4.73 | 2025-09-11 |
| 2 | Sydney | Sydney | 2071 | 10878 | 4.73 | 2025-09-11 |
| 3 | Melbourne | Port Phillip | 1011 | 4809 | 4.81 | 2025-09-10 |
| 4 | Melbourne | Yarra | 800 | 3959 | 4.83 | 2025-09-09 |
| 5 | Melbourne | Yarra Ranges | 542 | 3228 | 4.88 | 2025-09-07 |
| 6 | Sydney | Waverley | 654 | 2668 | 4.80 | 2025-09-11 |
| 7 | Brisbane | South Brisbane | 332 | 2653 | 4.73 | 2026-01-15 |
| 8 | Melbourne | Stonnington | 510 | 2139 | 4.80 | 2025-09-11 |
| 9 | Brisbane | Brisbane City | 435 | 1999 | 4.78 | 2026-01-13 |
| 10 | Sydney | Randwick | 364 | 1731 | 4.80 | 2025-09-09 |

## PostgreSQL Runtime Tables

### Individual Runs

| Dataset | Index State | Run 1 (ms) | Run 2 (ms) | Run 3 (ms) |
|---|---|---:|---:|---:|
| Small | Without indexes | 2002.948 | 1928.970 | 1900.034 |
| Small | With indexes | 1561.368 | 1207.888 | 1190.227 |
| Medium | Without indexes | 12237.306 | 11687.920 | 12708.533 |
| Medium | With indexes | 16697.534 | 14735.998 | 15225.753 |
| Large | Without indexes | 26505.481 | 24156.945 | 24071.340 |
| Large | With indexes | 22875.007 | 24383.098 | 26093.752 |

### Average Summary

| Dataset | Without Indexes Avg (ms) | With Indexes Avg (ms) | Speedup Factor | Runtime Reduction |
|---|---:|---:|---:|---:|
| Small | 1943.984 | 1319.828 | 1.47x | 32.11% |
| Medium | 12211.253 | 15553.095 | 0.79x | -27.37% |
| Large | 24911.255 | 24450.619 | 1.02x | 1.85% |

## Databricks Large Dataset Output

### Databricks Runtime

| Run | Runtime (s) |
|---:|---:|
| 1 | 10.526 |
| 2 | 9.645 |
| 3 | 8.595 |
| Average | 9.589 |

### Databricks Result Table

| Rank | City | Neighbourhood | Listings | Positive Reviews | Avg Rating | Most Recent Review |
|---:|---|---|---:|---:|---:|---|
| 1 | Melbourne | Melbourne | 3636 | 20028 | 4.73 | 2025-09-11 |
| 2 | Sydney | Sydney | 2039 | 10649 | 4.73 | 2025-09-11 |
| 3 | Melbourne | Port Phillip | 985 | 4706 | 4.81 | 2025-09-10 |
| 4 | Melbourne | Yarra | 787 | 3888 | 4.83 | 2025-09-09 |
| 5 | Melbourne | Yarra Ranges | 528 | 3161 | 4.88 | 2025-09-07 |
| 6 | Brisbane | South Brisbane | 328 | 2631 | 4.73 | 2026-01-15 |
| 7 | Sydney | Waverley | 646 | 2626 | 4.80 | 2025-09-11 |
| 8 | Melbourne | Stonnington | 501 | 2120 | 4.80 | 2025-09-11 |
| 9 | Brisbane | Brisbane City | 432 | 1980 | 4.78 | 2026-01-13 |
| 10 | Sydney | Randwick | 357 | 1664 | 4.79 | 2025-09-09 |

## PostgreSQL vs Databricks Comparison

| Platform | Large Avg Runtime (s) | Notes |
|---|---:|---|
| PostgreSQL without indexes | 24.911 | Baseline local PostgreSQL run |
| PostgreSQL with final Task 2 indexes | 24.451 | Slightly faster than baseline, but only 1.02x |
| Databricks/Spark CSV temp tables | 9.589 | Faster in this final experiment due to parallel Spark/Photon execution |

Suggested conclusion:

In the final experiment, Databricks was faster than PostgreSQL on the large Task 2 query. PostgreSQL indexes gave only a small improvement on the large table and slowed the medium table. The EXPLAIN ANALYZE output shows why: the trigram GIN index can narrow the text search, but many rows still require rechecking for the exact `ILIKE` predicates, and the query still needs joins and grouping after the review filtering. Databricks does not use PostgreSQL-style indexes, but it can scan and process the CSV-backed tables in parallel using Spark/Photon. This made Databricks faster for the final large-dataset run.

## Execution Plan Explanation

### PostgreSQL Plan

Before indexing, PostgreSQL mainly used sequential or parallel sequential scans on the review tables. This means it read through the review rows to find comments containing `great place` or `clean place`, then grouped positive reviews by `listing_id`, joined to listings and hosts, filtered to Wifi and verified hosts, and finally grouped by city/neighbourhood.

After indexing, the small-dataset EXPLAIN ANALYZE shows PostgreSQL used the trigram index on comments:

- `Bitmap Index Scan on idx_reviews_small_comments_trgm`
- `Bitmap Heap Scan on reviews_small`

This means PostgreSQL used the trigram index to find candidate comments, then visited the heap/table rows to verify the exact `ILIKE` condition. The final runtime improved on small but not dramatically overall, because many candidate text rows still had to be checked and the final aggregation still had to be performed.

### Databricks Physical Plan

The Databricks EXPLAIN plan shows the Spark/Photon execution pipeline:

- `FileScan csv`: reads the CSV-backed temp tables.
- `PhotonFilter`: applies filters such as Australia, verified host, Wifi, and positive review text.
- `PhotonGroupingAgg`: performs the two aggregations: first by `listing_id` for positive reviews, then by city/neighbourhood for final results.
- `PhotonBroadcastHashJoin`: broadcasts small dimension tables such as Cities, Hosts, and Neighbourhoods where useful.
- `PhotonShuffleExchange`: redistributes rows across workers for joins and grouping.
- `PhotonTopK`: applies the `ORDER BY ... LIMIT 10`.
- `AdaptiveSparkPlan`: Spark can adjust parts of the execution strategy at runtime.

In plain English: Spark reads the CSV files, filters the rows, shuffles data by join/group keys, aggregates the review counts, joins location names, then returns the top 10 neighbourhoods.

## Where To Get Screenshots

### PostgreSQL Screenshots

Use `task2_final_output.txt` or the pgAdmin/psql output:

- Screenshot the PostgreSQL output tables for Small, Medium, and Large.
- Screenshot the timing summary table.
- Screenshot the small EXPLAIN ANALYZE before and after indexes if the report needs execution-plan evidence.

### Databricks Screenshots

In the final notebook:

1. Run the Task 2 runtime cell in Section 2.
2. Screenshot the printed runtimes and final result table.
3. Run the Task 2 EXPLAIN cell.
4. Screenshot the top part of the plan showing `PhotonTopK`, `PhotonGroupingAgg`, `PhotonShuffleExchange`, and `FileScan csv`.
5. If Databricks gives a Query Profile / Spark UI button, use that instead of the raw EXPLAIN text:
   - Open the executed cell details.
   - Click the SQL execution / Query Profile / Spark UI link.
   - Screenshot the visual DAG/operator view.

If the visual query profile is not available, use the `task2_execution_flow_summary.png` figure plus a trimmed EXPLAIN screenshot.

## Section-by-Section Report Fixes

### Section 3.2 Methodology

Mostly keep it, but make sure it says the final ranking is by `num_positive_reviews DESC`, with `num_listings DESC` only as a tie-breaker.

Use this wording:

Task 2 uses two CTEs within one SQL statement. The first CTE, `positive_reviews`, filters review comments to the assignment's positive-review definition and aggregates by `listing_id`. The second CTE, `eligible_listings`, joins those per-listing positive-review counts to listings and hosts, keeping only verified-host listings with Wifi. The final query joins city and neighbourhood names, filters to Australia, groups by city/neighbourhood, keeps neighbourhoods with at least 650 positive reviews, and ranks primarily by the number of positive reviews.

### Section 4.2.1 Query Outputs

Replace the messy timing table currently at the start of this section with the PostgreSQL Small/Medium/Large output tables above. At minimum include the Large table in the main text and put Small/Medium in the appendix. Then add one sentence:

The final ordering uses `num_positive_reviews DESC` as the primary ranking criterion, matching the Task 2 requirement to return the top neighbourhoods by positive reviews.

Important: the current report's Large table is still ordered mostly by `num_listings`, so it is not the final Task 2 answer. In the corrected PostgreSQL Large table, `Yarra Ranges` comes before `Waverley`, `South Brisbane` is rank 7, and `Moreland` drops out of the top 10.

### Section 4.2.2 Index Performance and Optimization

Replace the old table with the "Average Summary" table above. Add `task2_pg_runtime_avg_bar.png` and `task2_pg_speedup_bar.png` after the table.

Replace the old paragraph with:

The final Task 2 index set gave mixed performance. On the small dataset, runtime improved from 1943.984 ms to 1319.828 ms, a 1.47x speedup. On the large dataset, runtime improved only slightly from 24911.255 ms to 24450.619 ms, a 1.02x speedup. On the medium dataset, the indexed run was slower, increasing from 12211.253 ms to 15553.095 ms. This shows that indexes are not automatically beneficial: they help only when the cost saved by indexed access is greater than the overhead of using and rechecking the index. For this query, the trigram index can reduce part of the text search, but many matching candidates still need exact `ILIKE` rechecks and the query still performs joins and aggregations.

### Section 4.2.3 PostgreSQL vs Databricks SQL

Replace the current comparison with the PostgreSQL vs Databricks comparison table above. Add `task2_large_pg_vs_databricks.png` after the table.

Replace the old paragraph with:

For the final large-dataset comparison, Databricks averaged 9.589 seconds across three runs, while PostgreSQL averaged 24.451 seconds with the final Task 2 indexes. Databricks was therefore about 2.55x faster than indexed PostgreSQL in this run. This differs from the earlier partial-index experiment because the final index set follows the agreed checklist and uses general-purpose GIN/B-tree/trigram indexes rather than highly selective partial indexes. PostgreSQL still benefits from indexes in some cases, but the final plan does not remove the cost of comment filtering and aggregation. Spark/Databricks can process the CSV-backed tables in parallel using Photon, which explains the faster large-dataset runtime here.

### Appendix B

Replace the old Task 2 SQL and old partial indexes. The final query must show:

- `ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC`
- `amenities @> ARRAY['Wifi']::text[]` in PostgreSQL
- GIN amenities indexes
- B-tree city/neighbourhood indexes
- B-tree review listing_id indexes
- GIN trigram comments indexes
- `CREATE EXTENSION IF NOT EXISTS pg_trgm;`
- `ANALYZE;`

### Discussion / Conclusion

Remove claims that Task 2 indexing gave a huge improvement. Replace with:

Task 2 shows that index design must be tested against actual execution plans and runtimes. The final general-purpose index set helped on the small dataset, had very small benefit on the large dataset, and slowed the medium dataset. This is because PostgreSQL still had to verify many candidate text matches and perform grouping and joining. The comparison also shows that Databricks can outperform local PostgreSQL for this large analytical query when Spark/Photon parallelism offsets the lack of traditional indexes.

## Google Docs AI Prompts

Use these only after pasting the exact numbers into the document, so it does not invent values.

### Prompt 1: Rewrite Task 2 Methodology

Rewrite Section 3.2 for clarity, but keep all technical details and do not change the data values. Explain that Task 2 uses one SQL statement with two CTEs: `positive_reviews` and `eligible_listings`. Make clear that CTEs are not separate materialised result tables here; they are part of the same SQL statement. Explain that the final ranking is by `num_positive_reviews DESC`, with `num_listings DESC` as a tie-breaker.

### Prompt 2: Rewrite Task 2 Index Performance

Rewrite Section 4.2.2 using these exact timing values: Small without indexes 1943.984 ms, Small with indexes 1319.828 ms, Medium without indexes 12211.253 ms, Medium with indexes 15553.095 ms, Large without indexes 24911.255 ms, Large with indexes 24450.619 ms. Explain that the final index set had mixed results: small improved, large improved only slightly, and medium became slower. Do not claim a huge speedup. Mention that the trigram index helps search comment text but still requires exact rechecks and later joins/grouping.

### Prompt 3: Rewrite PostgreSQL vs Databricks

Rewrite Section 4.2.3 using these exact values: PostgreSQL Large without indexes 24.911 seconds, PostgreSQL Large with final indexes 24.451 seconds, Databricks/Spark CSV temp tables 9.589 seconds average over three runs. Explain that Databricks was about 2.55x faster than indexed PostgreSQL in the final experiment, likely due to Spark/Photon parallel execution. Do not mention the old 0.419 second PostgreSQL result or the old 28.325 second Databricks result.

### Prompt 4: Make Physical Plan Explanation Shorter

Turn this physical-plan explanation into a concise report paragraph: Databricks uses `FileScan csv` to read the CSV-backed temporary tables, `PhotonFilter` to apply filters, `PhotonGroupingAgg` for the per-listing and per-neighbourhood aggregations, `PhotonBroadcastHashJoin` for smaller lookup-table joins, `PhotonShuffleExchange` to redistribute rows for joins/grouping, and `PhotonTopK` to apply the final order and limit. Explain that this means Spark scans, filters, shuffles, aggregates, and sorts in parallel.

## Demo Checklist

- [ ] Show that Task 2 is one SQL statement using CTEs, not multiple queries.
- [ ] Explain `positive_reviews`: finds positive review count and latest positive review per listing.
- [ ] Explain `eligible_listings`: keeps verified hosts and exact Wifi listings.
- [ ] Explain final grouping: city/neighbourhood, Australia only, at least 650 positive reviews.
- [ ] Explain final ranking: `num_positive_reviews DESC` first.
- [ ] Explain GIN amenities index: supports array containment `@> ARRAY['Wifi']`.
- [ ] Explain trigram comments index: helps wildcard text search such as `ILIKE '%great place%'`.
- [ ] Explain B-tree `Reviews(listing_id)`: supports grouping/joining by listing.
- [ ] Explain B-tree `Listings(city_id, neighbourhood)`: supports city/neighbourhood join/group keys.
- [ ] Be honest that indexes had mixed performance in the final run.
- [ ] Say Databricks was faster on Large in the final measured comparison.
- [ ] Use the new plots in `report_assets`, not the old report values.
