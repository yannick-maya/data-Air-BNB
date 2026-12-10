-- 04_kpi_queries.sql
-- Task 2 analyses. Each table kpi_* is exported to outputs/kpi/*.csv by run_pipeline.py.
-- RULE: prices are only ever aggregated WITHIN a city (local currency); cross-city comparisons use unitless ratios.

-- Q1 ------------------------------------------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q01_listings_by_city AS
SELECT rank() OVER (ORDER BY count(*) DESC) AS rank, city, country, currency_code,
       count(*) AS listings,
       round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS share_of_listings_pct
FROM dim_listings GROUP BY city, country, currency_code ORDER BY listings DESC;

-- Q2 ------------------------------------------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q02_room_type_by_city AS
SELECT city, room_type, count(*) AS listings,
       round(100.0 * count(*) / sum(count(*)) OVER (PARTITION BY city), 2) AS share_in_city_pct
FROM dim_listings GROUP BY city, room_type ORDER BY city, listings DESC;

CREATE OR REPLACE TABLE kpi_q02_room_type_overall AS
SELECT room_type, count(*) AS listings, round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS share_pct
FROM dim_listings GROUP BY room_type ORDER BY listings DESC;

-- Q3 ------------------------------------------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q03_property_type_overall AS
SELECT property_type, count(*) AS listings, round(100.0 * count(*) / sum(count(*)) OVER (), 2) AS share_pct,
       count(DISTINCT city) AS cities_present
FROM dim_listings GROUP BY property_type ORDER BY listings DESC;

CREATE OR REPLACE TABLE kpi_q03_property_type_by_city AS
SELECT city, property_type_group, count(*) AS listings,
       round(100.0 * count(*) / sum(count(*)) OVER (PARTITION BY city), 2) AS share_in_city_pct
FROM dim_listings GROUP BY city, property_type_group ORDER BY city, listings DESC;

-- Q4 : advertised price within each city, LOCAL currency ----------------------------------------
CREATE OR REPLACE TABLE kpi_q04_price_by_city AS
SELECT city, currency_code,
       count(*) AS listings,
       count(*) FILTER (WHERE price_valid) AS listings_valid_price,
       count(*) FILTER (WHERE NOT price_valid) AS listings_invalid_price,
       count(*) FILTER (WHERE price_extreme) AS listings_extreme_price,
       min(price_clean) AS min_price,
       round(quantile_cont(price_clean, 0.25), 2) AS p25_price,
       round(quantile_cont(price_clean, 0.50), 2) AS median_price,
       round(avg(price_clean), 2) AS mean_price,
       round(quantile_cont(price_clean, 0.75), 2) AS p75_price,
       round(quantile_cont(price_clean, 0.95), 2) AS p95_price,
       max(price_clean) AS max_price,
       round(quantile_cont(price_clean, 0.50) FILTER (WHERE NOT price_extreme), 2) AS median_price_excl_extreme,
       round(avg(price_clean) FILTER (WHERE NOT price_extreme), 2) AS mean_price_excl_extreme,
       round(avg(price_clean) / quantile_cont(price_clean, 0.50), 3) AS mean_to_median_ratio
FROM dim_listings GROUP BY city, currency_code ORDER BY listings DESC;

CREATE OR REPLACE TABLE kpi_q04_price_by_city_room_type AS
SELECT city, currency_code, room_type, count(price_clean) AS listings_valid_price,
       round(quantile_cont(price_clean, 0.50), 2) AS median_price,
       round(quantile_cont(price_clean, 0.50) / max(m.price_median), 3) AS median_ratio_to_city_median
FROM dim_listings d JOIN ref_city_price_stats m USING (city)
GROUP BY city, currency_code, room_type ORDER BY city, median_price DESC;

-- Q5 : neighbourhood concentration (district is populated for New York only) --------------------
CREATE OR REPLACE TABLE kpi_q05_top_neighbourhoods AS
WITH n AS (
  SELECT city, neighbourhood, count(*) AS listings,
         round(quantile_cont(price_clean, 0.5), 2) AS median_price_local
  FROM dim_listings GROUP BY city, neighbourhood),
r AS (SELECT *, row_number() OVER (PARTITION BY city ORDER BY listings DESC) AS rank_in_city,
             round(100.0 * listings / sum(listings) OVER (PARTITION BY city), 2) AS share_in_city_pct FROM n)
SELECT * FROM r WHERE rank_in_city <= 10 ORDER BY city, rank_in_city;

CREATE OR REPLACE TABLE kpi_q05_district_completeness AS
SELECT city, count(*) AS listings, count(district) AS listings_with_district,
       round(100.0 * count(district) / count(*), 2) AS district_completeness_pct,
       count(DISTINCT neighbourhood) AS distinct_neighbourhoods
FROM dim_listings GROUP BY city ORDER BY listings DESC;

-- Q6 : highest listing-level review scores -------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q06_score_saturation_by_city AS
SELECT city, count(*) AS listings, count(review_scores_rating) AS listings_with_rating,
       round(100.0 * count(review_scores_rating) / count(*), 2) AS rating_coverage_pct,
       count(*) FILTER (WHERE review_scores_rating = 100) AS listings_rated_100,
       round(100.0 * count(*) FILTER (WHERE review_scores_rating = 100) / nullif(count(review_scores_rating),0), 2) AS pct_of_rated_listings_at_100,
       round(avg(review_scores_rating), 2) AS avg_rating,
       round(quantile_cont(review_scores_rating, 0.5), 1) AS median_rating
FROM dim_listings GROUP BY city ORDER BY listings DESC;

-- Top 25 : rating desc, then mean of the six sub-scores, then listing_id (deterministic). Many listings tie at 100.
CREATE OR REPLACE TABLE kpi_q06_top_rated_listings AS
SELECT listing_id, city, room_type, property_type, review_scores_rating,
       round((review_scores_accuracy + review_scores_cleanliness + review_scores_checkin
            + review_scores_communication + review_scores_location + review_scores_value) / 6.0, 2) AS mean_sub_score,
       review_count_extract
FROM dim_listings
WHERE review_scores_rating IS NOT NULL AND review_scores_accuracy IS NOT NULL AND review_scores_cleanliness IS NOT NULL
  AND review_scores_checkin IS NOT NULL AND review_scores_communication IS NOT NULL
  AND review_scores_location IS NOT NULL AND review_scores_value IS NOT NULL
ORDER BY review_scores_rating DESC, mean_sub_score DESC, listing_id
LIMIT 25;

-- Q7 : number of reviews per listing (Reviews extract) -------------------------------------------
CREATE OR REPLACE TABLE kpi_q07_reviews_per_listing_summary AS
SELECT city, count(*) AS listings_in_city,
       count(*) FILTER (WHERE review_count_extract > 0) AS listings_with_reviews_in_extract,
       sum(review_count_extract) AS total_review_records,
       round(avg(review_count_extract) FILTER (WHERE review_count_extract > 0), 2) AS mean_reviews_per_reviewed_listing,
       quantile_cont(review_count_extract, 0.5) FILTER (WHERE review_count_extract > 0) AS median_reviews_per_reviewed_listing,
       quantile_cont(review_count_extract, 0.9) FILTER (WHERE review_count_extract > 0) AS p90_reviews_per_reviewed_listing,
       max(review_count_extract) AS max_reviews_single_listing
FROM dim_listings WHERE in_review_scope GROUP BY city;

CREATE OR REPLACE TABLE kpi_q07_review_count_buckets AS
SELECT city,
       CASE WHEN review_count_extract = 0 THEN '0 (none in extract)' WHEN review_count_extract = 1 THEN '1'
            WHEN review_count_extract <= 5 THEN '2-5' WHEN review_count_extract <= 10 THEN '6-10'
            WHEN review_count_extract <= 25 THEN '11-25' WHEN review_count_extract <= 50 THEN '26-50'
            WHEN review_count_extract <= 100 THEN '51-100' ELSE '100+' END AS review_count_bucket,
       count(*) AS listings
FROM dim_listings WHERE in_review_scope GROUP BY 1, 2 ORDER BY city, min(review_count_extract);

CREATE OR REPLACE TABLE kpi_q07_top_reviewed_listings AS
SELECT listing_id, city, room_type, property_type, neighbourhood, review_count_extract, review_scores_rating,
       first_review_date, last_review_date
FROM dim_listings WHERE in_review_scope ORDER BY review_count_extract DESC, listing_id LIMIT 20;

-- Q8 : review activity over time ----------------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q08_reviews_by_month AS
SELECT f.review_month, c.year_month, sum(f.review_count) AS review_records, count(DISTINCT f.listing_id) AS listings_reviewed
FROM fact_reviews_monthly f JOIN dim_calendar c USING (review_month)
GROUP BY 1, 2 ORDER BY 1;

CREATE OR REPLACE TABLE kpi_q08_reviews_by_year AS
WITH y AS (SELECT year(review_month) AS year, sum(review_count) AS review_records,
                  count(DISTINCT listing_id) AS listings_reviewed, count(DISTINCT review_month) AS months_covered
           FROM fact_reviews_monthly GROUP BY 1)
SELECT *, round(100.0 * (review_records - lag(review_records) OVER (ORDER BY year)) / lag(review_records) OVER (ORDER BY year), 1) AS yoy_change_pct
FROM y ORDER BY year;

CREATE OR REPLACE TABLE kpi_q08_seasonality AS   -- average share of the year's reviews by calendar month, 2015-2018 only: later years are affected by the truncation of the Reviews extract
WITH m AS (SELECT year(review_month) AS y, month(review_month) AS mo, sum(review_count) AS n FROM fact_reviews_monthly
           WHERE year(review_month) BETWEEN 2015 AND 2018 GROUP BY 1, 2),
s AS (SELECT y, mo, 100.0 * n / sum(n) OVER (PARTITION BY y) AS share FROM m)
SELECT mo AS month_number, round(avg(share), 2) AS avg_share_of_year_pct FROM s GROUP BY mo ORDER BY mo;

-- Q9 : host indicators by city --------------------------------------------------------------------
CREATE OR REPLACE TABLE kpi_q09_host_indicators_by_city AS
SELECT city, count(*) AS listings, count(DISTINCT host_key) AS hosts_in_dataset,
       round(1.0 * count(*) / count(DISTINCT host_key), 2) AS listings_per_host_in_dataset,
       round(100.0 * count(*) FILTER (WHERE host_is_multi_listing) / count(*), 2) AS pct_listings_by_multi_listing_hosts,
       round(100.0 * count(host_response_rate) / count(*), 2) AS response_rate_coverage_pct,
       round(100.0 * avg(host_response_rate), 2) AS avg_host_response_rate_pct,
       round(100.0 * count(host_acceptance_rate) / count(*), 2) AS acceptance_rate_coverage_pct,
       round(100.0 * avg(host_acceptance_rate), 2) AS avg_host_acceptance_rate_pct,
       round(100.0 * count(*) FILTER (WHERE host_is_superhost) / nullif(count(host_is_superhost), 0), 2) AS superhost_pct,
       round(100.0 * count(*) FILTER (WHERE host_identity_verified) / nullif(count(host_identity_verified), 0), 2) AS identity_verified_pct,
       round(100.0 * count(*) FILTER (WHERE instant_bookable) / count(*), 2) AS instant_bookable_pct
FROM dim_listings GROUP BY city ORDER BY listings DESC;

CREATE OR REPLACE TABLE kpi_q09_response_time_by_city AS
SELECT city, coalesce(host_response_time, '(missing)') AS host_response_time, count(*) AS listings,
       round(100.0 * count(*) / sum(count(*)) OVER (PARTITION BY city), 2) AS share_in_city_pct
FROM dim_listings GROUP BY 1, 2 ORDER BY city, listings DESC;

CREATE OR REPLACE TABLE kpi_q09_listings_per_host_distribution AS
SELECT CASE WHEN n = 1 THEN '1' WHEN n <= 5 THEN '2-5' WHEN n <= 20 THEN '6-20' ELSE '21+' END AS listings_per_host_band,
       count(*) AS hosts, sum(n) AS listings, round(100.0 * sum(n) / sum(sum(n)) OVER (), 2) AS share_of_listings_pct
FROM (SELECT host_key, count(*) AS n FROM dim_listings GROUP BY host_key) GROUP BY 1 ORDER BY min(n);

-- Q10 : characteristics of higher-priced listings (association only, NOT causation) ------------------
CREATE OR REPLACE TABLE kpi_q10_price_by_capacity AS
SELECT city, currency_code, accommodates_band, count(price_clean) AS listings_valid_price,
       round(quantile_cont(price_clean, 0.5), 2) AS median_price,
       round(quantile_cont(price_ratio_to_city_median, 0.5), 3) AS median_ratio_to_city_median
FROM dim_listings WHERE accommodates_band IS NOT NULL
GROUP BY city, currency_code, accommodates_band ORDER BY city, try_cast(replace(accommodates_band, '+', '') AS INT);

CREATE OR REPLACE TABLE kpi_q10_price_by_bedrooms AS
SELECT city, currency_code, CASE WHEN bedrooms >= 5 THEN '5+' ELSE CAST(CAST(bedrooms AS INT) AS VARCHAR) END AS bedrooms_band,
       count(price_clean) AS listings_valid_price, round(quantile_cont(price_clean, 0.5), 2) AS median_price,
       round(quantile_cont(price_ratio_to_city_median, 0.5), 3) AS median_ratio_to_city_median
FROM dim_listings WHERE bedrooms IS NOT NULL
GROUP BY 1, 2, 3 ORDER BY city, bedrooms_band;

-- Spearman rank correlation (price vs characteristic) computed within each city on valid prices
CREATE OR REPLACE TABLE kpi_q10_price_rank_correlations AS
WITH base AS (
  SELECT city, price_clean, accommodates, bedrooms, amenity_count, review_scores_rating FROM dim_listings WHERE price_valid),
rk AS (
  SELECT city,
    rank() OVER (PARTITION BY city ORDER BY price_clean) AS rp,
    CASE WHEN accommodates IS NOT NULL THEN rank() OVER (PARTITION BY city, accommodates IS NULL ORDER BY accommodates) END AS ra,
    CASE WHEN bedrooms IS NOT NULL THEN rank() OVER (PARTITION BY city, bedrooms IS NULL ORDER BY bedrooms) END AS rb,
    CASE WHEN amenity_count IS NOT NULL THEN rank() OVER (PARTITION BY city, amenity_count IS NULL ORDER BY amenity_count) END AS rc,
    CASE WHEN review_scores_rating IS NOT NULL THEN rank() OVER (PARTITION BY city, review_scores_rating IS NULL ORDER BY review_scores_rating) END AS rr
  FROM base)
SELECT city,
       round(corr(rp, ra), 3) AS spearman_price_vs_accommodates,
       round(corr(rp, rb), 3) AS spearman_price_vs_bedrooms,
       round(corr(rp, rc), 3) AS spearman_price_vs_amenity_count,
       round(corr(rp, rr), 3) AS spearman_price_vs_rating
FROM rk GROUP BY city ORDER BY city;

-- Lift: how much more (or less) common is each characteristic among the top-25% priced listings of a city?
CREATE OR REPLACE TABLE kpi_q10_top_quartile_profile AS
WITH f AS (
  SELECT city, price_quartile_in_city = 'Q4 (highest 25%)' AS top_q,
         (room_type = 'Entire place') AS entire_place, (accommodates >= 4) AS sleeps_4_plus, (bedrooms >= 2) AS two_plus_bedrooms,
         has_air_conditioning, has_wifi, has_kitchen, has_washer, has_workspace, has_elevator, has_free_parking, has_pool,
         host_is_superhost, instant_bookable, (amenity_count >= 30) AS amenities_30_plus
  FROM dim_listings WHERE price_valid)
SELECT city, feature,
       round(100.0 * avg(CASE WHEN top_q THEN v::INT END), 1) AS pct_in_top_quartile,
       round(100.0 * avg(CASE WHEN NOT top_q THEN v::INT END), 1) AS pct_in_other_quartiles,
       round(avg(CASE WHEN top_q THEN v::INT END) / nullif(avg(CASE WHEN NOT top_q THEN v::INT END), 0), 2) AS lift,
       count(v) AS listings_with_data
FROM f
UNPIVOT (v FOR feature IN (entire_place, sleeps_4_plus, two_plus_bedrooms, has_air_conditioning, has_wifi, has_kitchen,
                           has_washer, has_workspace, has_elevator, has_free_parking, has_pool, host_is_superhost,
                           instant_bookable, amenities_30_plus))
GROUP BY city, feature ORDER BY city, lift DESC;

-- Q11 : listing-level review scores by property / room type / city ------------------------------------
CREATE OR REPLACE TABLE kpi_q11_scores_by_room_type AS
SELECT city, room_type, count(review_scores_rating) AS rated_listings, round(avg(review_scores_rating), 2) AS avg_rating,
       round(quantile_cont(review_scores_rating, 0.5), 1) AS median_rating
FROM dim_listings GROUP BY city, room_type ORDER BY city, rated_listings DESC;

CREATE OR REPLACE TABLE kpi_q11_scores_by_property_type AS
SELECT property_type_group, count(review_scores_rating) AS rated_listings, round(avg(review_scores_rating), 2) AS avg_rating,
       round(quantile_cont(review_scores_rating, 0.5), 1) AS median_rating
FROM dim_listings GROUP BY 1 HAVING count(review_scores_rating) >= 100 ORDER BY avg_rating DESC;

CREATE OR REPLACE TABLE kpi_q11_subscores_by_city AS
SELECT city, round(avg(review_scores_accuracy), 2) AS accuracy, round(avg(review_scores_cleanliness), 2) AS cleanliness,
       round(avg(review_scores_checkin), 2) AS checkin, round(avg(review_scores_communication), 2) AS communication,
       round(avg(review_scores_location), 2) AS location, round(avg(review_scores_value), 2) AS value
FROM dim_listings GROUP BY city ORDER BY city;

-- Q12 : review activity vs listing-level rating (Spearman, only where review records exist) -------------
CREATE OR REPLACE TABLE kpi_q12_review_activity_vs_rating AS
WITH b AS (SELECT city, review_count_extract AS n, review_scores_rating AS s FROM dim_listings
           WHERE in_review_scope AND review_count_extract > 0 AND review_scores_rating IS NOT NULL),
r AS (SELECT city, n, s, rank() OVER (PARTITION BY city ORDER BY n) AS rn, rank() OVER (PARTITION BY city ORDER BY s) AS rs FROM b)
SELECT city, count(*) AS listings, round(corr(rn, rs), 3) AS spearman_reviews_vs_rating,
       round(avg(s) FILTER (WHERE n <= 5), 2) AS avg_rating_1_to_5_reviews,
       round(avg(s) FILTER (WHERE n BETWEEN 6 AND 25), 2) AS avg_rating_6_to_25_reviews,
       round(avg(s) FILTER (WHERE n > 25), 2) AS avg_rating_over_25_reviews
FROM r GROUP BY city;
