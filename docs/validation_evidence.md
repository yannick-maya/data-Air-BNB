# Validation evidence

## 1. Method
Three independent layers:
1. **Source vs model** - `scripts/validate.py` recomputes 76 figures directly from the raw CSVs with **pandas** (different engine and different parsing path from the DuckDB SQL) and compares them with the DuckDB model that feeds Power BI. Result: **76 MATCH / 0 MISMATCH** (table in section 2, file `outputs/validation_results.csv`).
2. **Model vs dashboard** - the Power BI visuals are compared with the same figures (sections 2 and 3). The `power_bi_value` column is left empty on purpose: fill it from your dashboard, then tick the test.
3. **Internal reconciliation** - totals that must agree by construction (listings by city = total; monthly review facts = total review records = sum of listing-level review counts = rows of the Reviews file after exact-duplicate removal).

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
| V05 Total review records (after exact-duplicate removal) | 1048575.0 | 1048575.0 | 0.0 | MATCH |  |
| V06 Listings with >= 1 review record | 32737.0 | 32737.0 | 0.0 | MATCH |  |
| V07 Sum of listing-level review_count_extract = total review records | 1048575.0 | 1048575.0 | 0.0 | MATCH |  |
| V08 Distinct review_id values appearing more than once | 0.0 | 0.0 | 0.0 | MATCH |  |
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
| V12 Mean price Sydney (local currency) | 222.0134403806125 | 222.0134403806125 | 0.0 | MATCH |  |
| V13 Avg host response rate Bangkok | 0.8509964918934274 | 0.8509964918934293 | -1.887379141862766e-15 | MATCH |  |
| V14 Avg host acceptance rate Bangkok | 0.9051718213058226 | 0.9051718213058418 | -1.9206858326015208e-14 | MATCH |  |
| V13 Avg host response rate Cape Town | 0.90761958997722 | 0.9076195899772208 | -8.881784197001252e-16 | MATCH |  |
| V14 Avg host acceptance rate Cape Town | 0.7969540270595604 | 0.7969540270595734 | -1.2989609388114332e-14 | MATCH |  |
| V13 Avg host response rate Hong Kong | 0.8332991078942826 | 0.833299107894294 | -1.1324274851176595e-14 | MATCH |  |
| V14 Avg host acceptance rate Hong Kong | 0.8008270120258812 | 0.8008270120259018 | -2.05391259555654e-14 | MATCH |  |
| V13 Avg host response rate Istanbul | 0.8299462501580753 | 0.8299462501580878 | -1.2434497875801752e-14 | MATCH |  |
| V14 Avg host acceptance rate Istanbul | 0.8523266095606242 | 0.852326609560652 | -2.7755575615628917e-14 | MATCH |  |
| V13 Avg host response rate Mexico City | 0.8934667035857516 | 0.8934667035857677 | -1.609823385706477e-14 | MATCH |  |
| V14 Avg host acceptance rate Mexico City | 0.8888987191337258 | 0.8888987191337646 | -3.8857805861880485e-14 | MATCH |  |
| V13 Avg host response rate New York | 0.8852558767900338 | 0.8852558767900567 | -2.2870594307278225e-14 | MATCH |  |
| V14 Avg host acceptance rate New York | 0.8047124536395369 | 0.804712453639573 | -3.6082248300317594e-14 | MATCH |  |
| V13 Avg host response rate Paris | 0.8591497472800224 | 0.8591497472800479 | -2.55351295663786e-14 | MATCH |  |
| V14 Avg host acceptance rate Paris | 0.8066837933518932 | 0.8066837933519221 | -2.886579864025407e-14 | MATCH |  |
| V13 Avg host response rate Rio de Janeiro | 0.8348180009677714 | 0.8348180009677939 | -2.253752739989068e-14 | MATCH |  |
| V14 Avg host acceptance rate Rio de Janeiro | 0.7568050837530417 | 0.7568050837530749 | -3.319566843629218e-14 | MATCH |  |
| V13 Avg host response rate Rome | 0.8747977839334947 | 0.874797783933518 | -2.3314683517128287e-14 | MATCH |  |
| V14 Avg host acceptance rate Rome | 0.8994112527517283 | 0.8994112527517535 | -2.520206265899105e-14 | MATCH |  |
| V13 Avg host response rate Sydney | 0.8788421757571141 | 0.8788421757571248 | -1.0658141036401504e-14 | MATCH |  |
| V14 Avg host acceptance rate Sydney | 0.785529707436506 | 0.7855297074365254 | -1.9428902930940243e-14 | MATCH |  |
| V15 Distinct hosts | 182024.0 | 182024.0 | 0.0 | MATCH |  |
| V16 Superhost listings (host_is_superhost = t) | 50253.0 | 50253.0 | 0.0 | MATCH |  |
| V17 Listings with an overall rating | 188307.0 | 188307.0 | 0.0 | MATCH |  |
| V18 Average overall rating (all cities) | 93.40519470864068 | 93.40519470864068 | 0.0 | MATCH |  |
| V19 Review records in 2009 | 11.0 | 11.0 | 0.0 | MATCH |  |
| V19 Review records in 2010 | 381.0 | 381.0 | 0.0 | MATCH |  |
| V19 Review records in 2011 | 1501.0 | 1501.0 | 0.0 | MATCH |  |
| V19 Review records in 2012 | 5226.0 | 5226.0 | 0.0 | MATCH |  |
| V19 Review records in 2013 | 13759.0 | 13759.0 | 0.0 | MATCH |  |
| V19 Review records in 2014 | 35313.0 | 35313.0 | 0.0 | MATCH |  |
| V19 Review records in 2015 | 80212.0 | 80212.0 | 0.0 | MATCH |  |
| V19 Review records in 2016 | 122987.0 | 122987.0 | 0.0 | MATCH |  |
| V19 Review records in 2017 | 184775.0 | 184775.0 | 0.0 | MATCH |  |
| V19 Review records in 2018 | 265643.0 | 265643.0 | 0.0 | MATCH |  |
| V19 Review records in 2019 | 263137.0 | 263137.0 | 0.0 | MATCH |  |
| V19 Review records in 2020 | 71225.0 | 71225.0 | 0.0 | MATCH |  |
| V19 Review records in 2021 | 4405.0 | 4405.0 | 0.0 | MATCH |  |

Discrepancies investigated: none in this run. Earlier in the build the review-count logic was reviewed because a listing without records in a truncated extract is *unknown*, not *zero*; this led to the `in_review_scope` rule (decision D-13).

## 3. Power BI filter tests (to run in your .pbix)
Expected values come from the model. Record the observed value and a screenshot for each.

| # | Action in the dashboard | Expected result | Observed | Pass |
|---|---|---|---|---|
| T1 | No filter, Page 1 | Total Listings **279,712**; Cities **10**; Hosts **182,024** | | |
| T2 | Sum of the "listings by city" bars | 279,712 (equals T1) | | |
| T3 | City = **Paris** | Listings **64,690**; Median Price **80 EUR**; Mean Price **113.2** EUR | | |
| T4 | City = Paris + Room type = **Private room** | Listings **7,492**; Median Price **53** | | |
| T5 | City = **New York** | Median Price **99 USD**; Entire place listings **19,397** | | |
| T6 | No city selected, Page 2 | `Median Price (local)` is **blank** at total level and the note says "select ONE city" (currency guard works) | | |
| T7 | Property type = Entire apartment | Total Listings **138,989** | | |
| T8 | Page 4, no filter | Total Review Records **1,048,575**; Listings with Reviews **32,737**; warning card visible | | |
| T9 | Page 4, City = **Rome** | Total Review Records **0 / blank** (Rome is not in the review extract) while the average rating still shows | | |
| T10 | Page 4, year = 2018 | Total Review Records **265,643** | | |
| T11 | Page 3, City = Mexico City | Superhost % **31.87%** | | |
| T12 | Page 3, City = Hong Kong | Avg Host Response Rate **83.33%** | | |
| T13 | City = Sydney, Page 1 | Entire place share **60.54%** | | |
| T14 | Accommodates band = 4 and City = Paris | Listings **15,803** | | |

If a value differs: check (a) relationship directions, (b) that `dim_listings` loaded 279,712 rows, (c) that a slicer is not active on another page (sync slicers), (d) numeric types in Power Query, then document the cause here.

## 4. Known limitations that affect interpretation
- Reviews: truncated, Paris only; trend after 2018 unreliable (data-quality assessment, section 3).
- Currencies: assumed per city, no conversion; raw prices never combined across cities.
- Missing host indicators and ratings: averages describe only reported values; coverage is displayed.
- Advertised prices are not revenue; review records are not satisfaction; no occupancy information exists.
