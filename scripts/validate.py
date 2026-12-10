"""
validate.py - INDEPENDENT recomputation of key figures with pandas (a different engine and different parsing
path from the DuckDB SQL) and comparison with the values stored in the DuckDB model.
The 'power_bi_value' column is left empty on purpose: fill it in from your dashboard cards/tables and compare.
"""
import pandas as pd
import numpy as np


def run(con, listings_csv, reviews_csv, out_csv):
    L = pd.read_csv(listings_csv, encoding="utf-8-sig", dtype={"listing_id": "int64"}, low_memory=False)
    R = pd.read_csv(reviews_csv, encoding="utf-8-sig", usecols=["listing_id", "review_id", "date"])
    # Support both the original m/d/Y export and the ISO (YYYY-MM-DD) export.
    dates = pd.to_datetime(R["date"], format="%Y-%m-%d", errors="coerce")
    missing = dates.isna()
    if missing.any():
        dates[missing] = pd.to_datetime(R.loc[missing, "date"], format="%m/%d/%Y", errors="coerce")
    R["month"] = dates.dt.to_period("M").dt.to_timestamp()

    rows = []

    def add(metric, sql_value, pandas_value, tol=0.0, note=""):
        diff = None if sql_value is None or pandas_value is None else float(sql_value) - float(pandas_value)
        ok = diff is not None and abs(diff) <= tol
        rows.append(dict(metric=metric, duckdb_model_value=sql_value, pandas_independent_value=pandas_value,
                         difference=diff, status="MATCH" if ok else "MISMATCH", power_bi_value="", note=note))

    q = lambda s: con.execute(s).fetchone()[0]

    # --- counts
    add("V01 Total listings", q("SELECT count(*) FROM dim_listings"), len(L))
    add("V02 Distinct listing_id", q("SELECT count(DISTINCT listing_id) FROM dim_listings"), L["listing_id"].nunique())
    add("V03 Number of cities", q("SELECT count(DISTINCT city) FROM dim_listings"), L["city"].nunique())
    by_city = L["city"].value_counts()
    for city, n in by_city.items():
        add(f"V04 Listings in {city}", q(f"SELECT count(*) FROM dim_listings WHERE city = '{city}'"), int(n))
    add("V05 Total review records (after exact-duplicate removal)", q("SELECT sum(review_count) FROM fact_reviews_monthly"),
        len(R.drop_duplicates(["listing_id", "review_id"])))
    add("V06 Listings with >= 1 review record", q("SELECT count(DISTINCT listing_id) FROM fact_reviews_monthly"), R["listing_id"].nunique())
    add("V07 Sum of listing-level review_count = total review records",
        q("SELECT sum(review_count) FROM dim_listings"), len(R.drop_duplicates(["listing_id", "review_id"])))
    add("V08 Distinct review_id values appearing more than once", q("SELECT count(*) FROM (SELECT review_id FROM raw_reviews GROUP BY 1 HAVING count(*)>1)"),
        int((R["review_id"].value_counts() > 1).sum()), note="Matches the brief (160); duplicates handled, never deleted automatically (D-05)")
    add("V09 Orphan reviews (listing_id not in Listings)", q("SELECT count(*) FROM raw_reviews r LEFT JOIN raw_listings l USING(listing_id) WHERE l.listing_id IS NULL"),
        int((~R["listing_id"].isin(L["listing_id"])).sum()))

    # --- prices (local currency, within city)
    L["price_num"] = pd.to_numeric(L["price"], errors="coerce")
    valid = L[L["price_num"] > 0]
    add("V10 Listings with valid price (> 0)", q("SELECT count(price_clean) FROM dim_listings"), len(valid))
    med = valid.groupby("city")["price_num"].median()
    for city, m in med.items():
        add(f"V11 Median price {city} (local currency)", q(f"SELECT quantile_cont(price_clean,0.5) FROM dim_listings WHERE city='{city}'"), float(m), tol=1e-6)
    mean = valid.groupby("city")["price_num"].mean()
    for city, m in mean.items():
        add(f"V12 Mean price {city} (local currency)", q(f"SELECT avg(price_clean) FROM dim_listings WHERE city='{city}'"), float(m), tol=1e-6)

    # --- host indicators
    L["rr"] = pd.to_numeric(L["host_response_rate"], errors="coerce")
    L["ar"] = pd.to_numeric(L["host_acceptance_rate"], errors="coerce")
    for city, g in L.groupby("city"):
        add(f"V13 Avg host response rate {city}", q(f"SELECT avg(host_response_rate) FROM dim_listings WHERE city='{city}'"), float(g["rr"].mean()), tol=1e-9)
        add(f"V14 Avg host acceptance rate {city}", q(f"SELECT avg(host_acceptance_rate) FROM dim_listings WHERE city='{city}'"), float(g["ar"].mean()), tol=1e-9)
    add("V15 Distinct hosts", q("SELECT count(DISTINCT host_key) FROM dim_listings"), L["host_id"].nunique())
    add("V16 Superhost listings (host_is_superhost = t)", q("SELECT count(*) FROM dim_listings WHERE host_is_superhost"), int((L["host_is_superhost"] == "t").sum()))

    # --- scores
    L["rs"] = pd.to_numeric(L["review_scores_rating"], errors="coerce")
    add("V17 Listings with an overall rating", q("SELECT count(review_scores_rating) FROM dim_listings"), int(L["rs"].notna().sum()))
    add("V18 Average overall rating (all cities)", q("SELECT avg(review_scores_rating) FROM dim_listings"), float(L["rs"].mean()), tol=1e-9)

    # --- reviews over time
    for yr, n in R.drop_duplicates(["listing_id", "review_id"]).groupby(R["month"].dt.year).size().items():
        add(f"V19 Review records in {yr}", q(f"SELECT sum(review_count) FROM fact_reviews_monthly WHERE year(review_month) = {yr}"), int(n))

    out = pd.DataFrame(rows)
    out.to_csv(out_csv, index=False, encoding="utf-8-sig")
    bad = (out["status"] != "MATCH").sum()
    print(f"      validation: {len(out)} checks, {len(out) - bad} MATCH, {bad} MISMATCH -> {out_csv}")
    return out
