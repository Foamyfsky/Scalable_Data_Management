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
-- TASK 2: Top-10 Australian city neighbourhoods with the most
--         listings by a verified host offering Wifi with at
--         least 650 positive reviews
-- ============================================================

-- Authors: Carolina López De La Madriz and Andrea Yaretzi Merino Arellano

-- ── Small dataset ────────────────────────────────────────────
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id)             AS num_listings,
    COUNT(r.id)                      AS num_positive_reviews,
    ROUND(AVG(l.rating)::numeric, 2) AS avg_rating,
    MAX(r.review_date)               AS most_recent_review
FROM Listings_Small l
JOIN Hosts_Small h    ON l.host_id = h.id
JOIN Reviews_Small r  ON r.listing_id = l.id
JOIN Neighbourhoods n ON l.neighbourhood = n.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.country      = 'Australia'
  AND h.is_verified  = 't'
  AND 'Wifi' = ANY(l.amenities)
  AND (r.comments ILIKE '%great place%' OR r.comments ILIKE '%clean place%')
GROUP BY c.city_name, n.nhood_name
HAVING COUNT(r.id) >= 650
ORDER BY num_positive_reviews DESC
LIMIT 10;

-- ── Medium dataset ───────────────────────────────────────────
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id)             AS num_listings,
    COUNT(r.id)                      AS num_positive_reviews,
    ROUND(AVG(l.rating)::numeric, 2) AS avg_rating,
    MAX(r.review_date)               AS most_recent_review
FROM Listings_Medium l
JOIN Hosts_Medium h   ON l.host_id = h.id
JOIN Reviews_Medium r ON r.listing_id = l.id
JOIN Neighbourhoods n ON l.neighbourhood = n.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.country      = 'Australia'
  AND h.is_verified  = 't'
  AND 'Wifi' = ANY(l.amenities)
  AND (r.comments ILIKE '%great place%' OR r.comments ILIKE '%clean place%')
GROUP BY c.city_name, n.nhood_name
HAVING COUNT(r.id) >= 650
ORDER BY num_positive_reviews DESC
LIMIT 10;

-- ── Large dataset ────────────────────────────────────────────
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id)             AS num_listings,
    COUNT(r.id)                      AS num_positive_reviews,
    ROUND(AVG(l.rating)::numeric, 2) AS avg_rating,
    MAX(r.review_date)               AS most_recent_review
FROM Listings_Large l
JOIN Hosts h          ON l.host_id = h.id
JOIN Reviews_Large r  ON r.listing_id = l.id
JOIN Neighbourhoods n ON l.neighbourhood = n.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.country      = 'Australia'
  AND h.is_verified  = 't'
  AND 'Wifi' = ANY(l.amenities)
  AND (r.comments ILIKE '%great place%' OR r.comments ILIKE '%clean place%')
GROUP BY c.city_name, n.nhood_name
HAVING COUNT(r.id) >= 650
ORDER BY num_positive_reviews DESC
LIMIT 10;

-- ── Task 2 EXPLAIN ANALYZE (Large, before indexes) ───────────
EXPLAIN ANALYZE
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id)             AS num_listings,
    COUNT(r.id)                      AS num_positive_reviews,
    ROUND(AVG(l.rating)::numeric, 2) AS avg_rating,
    MAX(r.review_date)               AS most_recent_review
FROM Listings_Large l
JOIN Hosts h          ON l.host_id = h.id
JOIN Reviews_Large r  ON r.listing_id = l.id
JOIN Neighbourhoods n ON l.neighbourhood = n.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.country      = 'Australia'
  AND h.is_verified  = 't'
  AND 'Wifi' = ANY(l.amenities)
  AND (r.comments ILIKE '%great place%' OR r.comments ILIKE '%clean place%')
GROUP BY c.city_name, n.nhood_name
HAVING COUNT(r.id) >= 650
ORDER BY num_positive_reviews DESC
LIMIT 10;

-- ── Task 2 Index Creation ─────────────────────────────────────

-- Enable pg_trgm extension (required for the trigram index below)
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- GIN index on Listings.amenities array:
--   Makes 'Wifi' = ANY(amenities) use an inverted index lookup
--   instead of scanning and evaluating the array for every row.
CREATE INDEX IF NOT EXISTS idx_listings_small_amenities
    ON Listings_Small  USING GIN (amenities);

CREATE INDEX IF NOT EXISTS idx_listings_medium_amenities
    ON Listings_Medium USING GIN (amenities);

CREATE INDEX IF NOT EXISTS idx_listings_large_amenities
    ON Listings_Large  USING GIN (amenities);

-- Composite index on Listings(city_id, neighbourhood):
--   Speeds up the Australia country filter (via city_id join)
--   and the neighbourhood join in a single structure.
CREATE INDEX IF NOT EXISTS idx_listings_small_city_nhood
    ON Listings_Small  (city_id, neighbourhood);

CREATE INDEX IF NOT EXISTS idx_listings_medium_city_nhood
    ON Listings_Medium (city_id, neighbourhood);

CREATE INDEX IF NOT EXISTS idx_listings_large_city_nhood
    ON Listings_Large  (city_id, neighbourhood);

-- Index on Reviews(listing_id):
--   Speeds up the join from Reviews to the filtered Listings set.
CREATE INDEX IF NOT EXISTS idx_reviews_small_lid
    ON Reviews_Small  (listing_id);

CREATE INDEX IF NOT EXISTS idx_reviews_medium_lid
    ON Reviews_Medium (listing_id);

CREATE INDEX IF NOT EXISTS idx_reviews_large_lid
    ON Reviews_Large  (listing_id);

-- GIN trigram index on Reviews.comments:
--   Allows ILIKE '%great place%' and '%clean place%' pattern
--   matches to use an index rather than scanning every comment.
--   Requires the pg_trgm extension (enabled above).
CREATE INDEX IF NOT EXISTS idx_reviews_small_comments_trgm
    ON Reviews_Small  USING GIN (comments gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_reviews_medium_comments_trgm
    ON Reviews_Medium USING GIN (comments gin_trgm_ops);

CREATE INDEX IF NOT EXISTS idx_reviews_large_comments_trgm
    ON Reviews_Large  USING GIN (comments gin_trgm_ops);

ANALYZE Reviews_Small;
ANALYZE Reviews_Medium;
ANALYZE Reviews_Large;
ANALYZE Listings_Small;
ANALYZE Listings_Medium;
ANALYZE Listings_Large;
ANALYZE Hosts_Small;
ANALYZE Hosts_Medium;
ANALYZE Hosts;
ANALYZE Cities;

-- ── Task 2 EXPLAIN ANALYZE after indexes (Large) ─────────────
EXPLAIN ANALYZE
SELECT
    c.city_name,
    n.nhood_name,
    COUNT(DISTINCT l.id)             AS num_listings,
    COUNT(r.id)                      AS num_positive_reviews,
    ROUND(AVG(l.rating)::numeric, 2) AS avg_rating,
    MAX(r.review_date)               AS most_recent_review
FROM Listings_Large l
JOIN Hosts h          ON l.host_id = h.id
JOIN Reviews_Large r  ON r.listing_id = l.id
JOIN Neighbourhoods n ON l.neighbourhood = n.id
JOIN Cities c         ON l.city_id = c.id
WHERE c.country      = 'Australia'
  AND h.is_verified  = 't'
  AND 'Wifi' = ANY(l.amenities)
  AND (r.comments ILIKE '%great place%' OR r.comments ILIKE '%clean place%')
GROUP BY c.city_name, n.nhood_name
HAVING COUNT(r.id) >= 650
ORDER BY num_positive_reviews DESC
LIMIT 10;

