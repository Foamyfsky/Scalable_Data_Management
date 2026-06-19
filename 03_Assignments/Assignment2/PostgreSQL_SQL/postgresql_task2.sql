-- postgresql_task2.sql
-- DATA3404 Assignment 2 - Task 2
-- PostgreSQL Query Optimisation in PostgreSQL vs Databricks SQL
--
-- Run this file in psql/pgAdmin psql after:
--   1. airbnb_schema_postgresql.sql
--   2. postgresql_load_data.sql
--
-- This script:
--   1. Prints the final Task 2 output for the large dataset.
--   2. Drops Task 2 indexes and measures query time 3 times on
--      small, medium, and large datasets.
--   3. Creates Task 2 indexes.
--   4. Measures query time 3 times again on small, medium, and large datasets.
--   5. Prints individual runs, average runtimes, speedup, and the indexed large plan.
--
-- Output is written to:
--   C:/Users/22246/Downloads/data3404_A2/postgresql_task2_output.txt

SET search_path = AirBnB, "$user", public;
\pset pager off
\timing on
\o 'C:/Users/22246/Downloads/data3404_A2/postgresql_task2_output.txt'

SELECT 'DATA3404 Assignment 2 - Task 2 PostgreSQL output' AS section;

-- ============================================================
-- Final answer query on the large dataset
-- ============================================================

SELECT 'Final Task 2 answer on LARGE dataset' AS section;

WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Large
    WHERE comments IS NOT NULL
      AND (
          lower(comments) LIKE '%great place%'
          OR lower(comments) LIKE '%clean place%'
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
SELECT row_number() OVER (ORDER BY num_listings DESC, num_positive_reviews DESC, city_name ASC, nhood_name ASC) AS rank,
       city_name,
       nhood_name,
       num_listings,
       num_positive_reviews,
       avg_rating,
       most_recent_review
FROM (
    SELECT c.city_name,
           n.nhood_name,
           COUNT(*) AS num_listings,
           SUM(el.positive_review_count) AS num_positive_reviews,
           ROUND(AVG(el.rating), 2) AS avg_rating,
           MAX(el.most_recent_review) AS most_recent_review
    FROM eligible_listings el
    JOIN Cities c ON c.id = el.city_id
    JOIN Neighbourhoods n ON n.id = el.neighbourhood
    WHERE c.country = 'Australia'
    GROUP BY c.city_name, n.nhood_name
    HAVING SUM(el.positive_review_count) >= 650
    ORDER BY num_listings DESC, num_positive_reviews DESC, c.city_name ASC, n.nhood_name ASC
    LIMIT 10
) ranked_output;

-- ============================================================
-- Helper functions for 3-run average timing
-- ============================================================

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
          lower(comments) LIKE '%%great place%%'
          OR lower(comments) LIKE '%%clean place%%'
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
       ROUND(AVG(el.rating), 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_listings DESC, num_positive_reviews DESC, c.city_name ASC, n.nhood_name ASC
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

-- ============================================================
-- Runtime without Task 2 indexes
-- ============================================================

SELECT 'Drop Task 2 indexes before WITHOUT-index timing' AS section;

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

SELECT 'Measure WITHOUT indexes, 3 runs per dataset' AS section;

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

-- ============================================================
-- Create Task 2 indexes
-- ============================================================

SELECT 'Create Task 2 indexes' AS section;

-- Reviews tables are the largest inputs. This partial index keeps only
-- reviews matching the positive-review predicate, ordered by listing/date.
CREATE INDEX idx_t2_reviews_small_positive_listing_date
ON Reviews_Small (listing_id, review_date)
WHERE comments IS NOT NULL
  AND (
      lower(comments) LIKE '%great place%'
      OR lower(comments) LIKE '%clean place%'
  );

CREATE INDEX idx_t2_reviews_medium_positive_listing_date
ON Reviews_Medium (listing_id, review_date)
WHERE comments IS NOT NULL
  AND (
      lower(comments) LIKE '%great place%'
      OR lower(comments) LIKE '%clean place%'
  );

CREATE INDEX idx_t2_reviews_large_positive_listing_date
ON Reviews_Large (listing_id, review_date)
WHERE comments IS NOT NULL
  AND (
      lower(comments) LIKE '%great place%'
      OR lower(comments) LIKE '%clean place%'
  );

-- Partial listing indexes target only listings that offer Wifi and include
-- columns needed for joins/grouping.
CREATE INDEX idx_t2_listings_small_wifi_join
ON Listings_Small (id, host_id, city_id, neighbourhood)
WHERE amenities @> ARRAY['Wifi']::text[];

CREATE INDEX idx_t2_listings_medium_wifi_join
ON Listings_Medium (id, host_id, city_id, neighbourhood)
WHERE amenities @> ARRAY['Wifi']::text[];

CREATE INDEX idx_t2_listings_large_wifi_join
ON Listings_Large (id, host_id, city_id, neighbourhood)
WHERE amenities @> ARRAY['Wifi']::text[];

-- Partial host indexes target verified hosts.
CREATE INDEX idx_t2_hosts_small_verified
ON Hosts_Small (id)
WHERE is_verified = 't';

CREATE INDEX idx_t2_hosts_medium_verified
ON Hosts_Medium (id)
WHERE is_verified = 't';

CREATE INDEX idx_t2_hosts_verified
ON Hosts (id)
WHERE is_verified = 't';

ANALYZE;

-- ============================================================
-- Runtime with Task 2 indexes
-- ============================================================

SELECT 'Measure WITH indexes, 3 runs per dataset' AS section;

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

-- ============================================================
-- Timing output
-- ============================================================

SELECT 'Individual timing runs in milliseconds' AS section;

SELECT index_state,
       dataset,
       run_no,
       ROUND(execution_ms, 3) AS execution_ms
FROM task2_timing_results
ORDER BY
    CASE index_state WHEN 'without indexes' THEN 1 ELSE 2 END,
    CASE dataset WHEN 'small' THEN 1 WHEN 'medium' THEN 2 ELSE 3 END,
    run_no;

SELECT 'Average timing summary in milliseconds' AS section;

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

-- ============================================================
-- Optional plan evidence for report discussion
-- ============================================================

SELECT 'Large dataset EXPLAIN ANALYZE WITH indexes' AS section;

EXPLAIN (ANALYZE, COSTS OFF, TIMING OFF, SUMMARY ON)
WITH positive_reviews AS (
    SELECT listing_id,
           COUNT(*) AS positive_review_count,
           MAX(review_date) AS most_recent_review
    FROM Reviews_Large
    WHERE comments IS NOT NULL
      AND (
          lower(comments) LIKE '%great place%'
          OR lower(comments) LIKE '%clean place%'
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
       ROUND(AVG(el.rating), 2) AS avg_rating,
       MAX(el.most_recent_review) AS most_recent_review
FROM eligible_listings el
JOIN Cities c ON c.id = el.city_id
JOIN Neighbourhoods n ON n.id = el.neighbourhood
WHERE c.country = 'Australia'
GROUP BY c.city_name, n.nhood_name
HAVING SUM(el.positive_review_count) >= 650
ORDER BY num_listings DESC, num_positive_reviews DESC, c.city_name ASC, n.nhood_name ASC
LIMIT 10;

\o
\echo 'Task 2 PostgreSQL output written to C:/Users/22246/Downloads/data3404_A2/postgresql_task2_output.txt'
