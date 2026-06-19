-- postgresql_task1.sql
-- PostgreSQL Task 1: Melbourne superhost top-10 listings by reviews in 2025.
-- Run this file in psql after loading the AirBnB schema and data.
-- ============================================================
-- DATA3404 Assignment 2 - Task 1
-- PostgreSQL Querying and Indexing
--
-- Goal:
-- Find the top 10 Melbourne listings, by id and listing name,
-- hosted by superhosts and ranked by the number of reviews
-- received in 2025. For each listing, return the number of
-- 2025 reviews and the latest review date.
--
-- The logical query is the same for small, medium and large
-- datasets. The only difference between the blocks is the table
-- scale used for runtime comparison.
--
-- This script is intended to support the report evaluation:
-- 1. Run the query without indexes.
-- 2. Record the output and EXPLAIN ANALYZE plan.
-- 3. Create the selected indexes in the separate indexes script.
-- 4. Run the same query again.
-- 5. Compare execution plans and runtimes.
-- ============================================================


SET search_path = AirBnB, "$user", public;
\timing on

-- === SMALL dataset ===
-- The output should remain identical before and after indexing;
-- only the execution time and query plan should change.
\echo 'Task 1 - SMALL dataset: EXPLAIN ANALYZE'
EXPLAIN ANALYZE
WITH reviews_2025 AS (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Small
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
)
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM reviews_2025 r
JOIN Listings_Small l ON l.id = r.listing_id
JOIN Hosts_Small h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

\echo 'Task 1 - SMALL dataset: run the query 3 times and record average runtime'
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Small
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
) r
JOIN Listings_Small l ON l.id = r.listing_id
JOIN Hosts_Small h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

-- === MEDIUM dataset ===
\echo 'Task 1 - MEDIUM dataset: EXPLAIN ANALYZE'
EXPLAIN ANALYZE
WITH reviews_2025 AS (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Medium
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
)
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM reviews_2025 r
JOIN Listings_Medium l ON l.id = r.listing_id
JOIN Hosts_Medium h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

\echo 'Task 1 - MEDIUM dataset: run the query 3 times and record average runtime'
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Medium
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
) r
JOIN Listings_Medium l ON l.id = r.listing_id
JOIN Hosts_Medium h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

-- === LARGE dataset ===
\echo 'Task 1 - LARGE dataset: EXPLAIN ANALYZE'
EXPLAIN ANALYZE
WITH reviews_2025 AS (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Large
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
)
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM reviews_2025 r
JOIN Listings_Large l ON l.id = r.listing_id
JOIN Hosts h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

\echo 'Task 1 - LARGE dataset: run the query 3 times and record average runtime'
SELECT l.id,
       l.listing_name,
       r.num_reviews,
       r.last_review_date
FROM (
    SELECT listing_id,
           COUNT(*) AS num_reviews,
           MAX(review_date) AS last_review_date
    FROM Reviews_Large
    WHERE review_date >= DATE '2025-01-01'
      AND review_date < DATE '2026-01-01'
    GROUP BY listing_id
) r
JOIN Listings_Large l ON l.id = r.listing_id
JOIN Hosts h ON l.host_id = h.id
JOIN Cities c ON l.city_id = c.id
WHERE c.city_name = 'Melbourne'
  AND trim(lower(h.is_superhost::text)) = 't'
ORDER BY r.num_reviews DESC, l.id ASC
LIMIT 10;

-- Note:
-- Run each query 3 times and record the average runtime in postgresql_readme.md.
-- Keep the same filtering and ordering for all scales to ensure comparability.

-- INDEXES ADDED
CREATE INDEX idx_reviews_small_lid_date
ON Reviews_Small (listing_id, review_date);

CREATE INDEX idx_reviews_medium_lid_date
ON Reviews_Medium (listing_id, review_date);

CREATE INDEX idx_reviews_large_lid_date
ON Reviews_Large (listing_id, review_date);

CREATE INDEX idx_listings_small_host
ON Listings_Small (host_id, city_id);

CREATE INDEX idx_listings_medium_host
ON Listings_Medium (host_id, city_id);

CREATE INDEX idx_listings_large_host
ON Listings_Large (host_id, city_id);
