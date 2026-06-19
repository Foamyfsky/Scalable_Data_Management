# Storage and Files

## What The Storage Layer Does

The storage layer turns logical records into bytes on disk pages, moves pages through memory buffers, and gives higher layers stable record identifiers.

Core tasks:

- organise records into pages and files;
- fetch pages from disk into the buffer pool;
- evict pages when memory is full;
- preserve changes by writing dirty pages back;
- support efficient scans, inserts, deletes, and updates.

## Storage Hierarchy

| Level | Meaning | Main cost concern |
|---|---|---|
| CPU/register/cache | Very fast computation | Not enough capacity |
| Main memory / buffer pool | Holds hot pages | Limited memory and eviction |
| SSD/HDD | Persistent database pages | I/O latency and throughput |
| Distributed storage / object store | Large scale storage | Network, replication, fault tolerance |

## Pages, Records, and Slotted Pages

| Concept | Meaning | Why it matters |
|---|---|---|
| Record/tuple | Physical representation of one row | Used for record-size calculations |
| Page/block | Fixed-size unit of disk I/O | Query cost is often counted in page I/O |
| Slot directory | Page-level array of record offsets | Lets records move inside a page while record IDs stay stable |
| Record ID | Usually page ID plus slot number | Allows indexes to point to records |
| Dirty page | Modified buffer page not yet persisted | Must be written back safely |
| Pin count | Number of active users of a page | Pinned pages cannot be evicted |

Slotted pages are useful for variable-length records. A row can move within the page, but external references still use the same page and slot number.

## Buffer Management

The buffer manager is the DBMS component that decides which disk pages are kept in memory.

| Operation | Meaning |
|---|---|
| Fetch | Load a page from disk into the buffer pool |
| Pin | Mark a page as currently in use |
| Unpin | Release a page after use |
| Evict | Remove a page from the buffer pool |
| Flush | Write a dirty page back to disk |

Common replacement ideas:

| Policy | Idea | Trade-off |
|---|---|---|
| LRU | Evict least recently used page | Simple, but sequential scans can pollute cache |
| MRU | Evict most recently used page | Can help for some scan patterns |
| Clock | Approximate LRU with reference bits | Lower overhead than exact LRU |

## Row Store vs Column Store

| Design | Stores | Best for | Weakness |
|---|---|---|---|
| Row store | All columns of a row together | OLTP, point lookup, inserts/updates, full-row access | Wastes I/O when analytics reads few columns |
| Column store | Values of each column together | OLAP, aggregation, compression, scans over few columns | Reconstructing full rows and frequent updates are harder |

Use a row store when the system frequently reads or writes whole entities. Use a column store when the system scans many rows but only a few attributes.

## Storage Calculation Template

For fixed-size records:

```text
record_size = record_header + null_bitmap + attribute_directory + attribute_bytes
usable_page_space = page_size - page_header
records_per_page = floor(usable_page_space / (record_size + slot_pointer_size))
pages_needed = ceil(number_of_records / records_per_page)
```

For variable-length records, include offsets/lengths and estimate average size. Always state assumptions.

## Worked Example

Question: A table has 1,000,000 records. Each record is 100 bytes. Page size is 4 KB and page header is ignored. How many pages are needed?

```text
records_per_page = floor(4096 / 100) = 40
pages_needed = ceil(1,000,000 / 40) = 25,000 pages
```

Key interpretation: a sequential scan of this table reads about 25,000 pages before considering indexes or caching.

