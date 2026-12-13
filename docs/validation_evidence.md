# Validation evidence

## 1. Method
Three independent layers:
1. **Source vs model** - `scripts/validate.py` recomputes 77 figures directly from the raw CSVs with **pandas** (different engine and different parsing path from the DuckDB SQL) and compares them with the DuckDB model that feeds Power BI. Result: **77 MATCH / 0 MISMATCH** (table in section 2, file `outputs/validation_results.csv`).
2. **Model vs dashboard** - the Power BI visuals are compared with the same figures (sections 2 and 3). The `power_bi_value` column is left empty on purpose: fill it from your dashboard, then tick the test.
3. **Internal reconciliation** - totals that must agree by construction (listings by city = total; monthly review facts = total review records = sum of listing-level review counts = rows of the Reviews file after exact-duplicate removal). Two consecutive pipeline runs produce byte-identical KPI and Power BI tables (SHA-256 comparison), so the figures are reproducible.

## 2. Reconciliation results (pipeline)

| metric | duckdb_model_value | pandas_independent_value | difference | status | power_bi_value |
|---|---|---|---|---|---|
| V01 Total listings | 279712.0 | 279712.0 | 0.0 | MATCH |  |
| V02 Distinct listing_id | 279712.0 | 279712.0 | 0.0 | MATCH |  |
| V03 Number of cities | 10.0 | 10.0 | 0.0 | MATCH |  |
| V04 Listings in Paris | 64690.0 | 64690.0 | 0.0 | MATCH |  |
| V04 Listings in New York | 37012.0 | 37012.0 | 0.0 | MATCH |  |
| V04 Listings in Sydney | 33630.0 | 33630.0 | 0.0 | MATCH |  |
| V04 Listings in Rome | 27647.0 | 27647.0 | 0.0 | MATCH |  |
| V04 Listings in Rio de Janeiro | 26615.0 | 26615.0 | 0.0 | MATCH |  |
| V04 Listings in Istanbul | 24519.0 | 24519.0 | 0.0 | MATCH |  |
| V04 Listings in Mexico City | 20065.0 | 20065.0 | 0.0 | MATCH |  |
| V04 Listings in Bangkok | 19361.0 | 19361.0 | 0.0 | MATCH |  |
| V04 Listings in Cape Town | 19086.0 | 19086.0 | 0.0 | MATCH |  |
| V04 Listings in Hong Kong | 7087.0 | 7087.0 | 0.0 | MATCH |  |
| V05 Total review records (after exact-duplicate removal) | 5373143.0 | 5373143.0 | 0.0 | MATCH |  |
| V06 Listings with >= 1 review record | 193556.0 | 193556.0 | 0.0 | MATCH |  |
| V07 Sum of listing-level review_count = total review records | 5373143.0 | 5373143.0 | 0.0 | MATCH |  |
| V08 Distinct review_id values appearing more than once | 160.0 | 160.0 | 0.0 | MATCH |  |
| V09 Orphan reviews (listing_id not in Listings) | 0.0 | 0.0 | 0.0 | MATCH |  |
| V10 Listings with valid price (> 0) | 279599.0 | 279599.0 | 0.0 | MATCH |  |
| V11 Median price Bangkok (local currency) | 1100.0 | 1100.0 | 0.0 | MATCH |  |
| V11 Median price Cape Town (local currency) | 1069.0 | 1069.0 | 0.0 | MATCH |  |
| V11 Median price Hong Kong (local currency) | 386.0 | 386.0 | 0.0 | MATCH |  |
| V11 Median price Istanbul (local currency) | 252.0 | 252.0 | 0.0 | MATCH |  |
| V11 Median price Mexico City (local currency) | 664.0 | 664.0 | 0.0 | MATCH |  |
| V11 Median price New York (local currency) | 99.0 | 99.0 | 0.0 | MATCH |  |
| V11 Median price Paris (local currency) | 80.0 | 80.0 | 0.0 | MATCH |  |
| V11 Median price Rio de Janeiro (local currency) | 280.0 | 280.0 | 0.0 | MATCH |  |
| V11 Median price Rome (local currency) | 65.0 | 65.0 | 0.0 | MATCH |  |
| V11 Median price Sydney (local currency) | 120.0 | 120.0 | 0.0 | MATCH |  |
| V12 Mean price Bangkok (local currency) | 2078.385382231405 | 2078.385382231405 | 0.0 | MATCH |  |
| V12 Mean price Cape Town (local currency) | 2405.1203499947605 | 2405.1203499947605 | 0.0 | MATCH |  |
| V12 Mean price Hong Kong (local currency) | 746.1698885282913 | 746.1698885282913 | 0.0 | MATCH |  |
| V12 Mean price Istanbul (local currency) | 532.6008891789371 | 532.6008891789371 | 0.0 | MATCH |  |
| V12 Mean price Mexico City (local currency) | 1149.654103101007 | 1149.654103101007 | 0.0 | MATCH |  |
| V12 Mean price New York (local currency) | 142.95038394981614 | 142.95038394981614 | 0.0 | MATCH |  |
| V12 Mean price Paris (local currency) | 113.20494213034598 | 113.20494213034598 | 0.0 | MATCH |  |
| V12 Mean price Rio de Janeiro (local currency) | 742.7846136500301 | 742.7846136500301 | 0.0 | MATCH |  |
| V12 Mean price Rome (local currency) | 105.13045837704858 | 105.13045837704858 | 0.0 | MATCH |  |
| V12 Mean price Sydney (local currency) | 222.01344038061254 | 222.01344038061254 | 0.0 | MATCH |  |
| V13 Avg host response rate Bangkok | 0.8509964918934354 | 0.8509964918934293 | 6.106226635438361e-15 | MATCH |  |
| V14 Avg host acceptance rate Bangkok | 0.9051718213058381 | 0.9051718213058418 | -3.774758283725532e-15 | MATCH |  |
| V13 Avg host response rate Cape Town | 0.9076195899772151 | 0.9076195899772209 | -5.773159728050814e-15 | MATCH |  |
| V14 Avg host acceptance rate Cape Town | 0.7969540270595716 | 0.7969540270595734 | -1.7763568394002505e-15 | MATCH |  |
| V13 Avg host response rate Hong Kong | 0.8332991078942958 | 0.833299107894294 | 1.887379141862766e-15 | MATCH |  |
| V14 Avg host acceptance rate Hong Kong | 0.8008270120259027 | 0.8008270120259018 | 8.881784197001252e-16 | MATCH |  |
| V13 Avg host response rate Istanbul | 0.8299462501580834 | 0.8299462501580878 | -4.3298697960381105e-15 | MATCH |  |
| V14 Avg host acceptance rate Istanbul | 0.8523266095606422 | 0.852326609560652 | -9.769962616701378e-15 | MATCH |  |
| V13 Avg host response rate Mexico City | 0.8934667035857636 | 0.8934667035857677 | -4.107825191113079e-15 | MATCH |  |
| V14 Avg host acceptance rate Mexico City | 0.8888987191337504 | 0.8888987191337646 | -1.4210854715202004e-14 | MATCH |  |
| V13 Avg host response rate New York | 0.8852558767900567 | 0.8852558767900567 | 0.0 | MATCH |  |
| V14 Avg host acceptance rate New York | 0.8047124536395555 | 0.804712453639573 | -1.7541523789077473e-14 | MATCH |  |
| V13 Avg host response rate Paris | 0.8591497472800451 | 0.8591497472800479 | -2.7755575615628914e-15 | MATCH |  |
| V14 Avg host acceptance rate Paris | 0.8066837933519023 | 0.8066837933519221 | -1.9761969838327786e-14 | MATCH |  |
| V13 Avg host response rate Rio de Janeiro | 0.8348180009677888 | 0.8348180009677939 | -5.10702591327572e-15 | MATCH |  |
| V14 Avg host acceptance rate Rio de Janeiro | 0.7568050837530675 | 0.7568050837530749 | -7.327471962526033e-15 | MATCH |  |
| V13 Avg host response rate Rome | 0.8747977839335146 | 0.874797783933518 | -3.4416913763379853e-15 | MATCH |  |
| V14 Avg host acceptance rate Rome | 0.8994112527517417 | 0.8994112527517535 | -1.176836406102666e-14 | MATCH |  |
| V13 Avg host response rate Sydney | 0.8788421757571255 | 0.8788421757571248 | 7.771561172376096e-16 | MATCH |  |
| V14 Avg host acceptance rate Sydney | 0.7855297074365137 | 0.7855297074365254 | -1.1657341758564144e-14 | MATCH |  |
| V15 Distinct hosts | 182024.0 | 182024.0 | 0.0 | MATCH |  |
| V16 Superhost listings (host_is_superhost = t) | 50253.0 | 50253.0 | 0.0 | MATCH |  |
| V17 Listings with an overall rating | 188307.0 | 188307.0 | 0.0 | MATCH |  |
| V18 Average overall rating (all cities) | 93.40519470864068 | 93.40519470864068 | 0.0 | MATCH |  |
| V19 Review records in 2008 | 2.0 | 2.0 | 0.0 | MATCH |  |
| V19 Review records in 2009 | 115.0 | 115.0 | 0.0 | MATCH |  |
| V19 Review records in 2010 | 1236.0 | 1236.0 | 0.0 | MATCH |  |
| V19 Review records in 2011 | 6253.0 | 6253.0 | 0.0 | MATCH |  |
| V19 Review records in 2012 | 19922.0 | 19922.0 | 0.0 | MATCH |  |
| V19 Review records in 2013 | 50522.0 | 50522.0 | 0.0 | MATCH |  |
| V19 Review records in 2014 | 122132.0 | 122132.0 | 0.0 | MATCH |  |
| V19 Review records in 2015 | 280332.0 | 280332.0 | 0.0 | MATCH |  |
| V19 Review records in 2016 | 501754.0 | 501754.0 | 0.0 | MATCH |  |
| V19 Review records in 2017 | 777200.0 | 777200.0 | 0.0 | MATCH |  |
| V19 Review records in 2018 | 1142496.0 | 1142496.0 | 0.0 | MATCH |  |
| V19 Review records in 2019 | 1633546.0 | 1633546.0 | 0.0 | MATCH |  |
| V19 Review records in 2020 | 755324.0 | 755324.0 | 0.0 | MATCH |  |
| V19 Review records in 2021 | 82309.0 | 82309.0 | 0.0 | MATCH |  |

Discrepancies investigated: none in this run. The earlier review-scope logic (`in_review_scope`) is kept as a guard so that a partial Reviews file is still handled correctly (decision D-13).

## 3. Power BI filter tests (executed in the .pbix)
Method: `powerbi/validation_tests.dax` runs 22 numeric assertions covering T1-T14 in one DAX query, with every filter applied on `dim_city` (so the `dim_city -> dim_listings` relationship is exercised) or on the fact/review table. Each row returns an `Expected` value, the `Observed` value computed by the model and a boolean `Pass`.
Evidence: `screenshots/06_validation_filter_test_dax.png` (all rows `Pass = true`). T13 was additionally confirmed visually on page 1 with City = Sydney (the donut shows Entire place = 60.5%).

| # | Action in the dashboard | Expected result | Observed | Pass |
|---|---|---|---|---|
| T1 | No filter, Page 1 | Total Listings **279,712**; Cities **10**; Hosts **182,024** | 279,712 / 10 / 182,024 | PASS |
| T2 | Sum of the "listings by city" bars | 279,712 (equals T1) | 279,712 | PASS |
| T3 | City = **Paris** | Listings **64,690**; Median Price **80 EUR**; Mean Price **113.2** EUR | 64,690 / 80 / 113.2 | PASS |
| T4 | City = Paris + Room type = **Private room** | Listings **7,492**; Median Price **53** | 7,492 / 53 | PASS |
| T5 | City = **New York** | Median Price **99 USD**; Entire place listings **19,397** | 99 / 19,397 | PASS |
| T6 | No city selected, Page 2 | `Median Price (local)` is **blank** at total level and the note says "select ONE city" (currency guard works) | blank at total level (flag = 1) | PASS |
| T7 | Property type = Entire apartment | Total Listings **138,989** | 138,989 | PASS |
| T8 | Page 4, no filter | Total Review Records **5,373,143**; Listings with Reviews **193,556** | 5,373,143 / 193,556 | PASS |
| T9 | Page 4, City = **Rome** | Total Review Records **1,113,360**; Listings with Reviews **21,205**; Avg Rating **93.52** | 1,113,360 / 21,205 / 93.52 | PASS |
| T10 | Page 4, year = 2018 | Total Review Records **1,142,496** | 1,142,496 | PASS |
| T11 | Page 3, City = Mexico City | Superhost % **31.87%** | 31.87% | PASS |
| T12 | Page 3, City = Hong Kong | Avg Host Response Rate **83.33%** | 83.33% | PASS |
| T13 | City = Sydney, Page 1 | Entire place share **60.54%** | 60.54% | PASS |
| T14 | Accommodates band = 4 and City = Paris | Listings **15,803** | 15,803 | PASS |

Result: 14/14 tests pass (22/22 assertions true).

Two measures needed a correction during the build, both documented in the Git history: `Superhost %` and `Identity Verified %` originally used `COUNT()` on a Boolean column, which DAX rejects ("The function COUNT cannot work with values of type Boolean"); they now use `COUNTROWS ( FILTER ( ... , NOT ISBLANK ( ... ) ) )`. This is why the denominator is "listings with a known flag", consistent with the KPI definition sheet. A bare-query `ALLSELECTED` artefact on T13 was replaced by an explicit `ALL ( dim_listings[room_type] )` denominator in the test query; the visual behaves as expected.

If a value differs: check (a) relationship directions, (b) that `dim_listings` loaded 279,712 rows, (c) that a slicer is not active on another page (sync slicers), (d) numeric types in Power Query, then document the cause here.

## 4. Known limitations that affect interpretation
- Reviews: the complete file (5,373,143 records, 10 cities, 2008-11-16 to 2021-03-01) is used; 2021 covers only three months.
- Currencies: assumed per city, no conversion; raw prices never combined across cities.
- Missing host indicators and ratings: averages describe only reported values; coverage is displayed.
- Advertised prices are not revenue; review records are not satisfaction; no occupancy information exists.
