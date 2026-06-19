# Task 3 Latest Report Update Prompt

Use this prompt in Google Docs AI after the new Databricks notebook run:

The latest Task 3 benchmark comes from `data3404_y26s1_assignment2_TUT05-AssignmentGroup-07 2026-05-28 07_03_16.ipynb`, cell 22, titled `Task 3 Clean Runtime Benchmark Add-on`. Replace the current Table 19 and the text below it with the corrected values and explanation below. Keep the existing report style: tables centred, readable, and figure/table captions in Times New Roman, italic, 11 pt.

## Replace Table 19

Replace the current Table 19 in Section 4.3.3 with this table:

| Dataset | Listings | Reviews | CSV Run 1 (s) | CSV Run 2 (s) | CSV Run 3 (s) | CSV Avg (s) | Delta/Parquet Run 1 (s) | Delta/Parquet Run 2 (s) | Delta/Parquet Run 3 (s) | Delta/Parquet Avg (s) | Speedup |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Small | 10,800 | 442,000 | 4.883 | 4.452 | 4.717 | 4.684 | 3.008 | 2.855 | 2.986 | 2.950 | 1.59x |
| Medium | 54,000 | 2,210,000 | 6.835 | 6.112 | 6.592 | 6.513 | 2.982 | 3.409 | 3.029 | 3.140 | 2.07x |
| Large | 108,464 | 4,424,387 | 10.587 | 10.364 | 10.232 | 10.394 | 3.014 | 4.371 | 4.521 | 3.969 | 2.62x |

Caption:

Table 19: Task 3 Runtime Comparison - CSV vs Delta/Parquet Across Dataset Sizes

## Replace Figures 6 And 7

Remove the old Task 3 figures that were based on the previous N/A table. Insert these updated figures:

1. `report_assets/task3_csv_vs_delta_avg_runtime_bar.png`
   Caption: Figure 6: Task 3 Average PySpark Runtime for CSV and Delta/Parquet

2. `report_assets/task3_delta_speedup_bar.png`
   Caption: Figure 7: Task 3 Delta/Parquet Speedup Over CSV

Optional, if there is space:

3. `report_assets/task3_runtime_runs_dot.png`
   Caption: Figure 8: Task 3 Individual Runtime Runs and Averages

If adding the optional Figure 8 makes the report too long or crowded, keep only Figures 6 and 7.

## Replace Paragraph Under Table 19 / Figures

Replace the current paragraph below Figures 6 and 7 with:

The updated Task 3 benchmark compares the same PySpark occupancy workflow using CSV-backed input and Delta/Parquet-backed tables. Each dataset was run three times in both formats, and the average runtime was calculated. Delta/Parquet was faster for all three dataset sizes: the small dataset improved from 4.684 seconds to 2.950 seconds, the medium dataset improved from 6.513 seconds to 3.140 seconds, and the large dataset improved from 10.394 seconds to 3.969 seconds. This corresponds to speedups of 1.59x, 2.07x, and 2.62x respectively.

These results show why physical data design matters in Spark. CSV files are row-oriented text files, so Spark must parse the text input and infer/read fields during execution. Delta tables use Parquet columnar storage internally, allowing Spark to read the required columns more efficiently and benefit from table metadata. The benchmark excludes the initial Delta table creation time from the measured runs, so it represents the repeated-query benefit of using an optimised storage format after conversion.

## Fix Section 4.3.2 Wording

In Section 4.3.2, remove the sentence saying that the Delta/Parquet measurement only exists for the small dataset and includes table creation. Replace that part with:

The final benchmark creates the Delta tables once and then measures the same Task 3 query three times on both CSV and Delta/Parquet inputs. Therefore, the timings in Table 19 compare repeated query execution after the physical design has been prepared, rather than including the one-off conversion cost.

## Fix Conclusion

In the conclusion, the statement about Delta/Parquet performance gains is now supported by the updated benchmark. Keep the conclusion, but make it more precise:

Task 3 shows that Spark performance depends strongly on physical data design. In the updated benchmark, Delta/Parquet reduced runtime across the small, medium, and large datasets because Spark could read columnar data more efficiently than raw CSV text. Across the assignment, the strongest optimisation gains came from reducing expensive scans, avoiding repeated CSV parsing, and choosing physical designs that match the query workload.

## Check Values

Before exporting the final PDF, check that:

- Table 18 still shows Melbourne Large occupancy results and should not be replaced by the Sydney benchmark output.
- Table 19 uses the values above from the latest notebook cell 22.
- Figures 6 and 7 use the new `task3_csv_vs_delta...` and `task3_delta_speedup...` plots, not the old plots with N/A values.
- The text no longer says Delta/Parquet was only tested for Small.
- No table is cropped in the final PDF.

## Update Skylar Contribution

In the Group Contribution Statement, replace Skylar's contribution with this polished version:

Executed the performance benchmarking across the small, medium, and large datasets in both PostgreSQL and Databricks. Recorded execution times, compiled the results into tables, and generated the comparative runtime graphs used in the report.
