CREATE SCHEMA IF NOT EXISTS AirBnB;
SET search_path = AirBnB, "$user", public;

CREATE TABLE AirBnB.Cities (
  id              INTEGER,
  city_name       VARCHAR(20),
  state           VARCHAR(40),
  country         VARCHAR(40),
  country_code    CHAR(2)
);

CREATE TABLE AirBnB.Neighbourhoods (
  id              INTEGER,
  city_id         INTEGER,
  nhood_name      VARCHAR(50),
  nhood_group     VARCHAR(50),
  geometry        JSONB
);

CREATE TABLE AirBnB.Hosts (
  id              INTEGER,
  host_name       VARCHAR(50),
  host_since      DATE,
  host_about      VARCHAR(1000),
  is_superhost    CHAR,
  is_verified     CHAR,
  response_time   VARCHAR(20),
  response_rate   VARCHAR(4),
  acceptance_rate VARCHAR(4),
  comm_rating     NUMERIC(3,2),
  last_scraped    DATE
);

CREATE TABLE AirBnB.Hosts_Small (
  id              INTEGER,
  host_name       VARCHAR(50),
  host_since      DATE,
  host_about      VARCHAR(1000),
  is_superhost    CHAR,
  is_verified     CHAR,
  response_time   VARCHAR(20),
  response_rate   VARCHAR(4),
  acceptance_rate VARCHAR(4),
  comm_rating     NUMERIC(3,2),
  last_scraped    DATE
);

CREATE TABLE AirBnB.Listings_Small (
  id              BIGINT,
  listing_name    VARCHAR(250),
  property_type   VARCHAR(40),
  room_type       VARCHAR(15),
  price           FLOAT,
  minimum_nights  INTEGER,
  host_id         INTEGER,
  city_id         INTEGER,
  neighbourhood   INTEGER,
  latitude        NUMERIC(9,6),
  longitude       NUMERIC(9,6),
  description     VARCHAR(1000),
  accommodates    INT,
  bathrooms       INT,
  bedrooms        INT,
  beds            INT,
  amenities       TEXT[],
  rating          NUMERIC(3,2),
  instant_bookable CHAR,
  last_scraped    DATE
);
CREATE TABLE AirBnB.Reviews_Small (
  id              BIGINT,
  listing_id      BIGINT,
  review_date     DATE    NOT NULL,
  reviewer_id     INTEGER NOT NULL,
  reviewer_name   VARCHAR(50),
  comments        TEXT
);

CREATE TABLE AirBnB.Hosts_Medium (
  id              INTEGER,
  host_name       VARCHAR(50),
  host_since      DATE,
  host_about      VARCHAR(1000),
  is_superhost    CHAR,
  is_verified     CHAR,
  response_time   VARCHAR(20),
  response_rate   VARCHAR(4),
  acceptance_rate VARCHAR(4),
  comm_rating     NUMERIC(3,2),
  last_scraped    DATE
);

CREATE TABLE AirBnB.Listings_Medium (
  id              BIGINT,
  listing_name    VARCHAR(250),
  property_type   VARCHAR(40),
  room_type       VARCHAR(15),
  price           FLOAT,
  minimum_nights  INTEGER,
  host_id         INTEGER,
  city_id         INTEGER,
  neighbourhood   INTEGER,
  latitude        NUMERIC(9,6),
  longitude       NUMERIC(9,6),
  description     VARCHAR(1000),
  accommodates    INT,
  bathrooms       INT,
  bedrooms        INT,
  beds            INT,
  amenities       TEXT[],
  rating          NUMERIC(3,2),
  instant_bookable CHAR,
  last_scraped    DATE
);

CREATE TABLE AirBnB.Reviews_Medium (
  id              BIGINT,
  listing_id      BIGINT,
  review_date     DATE    NOT NULL,
  reviewer_id     INTEGER NOT NULL,
  reviewer_name   VARCHAR(50),
  comments        TEXT
);

CREATE TABLE AirBnB.Listings_Large (
  id              BIGINT,
  listing_name    VARCHAR(250),
  property_type   VARCHAR(40),
  room_type       VARCHAR(15),
  price           FLOAT,
  minimum_nights  INTEGER,
  host_id         INTEGER,
  city_id         INTEGER,
  neighbourhood   INTEGER,
  latitude        NUMERIC(9,6),
  longitude       NUMERIC(9,6),
  description     VARCHAR(1000),
  accommodates    INT,
  bathrooms       INT,
  bedrooms        INT,
  beds            INT,
  amenities       TEXT[],
  rating          NUMERIC(3,2),
  instant_bookable CHAR,
  last_scraped    DATE
);
CREATE TABLE AirBnB.Reviews_Large (
  id              BIGINT,
  listing_id      BIGINT,
  review_date     DATE    NOT NULL,
  reviewer_id     INTEGER NOT NULL,
  reviewer_name   VARCHAR(50),
  comments        TEXT
);

INSERT INTO Cities VALUES (1, 'Amsterdam',   'North Holland',    'The Netherlands', 'NL');
INSERT INTO Cities VALUES (6, 'Berlin',      'Berlin',           'Germany',         'DE');
INSERT INTO Cities VALUES (7, 'Boston',      'Massachusetts',    'United States',   'US');
INSERT INTO Cities VALUES (8, 'Brisbane',    'Queensland',       'Australia',       'AU');
INSERT INTO Cities VALUES (19,'Hong Kong',   'Hong Kong',        'China',           'CN');
INSERT INTO Cities VALUES (25,'Melbourne',   'Victoria',         'Australia',       'AU');
INSERT INTO Cities VALUES (37,'San Francisco','California',      'United States',   'US');
INSERT INTO Cities VALUES (38,'Singapore',   'Singapore',        'Singapore',       'SG');
INSERT INTO Cities VALUES (39,'Stockholm',   'Stockholms län',   'Sweden',          'SE');
INSERT INTO Cities VALUES (40,'Sydney',      'New South Wales',  'Australia',       'AU');
INSERT INTO Cities VALUES (43,'Vancouver',   'British Columbia', 'Canada',          'CA');
INSERT INTO Cities VALUES (46,'Zurich',      'Zürich',           'Switzerland',     'CH');
