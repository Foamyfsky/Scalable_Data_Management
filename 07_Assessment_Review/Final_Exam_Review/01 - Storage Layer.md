# Storage Layer

## Core Idea

The storage layer explains how logical rows become bytes on disk pages, how pages move through the buffer pool, and why physical layout changes query cost.

Main exam question: how many pages must be read, written, cached, moved, or skipped?

## Concepts

| Concept | Meaning | Why it matters |
|---|---|---|
| Storage hierarchy | CPU/cache/RAM/SSD/HDD/tape have different speed, cost, volatility | DBMS designs try to reduce slow page I/O |
| Page/block | Fixed-size transfer unit, often 4 KiB or 8 KiB | Cost formulas usually count page I/O |
| Record/tuple | Physical representation of one logical row | Used in storage-size calculations |
| Page header | Metadata for the page | Reduces usable page space |
| Record header | Metadata for the row | Adds per-record overhead |
| Attribute directory | Offset pointers to attributes | Supports variable-length fields and NULLs |
| Slotted page | Slot directory maps stable slot IDs to movable row bytes | Updates can move records without breaking record IDs |
| Buffer pool | In-memory cache of disk pages | Avoids repeated disk reads |
| Dirty page | Modified in memory but not yet written back | Must eventually be flushed for durability |
| Pin count | Number of active users of a page | Pinned pages cannot be evicted |
| Prefetching | Read likely future pages early | Helps sequential scans |

## Storage Hierarchy And SSD/HDD Point

Traditional DBMS cost models count disk I/O because data is too large for RAM and storage access is far slower than memory access.

For SSDs, the assumption mostly still holds:

- SSDs reduce random-access penalty compared with HDDs.
- SSDs are still slower than RAM.
- Sequential vs random access is less different than on HDD.
- Deletes and in-place updates can be more expensive internally, so append/log-structured designs can work well.

Exam wording:

```text
The page-I/O model is still useful because secondary storage is slower than memory, but SSDs weaken the old assumption that random I/O is dramatically worse than sequential I/O.
```

## Record And Page Calculation Formula

For one record:

```text
record size = record header + attribute directory + stored non-null attribute bytes
```

For one page:

```text
usable page space = page size - page header
records per page = floor(usable page space / (record size + slot pointer size))
pages needed = ceil(number of records / records per page)
```

If variable-length fields or NULLs exist, calculate minimum and maximum record sizes separately.

## Slotted Pages

A slotted page stores:

- page header
- slot directory
- records packed into free space

The record ID can be `(PageID, SlotID)`. The slot points to the actual byte offset. If a variable-length record grows, shrinks, or moves inside the page, only the slot offset changes.

Use when explaining:

- variable-length records
- deletion
- compaction
- stable tuple identifiers
- updates that change row size

Trade-off: slot entries consume extra bytes per record.

## File Organisation

| Organisation | Best for | Weakness | Justification line |
|---|---|---|---|
| Heap file | Full scan, inserts, no useful order | Equality/range predicates often scan whole file | Use when most rows are needed or no useful predicate/index exists |
| Sorted file | Equality/range search on sorted attribute | Updates/inserts expensive; unrelated predicates still scan | Use when workload repeatedly searches/ranges on the sort key |
| Row store | OLTP-style queries needing full rows | Reads unused columns in analytical scans | Use when queries fetch/update whole records |
| Column store | OLAP scans/aggregates over few columns | Reconstructing full rows can be expensive | Use when queries read few columns over many rows |
| PAX/hybrid | Combines page-level row grouping with column mini-pages | More complex layout | Useful compromise for cache locality and column access |

### Heap vs Sorted File Access Pattern

If `City` has 136 pages:

| Query | Heap file | Sorted on `id` |
|---|---:|---:|
| `population > 1000000` | 136 I/Os | 136 I/Os |
| `id = 1001` | about `ceil(136/2) = 68` I/Os if unique and stopping early | `ceil(log2 136) = 8` I/Os |
| `name = 'Berlin'` | 136 I/Os | 136 I/Os |

Rule: the access path must match the predicate.

## Row Store vs Column Store

| Question | Row store | Column store |
|---|---|---|
| Physical layout | Values from one row stored together | Values from one column stored together |
| Good for | OLTP, point lookup, updates, full-row reads | OLAP, scans, aggregates, compression |
| Bad for | Large analytical scans over few columns | Frequent full-row updates or row reconstruction |
| Example justification | "The query needs all attributes of selected rows." | "The query aggregates a few attributes across many rows." |

## Buffer Manager

Role of buffer manager:

- receives page requests from operators/access methods
- checks if page is in buffer
- if missing, chooses a frame
- evicts an unpinned page if needed
- writes dirty pages back eventually
- pins pages while in use

Good exam answer:

```text
The buffer manager hides the disk-memory gap by caching disk pages in RAM. It decides when to read pages, which pages to evict, and when dirty pages must be written back. It must respect pin counts so pages currently used by operators are not evicted.
```

## Buffer Replacement

| Policy | Idea                                         | Trade-off                                    |
| ------ | -------------------------------------------- | -------------------------------------------- |
| FIFO   | Evict oldest loaded page                     | Ignores recent/frequent use                  |
| LRU    | Evict least recently used page               | Expensive to maintain exactly                |
| CLOCK  | Cheap LRU approximation using reference bits | Can forget repeated hits quickly             |
| GCLOCK | Uses counters, not just bits                 | More state, but captures frequency better    |
| MRU    | Evict most recently used                     | Useful for some scan patterns, bad generally |
| Random | Evict random frame                           | Simple but unpredictable                     |

CLOCK:

- hit: often leaves hand unchanged in worksheet version
- scan: if bit is 1, set to 0 and continue
- evict first page with bit 0

GCLOCK:

- hit: increment counter
- scan: decrement positive counters
- evict first page with counter 0

## Representative Problems

### Problem 1 - Min/Max Record Size

Schema:

```sql
city(id INTEGER, name VARCHAR(80) NOT NULL, countrycode CHAR(3), population INTEGER NULL)
```

Storage:

- record header = 10 bytes
- 4 attributes, 2-byte offset each
- integer = 4 bytes
- `CHAR(3)` = 3 bytes
- `VARCHAR(80)` can be 0 to 80 bytes
- NULL stores offset only

Solution:

```text
min = 10 + 4*2 + 4 + 0 + 3 = 25 bytes
max = 10 + 4*2 + 4 + 80 + 3 + 4 = 109 bytes
```

### Problem 2 - Minimum Pages

Page size 8192, page header 20, slot pointer 2, minimum record 25, 1000 records.

```text
usable = 8192 - 20 = 8172
records/page = floor(8172 / (25 + 2)) = 302
pages = ceil(1000 / 302) = 4
```

### Problem 3 - Row vs Column Store

Question: A report computes `AVG(price)` and `COUNT(*)` over millions of listings but does not need descriptions or host names.

Answer:

```text
A column store is better because the query only needs a few attributes over many rows. It can skip unused columns and often compress repeated values better. A row store would read unnecessary row fields. The trade-off is that reconstructing full rows and frequent updates can be more expensive in a column store.
```

### Problem 4 - Buffer Manager Role

Short answer:

```text
The buffer manager controls the movement of pages between disk and memory. It reduces disk I/O by caching pages, pins pages while operators use them, tracks dirty pages, and chooses replacement victims when the buffer is full.
```

## Core Things To Memorise

- Page I/O is the central cost unit.
- Slotted pages give stable `(PageID, SlotID)` even if bytes move.
- Sorted files only help predicates on the sort attribute.
- Indexes/storage layout save reads only if they match the workload.
- Row store for full-row OLTP; column store for few-column analytical scans.
- Buffer manager controls temporal access; disk space manager controls physical placement.

