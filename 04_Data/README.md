# Data

This folder contains local AirBnB data and schema material.

## Layout

| Folder | Contents | Git status |
|---|---|---|
| `Airbnb/Raw_CSV` | Raw CSV files for hosts, listings, reviews, cities, neighbourhoods | Ignored because several files are very large |
| `Airbnb/Schema` | PostgreSQL schema file | Tracked if small |

## Data Design Notes

The AirBnB dataset is useful for practising:

- schema design and loading;
- join queries across listings, hosts, reviews, and locations;
- indexing and selectivity decisions;
- batch processing over CSV files;
- comparing local PostgreSQL execution with Spark/Databricks execution.

When choosing a processing platform, decide from data size and workload:

| Situation | Likely fit |
|---|---|
| Small/medium structured data with joins and constraints | PostgreSQL |
| Large files, repeated analytics, ETL, or transformations | Spark/Databricks |
| Live unbounded events | Kafka + Flink/Spark Streaming |
| Flexible nested app data | MongoDB or another document store |

