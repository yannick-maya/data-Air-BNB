-- 03_clean_transform.sql
-- Cleaned / modelled layer (star schema for Power BI). Raw tables are never altered.
-- Every transformation below is justified in docs/decisions_log.md.

-- ------------------------------------------------------------------
-- dim_city_currency : currency is NOT in the data (brief, section 4.4-A).
-- Assumption: one local currency per city, derived from the city's country,
-- and sanity-checked against the median price levels (see docs/decisions_log.md D-03).
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_city_currency AS
SELECT * FROM (VALUES
  ('Paris','France','EUR'),('New York','United States','USD'),('Sydney','Australia','AUD'),
  ('Rome','Italy','EUR'),('Rio de Janeiro','Brazil','BRL'),('Istanbul','Turkey','TRY'),
  ('Mexico City','Mexico','MXN'),('Bangkok','Thailand','THB'),('Cape Town','South Africa','ZAR'),
  ('Hong Kong','Hong Kong SAR','HKD')
) t(city, country, currency_code);

-- ------------------------------------------------------------------
-- Typed listings (staging)
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE stg_listings AS
SELECT
    CAST(listing_id AS BIGINT)                                   AS listing_id,
    CAST(host_id AS BIGINT)                                      AS host_id,
    coalesce(try_strptime(host_since, '%m/%d/%Y'),
             try_strptime(host_since, '%Y-%m-%d'))::DATE         AS host_since_date,
    nullif(trim(host_response_time), '')                         AS host_response_time,
    try_cast(host_response_rate AS DOUBLE)                       AS host_response_rate,     -- fraction 0-1, NULL stays NULL (never 0)
    try_cast(host_acceptance_rate AS DOUBLE)                     AS host_acceptance_rate,   -- fraction 0-1
    (host_is_superhost = 't')                                    AS host_is_superhost,      -- NULL stays NULL
    try_cast(host_total_listings_count AS INTEGER)               AS host_total_listings_count,
    (host_has_profile_pic = 't')                                 AS host_has_profile_pic,
    (host_identity_verified = 't')                               AS host_identity_verified,
    trim(neighbourhood)                                          AS neighbourhood,
    nullif(trim(district), '')                                   AS district,
    trim(city)                                                   AS city,
    try_cast(latitude AS DOUBLE)                                 AS latitude,
    try_cast(longitude AS DOUBLE)                                AS longitude,
    trim(property_type)                                          AS property_type,
    trim(room_type)                                              AS room_type,
    try_cast(accommodates AS INTEGER)                            AS accommodates_raw,
    try_cast(bedrooms AS DOUBLE)                                 AS bedrooms,
    amenities,
    try_cast(price AS DOUBLE)                                    AS price_local,
    try_cast(minimum_nights AS BIGINT)                           AS minimum_nights_raw,
    try_cast(maximum_nights AS BIGINT)                           AS maximum_nights_raw,
    try_cast(review_scores_rating AS DOUBLE)                     AS review_scores_rating,
    try_cast(review_scores_accuracy AS DOUBLE)                   AS review_scores_accuracy,
    try_cast(review_scores_cleanliness AS DOUBLE)                AS review_scores_cleanliness,
    try_cast(review_scores_checkin AS DOUBLE)                    AS review_scores_checkin,
    try_cast(review_scores_communication AS DOUBLE)              AS review_scores_communication,
    try_cast(review_scores_location AS DOUBLE)                   AS review_scores_location,
    try_cast(review_scores_value AS DOUBLE)                      AS review_scores_value,
    (instant_bookable = 't')                                     AS instant_bookable
FROM raw_listings;

-- ------------------------------------------------------------------
-- Typed reviews (staging). Exact duplicates on (listing_id, review_id) are removed;
-- a repeated review_id that belongs to DIFFERENT listings is kept (see decisions_log D-05).
-- reviewer_id is deliberately NOT carried forward (privacy, brief task 4).
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE stg_reviews AS
SELECT DISTINCT
    CAST(listing_id AS BIGINT)                  AS listing_id,
    CAST(review_id  AS BIGINT)                  AS review_id,
    coalesce(try_strptime(date, '%m/%d/%Y'),
             try_strptime(date, '%Y-%m-%d'))::DATE AS review_date
FROM raw_reviews;

-- Review-extract coverage: which cities actually have review records?
CREATE OR REPLACE TABLE ref_review_coverage AS
SELECT l.city, count(*) AS review_rows, count(DISTINCT r.listing_id) AS listings_with_reviews
FROM stg_reviews r JOIN stg_listings l USING (listing_id)
GROUP BY l.city;

-- Scope of the Reviews extract. If the file has fewer rows than the brief states (5,373,143) it is treated as TRUNCATED:
-- the file then reliably describes only listings with listing_id <= max listing_id present in Reviews, in cities present in Reviews.
-- Evidence (docs/data_quality_assessment.md): inside that scope every listing with a rating has >= 1 review; above it none has.
CREATE OR REPLACE TABLE ref_review_scope AS
SELECT (SELECT count(*) FROM raw_reviews) >= 5373143 AS is_complete_file,
       (SELECT max(listing_id) FROM stg_reviews)      AS max_reviewed_listing_id;

-- Per-listing review statistics
CREATE OR REPLACE TABLE stg_listing_review_stats AS
SELECT listing_id, count(*) AS review_count_extract,
       min(review_date) AS first_review_date, max(review_date) AS last_review_date
FROM stg_reviews GROUP BY listing_id;

-- Price fences per city (Tukey, k = 3, on log10 of valid prices) + quartile thresholds
CREATE OR REPLACE TABLE ref_city_price_stats AS
SELECT city,
       quantile_cont(log10(price_local), 0.25) AS log_q1,
       quantile_cont(log10(price_local), 0.75) AS log_q3,
       quantile_cont(price_local, 0.25) AS price_q1,
       quantile_cont(price_local, 0.50) AS price_median,
       quantile_cont(price_local, 0.75) AS price_q3
FROM stg_listings WHERE price_local > 0 GROUP BY city;

-- Top-12 property types overall (others grouped as 'Other' for readable visuals)
CREATE OR REPLACE TABLE ref_top_property_types AS
SELECT property_type FROM stg_listings GROUP BY 1 ORDER BY count(*) DESC LIMIT 12;

-- ------------------------------------------------------------------
-- dim_listings : one row per listing (grain = listing_id)
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_listings AS
SELECT
    s.listing_id,
    substr(md5(CAST(s.host_id AS VARCHAR)), 1, 12)                 AS host_key,          -- pseudonymised host id (privacy)
    s.host_since_date,
    year(s.host_since_date)                                        AS host_since_year,
    s.host_response_time,
    s.host_response_rate,
    s.host_acceptance_rate,
    s.host_is_superhost,
    s.host_total_listings_count,
    count(*) OVER (PARTITION BY s.host_id)                         AS host_listings_in_dataset,
    (s.host_total_listings_count > 1)                              AS host_is_multi_listing,
    s.host_has_profile_pic,
    s.host_identity_verified,
    s.neighbourhood,
    s.district,                                                    -- populated for New York only (boroughs)
    s.city,
    c.country,
    c.currency_code,
    round(s.latitude, 5)  AS latitude,
    round(s.longitude, 5) AS longitude,
    s.property_type,
    CASE WHEN p.property_type IS NOT NULL THEN s.property_type ELSE 'Other' END AS property_type_group,
    s.room_type,
    CASE WHEN s.accommodates_raw >= 1 THEN s.accommodates_raw END  AS accommodates,        -- 0 -> NULL
    CASE WHEN s.accommodates_raw >= 1 THEN
         CASE WHEN s.accommodates_raw >= 9 THEN '9+' ELSE CAST(s.accommodates_raw AS VARCHAR) END END AS accommodates_band,
    s.bedrooms,
    (s.bedrooms IS NULL)                                           AS bedrooms_missing,
    CASE WHEN s.amenities LIKE '[%' THEN json_array_length(s.amenities) END AS amenity_count,
    (s.amenities LIKE '%"Wifi"%')                                  AS has_wifi,
    (s.amenities LIKE '%"Kitchen"%')                               AS has_kitchen,
    (s.amenities LIKE '%"Air conditioning"%')                      AS has_air_conditioning,
    (s.amenities LIKE '%"Washer"%')                                AS has_washer,
    (s.amenities LIKE '%"Dedicated workspace"%')                   AS has_workspace,
    (s.amenities LIKE '%"Elevator"%')                              AS has_elevator,
    (s.amenities LIKE '%"Free parking on premises"%')              AS has_free_parking,
    (s.amenities LIKE '%"Pool"%')                                  AS has_pool,
    -- ---------- price ----------
    s.price_local,                                                 -- as advertised, LOCAL currency
    (s.price_local > 0)                                            AS price_valid,
    CASE WHEN s.price_local > 0 THEN s.price_local END             AS price_clean,       -- NULL when invalid
    CASE WHEN s.price_local > 0 AND (log10(s.price_local) > f.log_q3 + 3*(f.log_q3-f.log_q1)
                                  OR log10(s.price_local) < f.log_q1 - 3*(f.log_q3-f.log_q1))
         THEN TRUE ELSE FALSE END                                  AS price_extreme,
    CASE WHEN s.price_local > 0 THEN s.price_local / f.price_median END AS price_ratio_to_city_median, -- unitless: comparable across cities
    CASE WHEN s.price_local > 0 THEN
         CASE WHEN s.price_local <= f.price_q1 THEN 'Q1 (lowest 25%)'
              WHEN s.price_local <= f.price_median THEN 'Q2'
              WHEN s.price_local <= f.price_q3 THEN 'Q3'
              ELSE 'Q4 (highest 25%)' END END                      AS price_quartile_in_city,
    -- ---------- stay rules ----------
    s.minimum_nights_raw                                           AS minimum_nights,
    CASE WHEN s.minimum_nights_raw BETWEEN 1 AND 365 THEN s.minimum_nights_raw END AS minimum_nights_clean,
    s.maximum_nights_raw                                           AS maximum_nights,
    CASE WHEN s.maximum_nights_raw BETWEEN 1 AND 3650 THEN s.maximum_nights_raw END AS maximum_nights_clean,
    s.instant_bookable,
    -- ---------- listing-level review scores (from Listings.csv, all cities) ----------
    s.review_scores_rating, s.review_scores_accuracy, s.review_scores_cleanliness, s.review_scores_checkin,
    s.review_scores_communication, s.review_scores_location, s.review_scores_value,
    (s.review_scores_rating IS NOT NULL)                           AS has_review_score,
    -- ---------- review activity (from Reviews.csv extract) ----------
    -- NULL (= unknown, NOT zero) when the listing lies outside the scope covered by the supplied Reviews file
    CASE WHEN sc.is_complete_file OR (cov.city IS NOT NULL AND s.listing_id <= sc.max_reviewed_listing_id)
         THEN coalesce(rs.review_count_extract, 0) END             AS review_count_extract,
    rs.first_review_date,
    rs.last_review_date,
    (sc.is_complete_file OR (cov.city IS NOT NULL AND s.listing_id <= sc.max_reviewed_listing_id)) AS in_review_scope
FROM stg_listings s
LEFT JOIN dim_city_currency c       ON c.city = s.city
LEFT JOIN ref_city_price_stats f    ON f.city = s.city
LEFT JOIN ref_top_property_types p  ON p.property_type = s.property_type
LEFT JOIN stg_listing_review_stats rs ON rs.listing_id = s.listing_id
LEFT JOIN ref_review_coverage cov   ON cov.city = s.city
CROSS JOIN ref_review_scope sc;

-- ------------------------------------------------------------------
-- fact_reviews_monthly : grain = listing x month (pre-aggregated so Power BI never loads 5M raw rows)
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE fact_reviews_monthly AS
SELECT listing_id, date_trunc('month', review_date)::DATE AS review_month, count(*) AS review_count
FROM stg_reviews GROUP BY 1, 2;

-- ------------------------------------------------------------------
-- dim_calendar : continuous monthly calendar covering all review months
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_calendar AS
SELECT d::DATE AS review_month,
       year(d) AS year, month(d) AS month_number, strftime(d, '%b') AS month_name,
       'Q' || quarter(d) AS quarter, strftime(d, '%Y-%m') AS year_month
FROM generate_series(
        (SELECT min(review_month) FROM fact_reviews_monthly),
        (SELECT max(review_month) FROM fact_reviews_monthly), INTERVAL 1 MONTH) AS g(d);

-- ------------------------------------------------------------------
-- dim_city : city-level reference + review-coverage flag
-- ------------------------------------------------------------------
CREATE OR REPLACE TABLE dim_city AS
SELECT c.city, c.country, c.currency_code,
       count(l.listing_id) AS listing_count,
       (cov.city IS NOT NULL) AS in_review_extract,
       coalesce(cov.review_rows, 0) AS review_rows_in_extract
FROM dim_city_currency c
LEFT JOIN stg_listings l ON l.city = c.city
LEFT JOIN ref_review_coverage cov ON cov.city = c.city
GROUP BY c.city, c.country, c.currency_code, cov.city, cov.review_rows;
