-- DATA3404 Assignment 2 - PostgreSQL CSV loader
-- Run after airbnb_schema_postgresql.sql in database data3404_a2.

SET search_path = AirBnB, "$user", public;
SET client_encoding = 'UTF8';

\timing on

\echo 'Loading Hosts tables...'
\copy Hosts FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_hosts.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Hosts_Small FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_hosts-small.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Hosts_Medium FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_hosts-medium.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')

\echo 'Loading Neighbourhoods...'
\copy Neighbourhoods FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_neighbourhoods.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')

\echo 'Loading Listings tables...'
\copy Listings_Small FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_listings-small.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Listings_Medium FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_listings-medium.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Listings_Large FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_listings-large.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')

\echo 'Loading Reviews tables...'
\copy Reviews_Small FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_reviews-small.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Reviews_Medium FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_reviews-medium.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')
\copy Reviews_Large FROM 'C:/Users/22246/Downloads/data3404_A2/airbnb_reviews-large.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL', QUOTE '"', ESCAPE '"')

\echo 'Refreshing PostgreSQL statistics...'
ANALYZE;

\echo 'Checking row counts...'
SELECT 'Cities' AS table_name, COUNT(*) FROM Cities
UNION ALL SELECT 'Neighbourhoods', COUNT(*) FROM Neighbourhoods
UNION ALL SELECT 'Hosts_small', COUNT(*) FROM Hosts_Small
UNION ALL SELECT 'Hosts_medium', COUNT(*) FROM Hosts_Medium
UNION ALL SELECT 'Hosts', COUNT(*) FROM Hosts
UNION ALL SELECT 'Listings_small', COUNT(*) FROM Listings_Small
UNION ALL SELECT 'Listings_medium', COUNT(*) FROM Listings_Medium
UNION ALL SELECT 'Listings_large', COUNT(*) FROM Listings_Large
UNION ALL SELECT 'Reviews_small', COUNT(*) FROM Reviews_Small
UNION ALL SELECT 'Reviews_medium', COUNT(*) FROM Reviews_Medium
UNION ALL SELECT 'Reviews_large', COUNT(*) FROM Reviews_Large
ORDER BY table_name;
