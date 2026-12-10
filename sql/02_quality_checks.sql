-- 02_quality_checks.sql
-- Data-quality assessment on the RAW layer. Result: table dq_results
-- status: PASS (observed matches expectation) | FAIL (differs from the assignment brief) | INFO (informational)

CREATE OR REPLACE TABLE dq_results AS
WITH
l AS (SELECT * FROM raw_listings),
r AS (SELECT * FROM raw_reviews),
l_city AS (SELECT city, try_cast(price AS DOUBLE) p FROM l),
fences AS (  -- per-city Tukey fences on log10(price), k = 3 (same rule as 03_clean_transform.sql)
    SELECT city, quantile_cont(log10(p), 0.25) q1, quantile_cont(log10(p), 0.75) q3
    FROM l_city WHERE p > 0 GROUP BY city
),
m AS (
SELECT 'C01' id,'Structure' category,'Listings: number of records' check_name,(SELECT count(*) FROM l)::VARCHAR observed,'279712' expected,
       CASE WHEN (SELECT count(*) FROM l)=279712 THEN 'PASS' ELSE 'FAIL' END status,'Brief section 4' note
UNION ALL SELECT 'C02','Structure','Listings: number of columns',(SELECT count(*) FROM information_schema.columns WHERE table_name='raw_listings')::VARCHAR,'33',
       CASE WHEN (SELECT count(*) FROM information_schema.columns WHERE table_name='raw_listings')=33 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C03','Structure','Reviews: number of records',(SELECT count(*) FROM r)::VARCHAR,'5373143',
       CASE WHEN (SELECT count(*) FROM r)=5373143 THEN 'PASS' ELSE 'FAIL' END,
       'The delivered file has the expected 5,373,143 records; the earlier 1,048,575-row export had been truncated at the Excel row limit'
UNION ALL SELECT 'C04','Structure','Reviews: number of columns',(SELECT count(*) FROM information_schema.columns WHERE table_name='raw_reviews')::VARCHAR,'4',
       CASE WHEN (SELECT count(*) FROM information_schema.columns WHERE table_name='raw_reviews')=4 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C05','Keys','Listings: listing_id is unique (rows - distinct ids)',((SELECT count(*) FROM l)-(SELECT count(DISTINCT listing_id) FROM l))::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l)=(SELECT count(DISTINCT listing_id) FROM l) THEN 'PASS' ELSE 'FAIL' END,'Primary key'
UNION ALL SELECT 'C06','Keys','Listings: NULL listing_id',(SELECT count(*) FROM l WHERE listing_id IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE listing_id IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C07','Keys','Reviews: review_id values that appear more than once',(SELECT count(*) FROM (SELECT review_id FROM r GROUP BY 1 HAVING count(*)>1))::VARCHAR,'160',
       CASE WHEN (SELECT count(*) FROM (SELECT review_id FROM r GROUP BY 1 HAVING count(*)>1))=160 THEN 'PASS' ELSE 'FAIL' END,
       'Matches the brief; repeated review_id values are investigated and handled, never deleted automatically (D-05)'
UNION ALL SELECT 'C08','Keys','Reviews: (listing_id, review_id) pairs that appear more than once',(SELECT count(*) FROM (SELECT listing_id,review_id FROM r GROUP BY 1,2 HAVING count(*)>1))::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM (SELECT listing_id,review_id FROM r GROUP BY 1,2 HAVING count(*)>1))=0 THEN 'PASS' ELSE 'FAIL' END,'Composite key'
UNION ALL SELECT 'C09','Keys','Reviews: orphan listing_id (not in Listings)',(SELECT count(*) FROM r LEFT JOIN l USING(listing_id) WHERE l.listing_id IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM r LEFT JOIN l USING(listing_id) WHERE l.listing_id IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,'Foreign key integrity'
UNION ALL SELECT 'C10','Keys','Listings with at least one review in the Reviews file',(SELECT count(DISTINCT listing_id) FROM r)::VARCHAR,'info','INFO','One-to-many relationship'
UNION ALL SELECT 'C11','Keys','Listings with NO review record in the Reviews file',(SELECT count(*) FROM l LEFT JOIN (SELECT DISTINCT listing_id FROM r) x USING(listing_id) WHERE x.listing_id IS NULL)::VARCHAR,'info','INFO','Not an error: not every listing has a review record'
UNION ALL SELECT 'C12','Coverage','Cities present in Listings',(SELECT count(DISTINCT city) FROM l)::VARCHAR,'10',
       CASE WHEN (SELECT count(DISTINCT city) FROM l)=10 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C13','Coverage','Cities covered by the Reviews file',(SELECT count(DISTINCT l.city) FROM r JOIN l USING(listing_id))::VARCHAR,'10',
       CASE WHEN (SELECT count(DISTINCT l.city) FROM r JOIN l USING(listing_id))=10 THEN 'PASS' ELSE 'FAIL' END,
       'All 10 cities are covered; the pipeline still guards against a partial Reviews file'
UNION ALL SELECT 'C14','Validity','Price: non-numeric / unparseable',(SELECT count(*) FROM l WHERE price IS NOT NULL AND try_cast(price AS DOUBLE) IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE price IS NOT NULL AND try_cast(price AS DOUBLE) IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,'Price is already numeric in this file'
UNION ALL SELECT 'C15','Validity','Price: NULL',(SELECT count(*) FROM l WHERE price IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE price IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C16','Validity','Price: zero or negative (invalid for analysis)',(SELECT count(*) FROM l WHERE try_cast(price AS DOUBLE)<=0)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE try_cast(price AS DOUBLE)<=0)=0 THEN 'PASS' ELSE 'FAIL' END,'Flagged price_valid = FALSE, excluded from price KPIs, rows kept'
UNION ALL SELECT 'C17','Validity','Price: extreme (outside Tukey fences k=3 on log10 price, per city)',
       (SELECT count(*) FROM l_city JOIN fences USING(city) WHERE p>0 AND (log10(p)>q3+3*(q3-q1) OR log10(p)<q1-3*(q3-q1)))::VARCHAR,'info','INFO','Flagged price_extreme; kept in data; excluded only from "robust" measures'
UNION ALL SELECT 'C18','Validity','Accommodates = 0',(SELECT count(*) FROM l WHERE try_cast(accommodates AS INT)=0)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE try_cast(accommodates AS INT)=0)=0 THEN 'PASS' ELSE 'FAIL' END,'Set to NULL in dim_listings.accommodates'
UNION ALL SELECT 'C19','Validity','minimum_nights > 365',(SELECT count(*) FROM l WHERE try_cast(minimum_nights AS BIGINT)>365)::VARCHAR,'info','INFO','minimum_nights_clean = NULL above 365'
UNION ALL SELECT 'C20','Validity','maximum_nights > 3650 (placeholder values such as 2,147,483,647)',(SELECT count(*) FROM l WHERE try_cast(maximum_nights AS BIGINT)>3650)::VARCHAR,'info','INFO','maximum_nights_clean = NULL above 3650'
UNION ALL SELECT 'C21','Validity','Host response/acceptance rate outside [0,1]',(SELECT count(*) FROM l WHERE try_cast(host_response_rate AS DOUBLE) NOT BETWEEN 0 AND 1 OR try_cast(host_acceptance_rate AS DOUBLE) NOT BETWEEN 0 AND 1)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE try_cast(host_response_rate AS DOUBLE) NOT BETWEEN 0 AND 1 OR try_cast(host_acceptance_rate AS DOUBLE) NOT BETWEEN 0 AND 1)=0 THEN 'PASS' ELSE 'FAIL' END,'Rates are fractions (0-1), not percentages'
UNION ALL SELECT 'C22','Validity','review_scores_rating outside [0,100] or sub-scores outside [0,10]',
       (SELECT count(*) FROM l WHERE try_cast(review_scores_rating AS DOUBLE) NOT BETWEEN 0 AND 100
           OR try_cast(review_scores_accuracy AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_cleanliness AS DOUBLE) NOT BETWEEN 0 AND 10
           OR try_cast(review_scores_checkin AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_communication AS DOUBLE) NOT BETWEEN 0 AND 10
           OR try_cast(review_scores_location AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_value AS DOUBLE) NOT BETWEEN 0 AND 10)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE try_cast(review_scores_rating AS DOUBLE) NOT BETWEEN 0 AND 100
           OR try_cast(review_scores_accuracy AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_cleanliness AS DOUBLE) NOT BETWEEN 0 AND 10
           OR try_cast(review_scores_checkin AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_communication AS DOUBLE) NOT BETWEEN 0 AND 10
           OR try_cast(review_scores_location AS DOUBLE) NOT BETWEEN 0 AND 10 OR try_cast(review_scores_value AS DOUBLE) NOT BETWEEN 0 AND 10)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C23','Validity','Latitude/longitude missing or out of range',(SELECT count(*) FROM l WHERE try_cast(latitude AS DOUBLE) NOT BETWEEN -90 AND 90 OR try_cast(longitude AS DOUBLE) NOT BETWEEN -180 AND 180 OR latitude IS NULL OR longitude IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE try_cast(latitude AS DOUBLE) NOT BETWEEN -90 AND 90 OR try_cast(longitude AS DOUBLE) NOT BETWEEN -180 AND 180 OR latitude IS NULL OR longitude IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C24','Validity','host_since unparseable (m/d/Y or ISO)',(SELECT count(*) FROM l WHERE host_since IS NOT NULL AND coalesce(try_strptime(host_since,'%m/%d/%Y'),try_strptime(host_since,'%Y-%m-%d')) IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE host_since IS NOT NULL AND coalesce(try_strptime(host_since,'%m/%d/%Y'),try_strptime(host_since,'%Y-%m-%d')) IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C25','Validity','Review date unparseable (m/d/Y or ISO)',(SELECT count(*) FROM r WHERE coalesce(try_strptime(date,'%m/%d/%Y'),try_strptime(date,'%Y-%m-%d')) IS NULL)::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM r WHERE coalesce(try_strptime(date,'%m/%d/%Y'),try_strptime(date,'%Y-%m-%d')) IS NULL)=0 THEN 'PASS' ELSE 'FAIL' END,''
UNION ALL SELECT 'C26','Validity','Listing names with encoding corruption (mojibake: Ã / â€)',(SELECT count(*) FROM l WHERE name LIKE '%Ã%' OR name LIKE '%â€%')::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l WHERE name LIKE '%Ã%' OR name LIKE '%â€%')=0 THEN 'PASS' ELSE 'FAIL' END,'Corrupted at source (double-encoded UTF-8). Not repaired; name is excluded from the dashboard data'
UNION ALL SELECT 'C27','Duplicates','Potential duplicate listings (same host + lat + long + name, different listing_id)',
       (SELECT coalesce(sum(c-1),0) FROM (SELECT count(*) c FROM l GROUP BY host_id,latitude,longitude,name HAVING count(*)>1))::VARCHAR,'info','INFO','Reported only; not removed (could be legitimate multi-unit buildings)'
UNION ALL SELECT 'C28','Duplicates','Fully identical rows (all 33 columns)',((SELECT count(*) FROM l) - (SELECT count(*) FROM (SELECT DISTINCT * FROM l)))::VARCHAR,'0',
       CASE WHEN (SELECT count(*) FROM l)=(SELECT count(*) FROM (SELECT DISTINCT * FROM l)) THEN 'PASS' ELSE 'FAIL' END,''
)
SELECT * FROM m ORDER BY id;
