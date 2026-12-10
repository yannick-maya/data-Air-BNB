# Decisions and assumptions log

| ID | Topic | Decision | Reason | Rows affected |
|---|---|---|---|---|
| D-01 | Loading | All columns read as text first; typed in a second step (`stg_*`) | No silent coercion or row loss; every failed cast is visible | 0 failures |
| D-02 | Raw data | Raw CSVs are never edited; all work lives in `airbnb.duckdb` and `data/processed` | Brief requires preserved originals and reproducibility | - |
| D-03 | Currency | Added `dim_city_currency` (1 local currency per city: EUR Paris/Rome, USD New York, AUD Sydney, BRL Rio, TRY Istanbul, MXN Mexico City, THB Bangkok, ZAR Cape Town, HKD Hong Kong) | The data has no currency field. Assumption = currency of the city's country; sanity check: median prices have orders of magnitude consistent with these currencies (Bangkok 1,100; Cape Town 1,069; Paris 80) | 279,712 |
| D-04 | Currency conversion | **No conversion to a common currency.** Prices are analysed per city; cross-city comparison uses `price_ratio_to_city_median` (unitless) | Conversion needs dated, documented exchange rates (not supplied) and adds noise; the unitless index answers "how expensive is this listing relative to its own market" without any rate. Paris vs Rome is the only direct raw comparison (both EUR) | - |
| D-05 | Duplicate review_id | Remove only exact duplicate `(listing_id, review_id)` pairs; keep a review_id repeated across different listings | The brief forbids automatic deletion; (listing_id, review_id) is the documented unique key. In the delivered extract there are 0 duplicates (160 expected in the full file) | 0 |
| D-06 | Price <= 0 | `price_valid = FALSE`, `price_clean = NULL`; row kept | A non-positive nightly price is not a price; excluding it only from price KPIs keeps listing counts intact | 113 |
| D-07 | Extreme prices | Flag `price_extreme` = outside Tukey fences (k = 3) on log10(price) **per city**; kept in the data; "excl. extreme" measures provided; medians are the headline statistic | Prices are log-normal-like; a city-specific, log-scale rule avoids flagging every high price in a pricey city. Not deleted because some are real luxury listings | 641 |
| D-08 | Accommodates = 0 | `accommodates` = NULL | A listing cannot host 0 guests | 85 |
| D-09 | Stay limits | `minimum_nights_clean` NULL above 365; `maximum_nights_clean` NULL above 3,650; raw columns kept | Placeholders (e.g. 2,147,483,647) distort averages | 96 / 53 |
| D-10 | Bedrooms missing | No imputation; `bedrooms_missing` flag; bedroom analysis restricted to known values and the missing share is shown | Imputing would invent data on a key price driver; 10.5% missing | 29,435 |
| D-11 | Host rates | Kept as fractions 0-1; blanks stay NULL (never 0); coverage % shown beside every average | Treating missing as 0 would invent poor performance; coverage differs by city (36% Paris to 84% Hong Kong) | 128,782 / 113,087 |
| D-12 | District | Not used for cross-city analysis; `neighbourhood` is used instead | `district` exists only for New York (86.8% missing overall) | 242,700 |
| D-13 | Review scope | `review_count_extract` = NULL outside the scope covered by the Reviews file (see DQ doc, section 3) | Distinguishes "unknown" from "zero"; avoids understating reviews for the 24,774 Paris listings cut by truncation | 239,796 |
| D-14 | Review trend | Interpreted up to 2018 only; seasonality on 2015-2018 | Truncation removes newer listings, biasing 2019-2021 downward | - |
| D-15 | Privacy | `host_key` pseudonym, no `reviewer_id`, no names, no host location | Brief task 4: do not expose unnecessary identifying information | - |
| D-16 | Listings per host | Use in-dataset count, not `host_total_listings_count` | The reported count differs for 42% of listings (it spans all markets) | 116,973 |
| D-17 | Statistics | Medians and quartiles for prices; Spearman rank correlations for associations | Skewed, non-normal data with outliers; association not causation | - |
| D-18 | Property type | Top 12 types kept, others grouped as `Other` in `property_type_group` (full `property_type` also kept) | Readable visuals; 12 types cover about 90.6% of listings | - |
| D-19 | Tooling | DuckDB + Python + SQL for preparation; Power BI for reporting; no Excel | Brief section 8 (no-Excel policy) | - |
