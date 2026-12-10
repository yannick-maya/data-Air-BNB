# Airbnb Market Intelligence - Track A (Data Analytics)
AnalystLab Africa Experience Lab, Week 1. Interactive Power BI dashboard on 279,712 Airbnb listings in 10 cities, backed by a reproducible DuckDB/SQL/Python pipeline and a documented validation.

## Important data warning
The `Reviews.csv` received contains **1,048,575 rows (Paris only)** instead of 5,373,143: it was truncated at Excel's row limit. The pipeline detects this, labels all review KPIs as "extract" and adapts automatically when the complete file is supplied. Details: `docs/data_quality_assessment.md`.

## Project structure
```
data/raw/            original CSVs (never modified; not included in the zip)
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

## Tools
Python 3.10+, DuckDB, pandas, matplotlib, SQL, Power BI Desktop (Power Query + DAX). **No Excel** (brief section 8).

## Setup and run
```bash
pip install -r requirements.txt
# put the 4 original files in data/raw/   (Listings.csv, Reviews.csv, and the two data dictionaries)
python run_pipeline.py                      # ~25 s on the current extract
python run_pipeline.py --reviews data/raw/Reviews_FULL.csv   # when the complete Reviews file is available
python scripts/make_figures.py              # optional preview charts for the docs
```
Then follow `powerbi/DASHBOARD_BUILD_GUIDE.md` to build the `.pbix` (load `data/processed/*.csv`, paste the M queries, relationships, DAX measures, 4 pages).

## Methodology in one paragraph
Raw CSVs are loaded as text into DuckDB; 28 data-quality checks are run on the raw layer; a cleaned star schema is built (typed values, flags instead of deletions, pseudonymised host key, review activity pre-aggregated by listing x month); KPI tables are produced in SQL; 76 key figures are recomputed independently in pandas and compared with the model; the same figures are then checked against Power BI (`docs/validation_evidence.md`).

## Key assumptions
1. One local currency per city (EUR, USD, AUD, BRL, TRY, MXN, THB, ZAR, HKD); no currency conversion; raw prices are never combined across cities. Cross-city price comparison uses a unitless index (price / city median).
2. Price <= 0 is invalid (113 rows, flagged, kept); extreme prices are flagged per city (Tukey, k = 3, log scale), not deleted.
3. Missing values are not imputed in the dashboard; coverage is shown.
4. A listing outside the part of the Reviews file that is trustworthy has an *unknown* review count (NULL), not zero.
5. Exact duplicate (listing_id, review_id) pairs would be removed; repeated review_id across different listings kept (0 and 0 in the extract; 160 expected in the full file).

## Limitations
Advertised prices are not revenue; review records are not satisfaction; no occupancy or booking data; truncated Paris-only reviews; no currency or snapshot-date field; associations are not causal. Full list: `docs/data_quality_assessment.md`, `docs/executive_summary.md`.

## Privacy
Hosts are pseudonymised (`host_key`), reviewer ids and listing names are not used in the dashboard data, no personal data is displayed.

## Sources and attribution
Dataset: Airbnb Listings and Reviews Dataset supplied by AnalystLab Africa. Tools: DuckDB, pandas, matplotlib, Power BI Desktop. An AI assistant (Claude, Anthropic) was used to help draft the pipeline code and the documentation; all outputs were executed and validated against the source data.
