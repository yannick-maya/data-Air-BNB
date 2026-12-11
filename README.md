# Airbnb Market Intelligence - Track A (Data Analytics)

AnalystLab Africa Experience Lab, Week 1. Interactive Power BI dashboard on **279,712 Airbnb listings** and **5,373,143 review records** in **10 cities**, backed by a reproducible DuckDB/SQL/Python pipeline and an independent validation.

**Repository:** https://github.com/yannick-maya/data-Air-BNB

## Data note

The final build uses the **complete Reviews file**: 5,373,143 records covering all 10 cities (review dates 2008-11-16 to 2021-03-01). It contains the 160 repeated `review_id` values announced in the brief; only exact `(listing_id, review_id)` duplicates would be removed (there are none), while a `review_id` repeated across different listings is kept. An earlier 1,048,575-row Paris-only export was truncated at Excel's row limit; the pipeline detects that case automatically and labels review counts as unknown instead of zero.

The pipeline reads both date formats found in the supplied files (`m/d/yyyy` and ISO `yyyy-mm-dd`). `Listings.csv` must be UTF-8; the copy in `data/new data/` is not valid UTF-8 and is therefore not used by default.

## Project structure
```
data/raw/            original CSVs (never modified; not committed)
data/processed/      tables loaded by Power BI (dim_listings, fact_reviews_monthly, dim_calendar, dim_city)
sql/                 01_load_raw, 02_quality_checks, 03_clean_transform, 04_kpi_queries
scripts/             validate.py (independent pandas checks), make_figures.py
run_pipeline.py      one-command pipeline
outputs/             data_quality_results, missing_values, cleaning_audit, validation_results, kpi/*.csv
powerbi/             power_query_load.m, measures.dax, theme_airbnb.json, DASHBOARD_BUILD_GUIDE.md  (+ your .pbix)
docs/                business understanding, data-quality assessment, data model, decisions log, KPI sheet,
                     validation evidence, executive summary, presentation script, social posts, checklists
screenshots/         dashboard screenshots (to add from Power BI)
```

Datasets and generated tables are deliberately excluded from Git (hundreds of MB). They are rebuilt by the pipeline.

## Tools
Python 3.10+ (tested end-to-end on 3.14.7 with the pinned versions in `requirements.txt`), DuckDB, pandas, matplotlib, SQL, Power BI Desktop (Power Query + DAX). **No Excel** (brief section 8).

## Setup and run
```bash
pip install -r requirements.txt
# put the 4 original files in data/raw/   (Listings.csv, Reviews.csv, and the two data dictionaries)
python run_pipeline.py                      # ~2-3 min on 279,712 listings + 5,373,143 reviews
python scripts/make_figures.py              # optional preview charts for the docs
```
Then follow `powerbi/DASHBOARD_BUILD_GUIDE.md` to build the `.pbix` (load `data/processed/*.csv`, paste the M queries, relationships, DAX measures, 4 pages).

## Methodology in one paragraph
Raw CSVs are loaded as text into DuckDB; 28 data-quality checks are run on the raw layer; a cleaned star schema is built (typed values, flags instead of deletions, pseudonymised host key, review activity pre-aggregated by listing x month into 2,123,729 facts); KPI tables are produced in SQL; 77 key figures are recomputed independently in pandas and compared with the model; the same figures are then checked against Power BI (`docs/validation_evidence.md`).

## Key assumptions
1. One local currency per city (EUR, USD, AUD, BRL, TRY, MXN, THB, ZAR, HKD); no currency conversion; raw prices are never combined across cities. Cross-city price comparison uses a unitless index (price / city median).
2. Price <= 0 is invalid (113 rows, flagged, kept); extreme prices are flagged per city (Tukey, k = 3, log scale), not deleted.
3. Missing values are not imputed in the dashboard; coverage is shown.
4. `review_count` is the number of distinct review records attached to a listing. It is 0 when a listing genuinely has no review in the complete file; it is NULL only if a partial Reviews file is supplied and the listing lies outside the reliable scope.
5. Exact duplicate `(listing_id, review_id)` pairs would be removed; repeated `review_id` across different listings kept (160 repeated values in the full file, 0 exact duplicate pairs).
6. Dates are parsed from both `m/d/yyyy` and ISO `yyyy-mm-dd`; a listing/host date that cannot be parsed becomes NULL and is visible in the quality checks.

## Limitations
Advertised prices are not revenue; review records are not satisfaction; no occupancy or booking data; no currency or snapshot-date field; review text is not supplied; listing ratings are saturated (30.5% of rated listings score 100) and missing for 32.7%; review coverage varies by city (47.6% to 76.7% of listings have at least one review). Associations are not causal. Full list: `docs/data_quality_assessment.md`, `docs/executive_summary.md`.

## Privacy
Hosts are pseudonymised (`host_key`), reviewer ids and listing names are not used in the dashboard data, no personal data is displayed. `host_key` is a deterministic 12-character MD5 pseudonym used only for counting; because `host_id` is a small integer space, a public release should replace it with a salted HMAC or drop it from the exported tables. Coordinates are rounded to 5 decimals, which is still precise; round to 3 decimals for public screenshots if location sensitivity matters.

## Sources and attribution
Dataset: Airbnb Listings and Reviews Dataset supplied by AnalystLab Africa. Tools: DuckDB, pandas, matplotlib, Power BI Desktop. AI coding assistants were used to help draft the pipeline code and the documentation; all outputs were executed on the source data and validated independently (see `docs/contribution_and_feedback_log.md`).
