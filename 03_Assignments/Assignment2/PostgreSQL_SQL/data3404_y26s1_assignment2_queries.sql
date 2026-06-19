-- ============================================================
-- DATA3404 Assignment 2 — SQL Script
-- Task 1 and Task 2: Queries and Index Definitions
-- Authors: Carolina López De La Madriz, Andrea Yaretzi Merino
--          Arellano, Skylar He
-- ============================================================

SET search_path = AirBnB, "$user", public;


-- ============================================================
-- TASK 1: Top-10 Melbourne listings by a superhost with the
--         most reviews in 2025, and date of latest review
-- ============================================================

-- Authors: Carolina López De La Madriz and Andrea Yaretzi Merino Arellano

-- ── Small dataset ────────────────────────────────────────────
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

-- ── Medium dataset ───────────────────────────────────────────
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

-- ── Large dataset ────────────────────────────────────────────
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



-- ── Task 1 EXPLAIN ANALYZE (Small, for query plan comparison) ─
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

-- ── Task 1 EXPLAIN ANALYZE (Medium, for query plan comparison) ─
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

-- ── Task 1 EXPLAIN ANALYZE (Large, for query plan comparison) ─
EXPLAIN ANALYZE
SELECT
    l.id,
    l.listing_name,
    COUNT(r.id)        AS num_reviews,
    MAX(r.review_date) AS last_review_date
FROM Listings_Large l
JOIN Hosts h          ON l.host_id = h.id
JOIN Reviews_Large r  ON r.listing_id = l.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.city_name    = 'Melbourne'
  AND h.is_superhost = 't'
  AND r.review_date >= '2025-01-01'
  AND r.review_date  < '2026-01-01'
GROUP BY l.id, l.listing_name
ORDER BY num_reviews DESC
LIMIT 10;



-- ── Task 1 Index Creation ─────────────────────────────────────
-- Composite index on Reviews(listing_id, review_date):
--   Covers both the join condition (listing_id = l.id) and the
--   date range filter in a single structure, avoiding a full
--   sequential scan of the Reviews table.
CREATE INDEX IF NOT EXISTS idx_reviews_small_lid_date
    ON Reviews_Small  (listing_id, review_date);

CREATE INDEX IF NOT EXISTS idx_reviews_medium_lid_date
    ON Reviews_Medium (listing_id, review_date);

CREATE INDEX IF NOT EXISTS idx_reviews_large_lid_date
    ON Reviews_Large  (listing_id, review_date);

-- Composite index on Listings(host_id, city_id):
--   Speeds up the join from Listings to Hosts and the city
--   filter used to identify Melbourne listings.
CREATE INDEX IF NOT EXISTS idx_listings_small_host
    ON Listings_Small  (host_id, city_id);

CREATE INDEX IF NOT EXISTS idx_listings_medium_host
    ON Listings_Medium (host_id, city_id);

CREATE INDEX IF NOT EXISTS idx_listings_large_host
    ON Listings_Large  (host_id, city_id);

-- ── Task 1 EXPLAIN ANALYZE after indexes (Large) ─────────────
EXPLAIN ANALYZE
SELECT
    l.id,
    l.listing_name,
    COUNT(r.id)        AS num_reviews,
    MAX(r.review_date) AS last_review_date
FROM Listings_Large l
JOIN Hosts h          ON l.host_id = h.id
JOIN Reviews_Large r  ON r.listing_id = l.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.city_name    = 'Melbourne'
  AND h.is_superhost = 't'
  AND r.review_date >= '2025-01-01'
  AND r.review_date  < '2026-01-01'
GROUP BY l.id, l.listing_name
ORDER BY num_reviews DESC
LIMIT 10;


-- ============================================================
-- TASK 2: Australian neighbourhoods with verified-host Wifi
--         listings and positive reviews
-- ============================================================

-- Authors: Carolina Lopez De La Madriz, Andrea Yaretzi Merino
--          Arellano, Skylar He
--
-- IMPORTANT FOR THE DEMO:
-- The answer query is one SQL statement. The "WITH' clauses below are
-- CTEs(common table expressions), which are part of the same ""SELECT.
-- The helper functions later in this section are only a benchmarking
-- harness for the required 3-run average runtime comparison.
--
-- Query logic:
--   1. positive_reviews filters reviews to the Task 2 definition of
--      "positive", then pre-aggregates them once per listing.
--   2. eligible_listings joins those per-listing review counts to
--      Listings and Hosts, keeping only verified-host listings with Wifi.
--   3. The final SELECT groups by Australian city/neighbourhood, reports
--      the required output columns, keeps neighbourhoods with at least
--      650 positive reviews, and returns the top 10.
--
-- The group-final ranking used here is by num_positive_reviews DESC,
-- then num_listings DESC as a tie-breaker.

-- ------------------------------------------------------------
-- Clean baseline for "without indexes" Task 2 timing
-- ------------------------------------------------------------
-- Drop Task 1 indexes too so the Task 2 "without indexes" baseline is
-- not helped by indexes created earlier in this same script.
DROP INDEX IF EXISTS idx_reviews_small_lid_date;
DROP INDEX IF EXISTS idx_reviews_medium_lid_date;
DROP INDEX IF EXISTS idx_reviews_large_lid_date;
DROP INDEX IF EXISTS idx_listings_small_host;
DROP INDEX IF EXISTS idx_listings_medium_host;
DROP INDEX IF EXISTS idx_listings_large_host;

-- Drop all known Task 2 index names from current and previous versions.
DROP INDEX IF EXISTS idx_listings_small_amenities;
DROP INDEX IF EXISTS idx_listings_medium_amenities;
DROP INDEX IF EXISTS idx_listings_large_amenities;
DROP INDEX IF EXISTS idx_listings_small_city_nhood;
DROP INDEX IF EXISTS idx_listings_medium_city_nhood;
DROP INDEX IF EXISTS idx_listings_large_city_nhood;
DROP INDEX IF EXISTS idx_reviews_small_lid;
DROP INDEX IF EXISTS idx_reviews_medium_lid;
DROP INDEX IF EXISTS idx_reviews_large_lid;
DROP INDEX IF EXISTS idx_reviews_small_comments_trgm;
DROP INDEX IF EXISTS idx_reviews_medium_comments_trgm;
DROP INDEX IF EXISTS idx_reviews_large_comments_trgm;
DROP INDEX IF EXISTS idx_t2_reviews_small_positive_listing_date;
DROP INDEX IF EXISTS idx_t2_reviews_medium_positive_listing_date;
DROP INDEX IF EXISTS idx_t2_reviews_large_positive_listing_date;
DROP INDEX IF EXISTS idx_t2_listings_small_wifi_join;
DROP INDEX IF EXISTS idx_t2_listings_medium_wifi_join;
DROP INDEX IF EXISTS idx_t2_listings_large_wifi_join;
DROP INDEX IF EXISTS idx_t2_hosts_small_verified;
DROP INDEX IF EXISTS idx_t2_hosts_medium_verified;
DROP INDEX IF EXISTS idx_t2_hosts_verified;

ANALYZE;

-- ------------------------------------------------------------
-- Task 2 output tables without indexes
-- ------------------------------------------------------------
SELECT 'Task 2 output - SMALL dataset - without indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Small
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Small l
    JOIN Hosts_Small h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

SELECT 'Task 2 output - MEDIUM dataset - without indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Medium
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Medium l
    JOIN Hosts_Medium h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

SELECT 'Task 2 output - LARGE dataset - without indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Large
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Large l
    JOIN Hosts h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

-- ------------------------------------------------------------
-- Task 2 EXPLAIN ANALYZE before indexes
-- ------------------------------------------------------------
SELECT 'Task 2 EXPLAIN ANALYZE - SMALL dataset - without indexes' AS section;

EXPLAIN ANALYZE
WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Small
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Small l
    JOIN Hosts_Small h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

-- ------------------------------------------------------------
-- Benchmark helpers for required 3-run average runtimes
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION pg_temp.task2_query(
    reviews_table text,
    listings_table text,
    hosts_table text
) RETURNS text
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN format($query$
WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM %I
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%%great place%%'
          OR comments ILIKE '%%clean place%%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM %I l
    JOIN %I h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10
$query$, lower(reviews_table), lower(listings_table), lower(hosts_table));
END;
$$;

CREATE OR REPLACE FUNCTION pg_temp.explain_execution_ms(query_text text)
RETURNS numeric
LANGUAGE plpgsql
AS $$
DECLARE
    plan_json json;
BEGIN
    EXECUTE 'EXPLAIN (ANALYZE, FORMAT JSON) ' || query_text INTO plan_json;
    RETURN (plan_json -> 0 ->> 'Execution Time')::numeric;
END;
$$;

DROP TABLE IF EXISTS task2_timing_results;
CREATE TEMP TABLE task2_timing_results (
    index_state text,
    dataset text,
    run_no integer,
    execution_ms numeric
);

INSERT INTO task2_timing_results
SELECT 'without indexes', 'small', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Small', 'Listings_Small', 'Hosts_Small'))
FROM generate_series(1, 3) AS g(run_no);

INSERT INTO task2_timing_results
SELECT 'without indexes', 'medium', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Medium', 'Listings_Medium', 'Hosts_Medium'))
FROM generate_series(1, 3) AS g(run_no);

INSERT INTO task2_timing_results
SELECT 'without indexes', 'large', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Large', 'Listings_Large', 'Hosts'))
FROM generate_series(1, 3) AS g(run_no);

-- ------------------------------------------------------------
-- Task 2 index creation
-- ------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- GIN on Listings.amenities:
--   The query uses amenities @> ARRAY['Wifi'], which asks whether the
--   amenities array contains Wifi as an actual array element. A GIN
--   inverted index maps each amenity value to matching listing rows, so
--   PostgreSQL can find Wifi listings without scanning every amenities
--   array.
CREATE INDEX IF NOT EXISTS idx_listings_small_amenities
    ON Listings_Small USING GIN (amenities);

CREATE INDEX IF NOT EXISTS idx_listings_medium_amenities
    ON Listings_Medium USING GIN (amenities);

CREATE INDEX IF NOT EXISTS idx_listings_large_amenities
    ON Listings_Large USING GIN (amenities);

-- B-tree on Listings(city_id, neighbourhood):
--   Helps after eligible listings are found, because the query joins
--   through city_id for Australia and groups/joins by neighbourhood.
CREATE INDEX IF NOT EXISTS idx_listings_small_city_nhood
    ON Listings_Small (city_id, neighbourhood);

CREATE INDEX IF NOT EXISTS idx_listings_medium_city_nhood
    ON Listings_Medium (city_id, neighbourhood);

CREATE INDEX IF NOT EXISTS idx_listings_large_city_nhood
    ON Listings_Large (city_id, neighbourhood);

-- B-tree on Reviews(listing_id):
--   Supports grouping positive reviews by listing and joining those
--   per-listing counts back to Listings.
CREATE INDEX IF NOT EXISTS idx_reviews_small_lid
    ON Reviews_Small (listing_id);

CREATE INDEX IF NOT EXISTS idx_reviews_medium_lid
    ON Reviews_Medium (listing_id);

CREATE INDEX IF NOT EXISTS idx_reviews_large_lid
    ON Reviews_Large (listing_id);

-- GIN trigram on Reviews.comments:
--   A normal B-tree index cannot help with ILIKE '%great place%' because
--   the pattern starts with a wildcard. pg_trgm breaks comments into
--   trigrams and indexes those fragments, allowing PostgreSQL to narrow
--   the search for these fixed phrases before checking the exact ILIKE.
CREATE INDEX IF NOT EXISTS idx_reviews_small_comments_trgm
    ON Reviews_Small USING GIN (comments gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_reviews_medium_comments_trgm
    ON Reviews_Medium USING GIN (comments gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_reviews_large_comments_trgm
    ON Reviews_Large USING GIN (comments gin_trgm_ops);

ANALYZE;

-- ------------------------------------------------------------
-- Task 2 output tables with indexes
-- ------------------------------------------------------------
SELECT 'Task 2 output - SMALL dataset - with indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Small
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Small l
    JOIN Hosts_Small h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

SELECT 'Task 2 output - MEDIUM dataset - with indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Medium
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Medium l
    JOIN Hosts_Medium h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

SELECT 'Task 2 output - LARGE dataset - with indexes' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Large
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Large l
    JOIN Hosts h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

-- ------------------------------------------------------------
-- Task 2 runtimes with indexes
-- ------------------------------------------------------------h
INSERT INTO task2_timing_results
SELECT 'with indexes', 'small', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Small', 'Listings_Small', 'Hosts_Small'))
FROM generate_series(1, 3) AS g(run_no);

INSERT INTO task2_timing_results
SELECT 'with indexes', 'medium', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Medium', 'Listings_Medium', 'Hosts_Medium'))
FROM generate_series(1, 3) AS g(run_no);

INSERT INTO task2_timing_results
SELECT 'with indexes', 'large', g.run_no,
       pg_temp.explain_execution_ms(pg_temp.task2_query('Reviews_Large', 'Listings_Large', 'Hosts'))
FROM generate_series(1, 3) AS g(run_no);

SELECT 'Task 2 individual timing runs in milliseconds' AS section;

SELECT index_state,
       dataset,
       run_no,
       ROUND(execution_ms, 3) AS execution_ms
FROM task2_timing_results
ORDER BY
    CASE index_state WHEN 'without indexes' THEN 1 ELSE 2 END,
    CASE dataset WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END,
    run_no;

SELECT 'Task 2 average timing summary in milliseconds' AS section;

WITH avg_times AS (
    SELECT dataset,
           AVG(execution_ms) FILTER (WHERE index_state = 'without indexes') AS without_indexes_ms,
           AVG(execution_ms) FILTER (WHERE index_state = 'with indexes') AS with_indexes_ms
    FROM task2_timing_results
    GROUP BY dataset
)
SELECT dataset,
       ROUND(without_indexes_ms, 3) AS without_indexes_ms,
       ROUND(with_indexes_ms, 3) AS with_indexes_ms,
       ROUND(without_indexes_ms / NULLIF(with_indexes_ms, 0), 2) AS speedup_factor,
       ROUND(100 * (without_indexes_ms - with_indexes_ms) / NULLIF(without_indexes_ms, 0), 2) AS reduction_percent
FROM avg_times
ORDER BY CASE dataset WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END;

-- ------------------------------------------------------------
-- Task 2 EXPLAIN ANALYZE after indexes
-- ------------------------------------------------------------

SELECT 'Task 2 EXPLAIN ANALYZE - SMALL dataset - with indexes' AS section;

EXPLAIN ANALYZE
WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Small
    WHERE comments IS NOT NULL
      AND (
          comments ILIKE '%great place%'
          OR comments ILIKE '%clean place%'
      )
    GROUP BY listing_id
),
eligible_listings AS (
    SELECT l.id,
           l.rating,
           l.city_id,
           l.neighbourhood,
           pr.positive_review_count,
           pr.most_recent_review
    FROM Listings_Small l
    JOIN Hosts_Small h ON h.id = l.host_id
    JOIN positive_reviews pr ON pr.listing_id = l.id
    WHERE h.is_verified = 't'
      AND l.amenities @> ARRAY['Wifi']::text[]
)
SELECT c.city_name,
       n.nhood_name,
       COUNT(*) AS num_listings,
       SUM(el.positive_review_count) AS num_positive_reviews,
       ROUND(AVG(el.rating)::numeric, 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_positive_reviews DESC, num_listings DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

