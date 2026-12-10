#!/usr/bin/env python3
"""
run_pipeline.py - reproducible end-to-end pipeline for the AnalystLab Africa Week-1 Airbnb project (Track A).

    python run_pipeline.py                       # uses data/raw/Listings.csv and data/raw/Reviews.csv
    python run_pipeline.py --reviews path/to/FULL_Reviews.csv

Steps
  1. Load raw CSVs into DuckDB as VARCHAR            (sql/01_load_raw.sql)
  2. Data-quality assessment                         (sql/02_quality_checks.sql) -> outputs/data_quality_results.csv
  3. Clean + model (star schema)                     (sql/03_clean_transform.sql)
  4. KPI / analysis tables                           (sql/04_kpi_queries.sql)    -> outputs/kpi/*.csv
  5. Export Power BI tables                          -> data/processed/*.csv
  6. Independent validation with pandas (no DuckDB)  -> outputs/validation_results.csv
Raw files are only ever read, never modified.
"""
import argparse, json, sys, time
from pathlib import Path
import duckdb
import pandas as pd

ROOT = Path(__file__).resolve().parent
SQL = ROOT / "sql"


def run_sql(con, name, **params):
    text = (SQL / name).read_text(encoding="utf-8")
    for k, v in params.items():
        text = text.replace("{" + k + "}", str(v).replace("\\", "/"))
    con.execute(text)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--listings", default=str(ROOT / "data/raw/Listings.csv"))
    ap.add_argument("--reviews", default=str(ROOT / "data/raw/Reviews.csv"))
    ap.add_argument("--db", default=str(ROOT / "data/processed/airbnb.duckdb"))
    ap.add_argument("--skip-validation", action="store_true")
    a = ap.parse_args()
    for p in (a.listings, a.reviews):
        if not Path(p).exists():
            sys.exit(f"Missing input file: {p}  (put the original CSVs in data/raw/ or pass --listings/--reviews)")

    (ROOT / "outputs/kpi").mkdir(parents=True, exist_ok=True)
    (ROOT / "data/processed").mkdir(parents=True, exist_ok=True)
    Path(a.db).unlink(missing_ok=True)
    con = duckdb.connect(a.db)
    t0 = time.time()

    print("[1/6] loading raw files ...")
    run_sql(con, "01_load_raw.sql", listings_path=a.listings, reviews_path=a.reviews)

    print("[2/6] data-quality assessment ...")
    run_sql(con, "02_quality_checks.sql")
    dq = con.execute("SELECT * FROM dq_results ORDER BY id").df()
    dq.to_csv(ROOT / "outputs/data_quality_results.csv", index=False, encoding="utf-8-sig")

    # missing values per column (raw layer) - dynamic across all columns
    rows = []
    for tbl in ("raw_listings", "raw_reviews"):
        n = con.execute(f"SELECT count(*) FROM {tbl}").fetchone()[0]
        for (col,) in con.execute(
            f"SELECT column_name FROM information_schema.columns WHERE table_name='{tbl}' ORDER BY ordinal_position").fetchall():
            nulls = con.execute(f'SELECT count(*) FROM {tbl} WHERE "{col}" IS NULL OR trim("{col}") = \'\'').fetchone()[0]
            rows.append((tbl.replace("raw_", ""), col, n, nulls, round(100.0 * nulls / n, 2)))
    pd.DataFrame(rows, columns=["table", "column", "rows", "missing", "missing_pct"]).to_csv(
        ROOT / "outputs/missing_values.csv", index=False, encoding="utf-8-sig")

    print("[3/6] cleaning and modelling ...")
    run_sql(con, "03_clean_transform.sql")

    print("[4/6] KPI queries ...")
    run_sql(con, "04_kpi_queries.sql")
    for (t,) in con.execute("SELECT table_name FROM information_schema.tables WHERE table_name LIKE 'kpi_%' ORDER BY 1").fetchall():
        con.execute(f"SELECT * FROM {t}").df().to_csv(ROOT / f"outputs/kpi/{t}.csv", index=False, encoding="utf-8-sig")

    print("[5/6] exporting Power BI tables ...")
    exports = {
        "dim_listings":         "SELECT * FROM dim_listings ORDER BY listing_id",
        "fact_reviews_monthly": "SELECT * FROM fact_reviews_monthly ORDER BY listing_id, review_month",
        "dim_calendar":         "SELECT * FROM dim_calendar ORDER BY review_month",
        "dim_city":             "SELECT * FROM dim_city ORDER BY listing_count DESC",
    }
    for name, q in exports.items():
        con.execute(f"COPY ({q}) TO '{(ROOT / 'data/processed' / (name + '.csv')).as_posix()}' (HEADER, DELIMITER ',')")
        print(f"      {name}.csv: {con.execute(f'SELECT count(*) FROM {name}').fetchone()[0]:,} rows")

    # cleaning audit trail (rows touched by each rule)
    audit = con.execute("""
        SELECT 'price <= 0 -> price_clean = NULL (row kept)' rule, count(*) FILTER (WHERE NOT price_valid) rows_affected FROM dim_listings
        UNION ALL SELECT 'extreme price flagged (price_extreme)', count(*) FILTER (WHERE price_extreme) FROM dim_listings
        UNION ALL SELECT 'accommodates = 0 -> NULL', count(*) FILTER (WHERE accommodates IS NULL) FROM dim_listings
        UNION ALL SELECT 'minimum_nights > 365 -> NULL (clean col)', count(*) FILTER (WHERE minimum_nights_clean IS NULL) FROM dim_listings
        UNION ALL SELECT 'maximum_nights > 3650 -> NULL (clean col)', count(*) FILTER (WHERE maximum_nights_clean IS NULL) FROM dim_listings
        UNION ALL SELECT 'bedrooms missing (kept NULL, flagged)', count(*) FILTER (WHERE bedrooms_missing) FROM dim_listings
        UNION ALL SELECT 'listings outside review scope (review_count unknown)', count(*) FILTER (WHERE NOT in_review_scope) FROM dim_listings
        UNION ALL SELECT 'exact duplicate review rows removed (listing_id, review_id)', (SELECT count(*) FROM raw_reviews) - (SELECT count(*) FROM stg_reviews)
    """).df()
    audit.to_csv(ROOT / "outputs/cleaning_audit.csv", index=False, encoding="utf-8-sig")

    if not a.skip_validation:
        print("[6/6] independent validation (pandas) ...")
        import validate
        validate.run(con, a.listings, a.reviews, ROOT / "outputs/validation_results.csv")
    con.close()
    print(f"done in {time.time() - t0:.0f}s")


if __name__ == "__main__":
    sys.path.insert(0, str(ROOT / "scripts"))
    main()
