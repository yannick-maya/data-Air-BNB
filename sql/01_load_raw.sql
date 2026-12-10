-- 01_load_raw.sql
-- Raw layer: everything is loaded as VARCHAR so that no value is silently coerced or lost.
-- Typing/cleaning happens later in 03_clean_transform.sql. The original CSVs are never modified.
-- Placeholders {listings_path} / {reviews_path} are filled in by run_pipeline.py.

CREATE OR REPLACE TABLE raw_listings AS
SELECT * FROM read_csv('{listings_path}', header = true, all_varchar = true);

CREATE OR REPLACE TABLE raw_reviews AS
SELECT * FROM read_csv('{reviews_path}', header = true, all_varchar = true);
