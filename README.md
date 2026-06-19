# DATA3404 Scalable Data Management

This vault is organised as a learning archive for DATA3404. It keeps the original course files local, but adds a clean reading path and rewritten notes that explain the course as a sequence of ideas rather than as last-minute exam review.

## How The Course Develops

The course starts with a single-machine DBMS and gradually expands the same ideas to distributed and streaming systems:

1. Data platform principles: data independence, declarative querying, and physical design trade-offs.
2. Storage layer: pages, records, files, buffer management, row stores, and column stores.
3. Access paths: B+ trees, hash indexes, bitmap indexes, LSM trees, and when an index helps or hurts.
4. Query execution: scans, sorting, join algorithms, pipelining, materialisation, and cost formulas.
5. Query optimisation: relational algebra, equivalent rewrites, statistics, plan trees, and cost-based choices.
6. Distributed data management: CAP, partitioning, replication, sharding, and distributed joins.
7. Distributed processing: HDFS, MapReduce, Spark, Databricks, lazy evaluation, shuffles, and file formats.
8. Streams and NoSQL: Kafka, Flink, windows, watermarks, key-value stores, wide-column stores, document stores, and CAP trade-offs.

## Folder Guide

| Folder | What is inside | How to use it |
|---|---|---|
| `00_Course_Overview` | Course map, folder guide, recommended reading order | Start here when returning to the vault |
| `01_Lecture_Slides` | Original lecture PDFs | Primary source for definitions and diagrams |
| `02_Tutorials` | Weekly tutorial handouts | Practice the concepts after reading the notes |
| `03_Assignments` | Assignment handouts, SQL, notebooks, reports, outputs | Applied examples using PostgreSQL, Spark, Databricks, and AirBnB data |
| `04_Data` | Local dataset layout and schema notes | Large raw CSVs are kept local and ignored by git |
| `05_Learning_Materials` | Rewritten general course notes | Main study/read path |
| `06_Reference_Notes` | Extra PDFs and older references | Secondary references |
| `07_Assessment_Review` | Previous exam review notes and generated cheat sheet | Optional assessment-focused layer |
| `99_Archive` | Source zips, pasted images, extraction wrappers | Kept for traceability, not for daily reading |

## Recommended Reading Order

Use this order for learning:

1. `00_Course_Overview/Course_Learning_Path.md`
2. `05_Learning_Materials/Course_Notes/00 - Course Map.md`
3. `05_Learning_Materials/Course_Notes/01 - Storage and Files.md`
4. `05_Learning_Materials/Course_Notes/02 - Indexing and Access Paths.md`
5. `05_Learning_Materials/Course_Notes/03 - Query Execution Sort and Join.md`
6. `05_Learning_Materials/Course_Notes/04 - Query Optimization and Relational Algebra.md`
7. `05_Learning_Materials/Course_Notes/05 - Distributed Data Management.md`
8. `05_Learning_Materials/Course_Notes/06 - Batch Stream Platforms and NoSQL.md`

After each note, open the matching lecture slide and weekly tutorial. The notes explain the concept; the slides give the official phrasing; the tutorials show how the idea is applied.

## GitHub Note

The repository is set up to track learning notes, SQL, notebooks, and lightweight project files. Large raw CSVs, generated screenshots, source zips, and course PDFs are ignored so the repo remains GitHub-safe and avoids accidental redistribution of copyrighted material. The files are still present locally in this vault.

