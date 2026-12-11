# Recorded presentation script (target 8 min, limit 5-10 min)

| Time | Slide / screen | What to say |
|---|---|---|
| 0:00-0:40 | Title + context | Who you are, the AnalystLab Africa Experience Lab, Track A Data Analytics. The business problem: help stakeholders understand listing distribution, advertised prices, hosts and review activity across 10 cities. |
| 0:40-1:30 | Data and the first discovery | 279,712 listings, 33 columns; 5,373,143 review records across the same 10 cities. "The first Reviews file I received had exactly 1,048,575 rows - the Excel row limit - and covered Paris only. I obtained the complete file, checked the row count, the 160 repeated review ids and the 10-city coverage, and rebuilt every review KPI on it." Show checks C03, C07 and C13. |
| 1:30-2:30 | Method | DuckDB + SQL + Python (no Excel), raw layer untouched, 28 quality checks, star schema, pre-aggregated reviews, pseudonymised hosts. Show the pipeline and the data model. |
| 2:30-3:30 | Key decisions | Currency: no field, assumed per city, never combined; unitless price index. Price <= 0 flagged, extremes flagged not deleted, no imputation, unknown vs zero reviews. |
| 3:30-6:00 | Dashboard demo | Page 1 distribution; Page 2 pricing (show the blank total and currency banner, then select Paris); Page 3 hosts (coverage next to averages); Page 4 reviews (5.37M records, city comparison, seasonality, rating saturation). Use slicers live. |
| 6:00-7:00 | Validation | 77 pandas checks all match; Power BI filter tests; show 2 or 3 reconciliations. |
| 7:00-8:00 | Findings and recommendations | 3 findings (concentration, capacity vs price, multi-listing hosts) and the 4 recommendations in one sentence each. |
| 8:00-8:40 | Limits and contribution | What the data cannot say (revenue, occupancy, sentiment, causation). Your contribution to the shared platform: validated definitions of listing count, advertised price, review count; say honestly which other tracks used your outputs (only claim integration that really happened). |
| 8:40-9:00 | Close | Next step: convert the validated tables into the Power BI dashboard release. |
