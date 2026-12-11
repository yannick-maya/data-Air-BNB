# Common Tasks 1 and 3 - Business understanding and success criteria (Track A: Data Analytics)

## Task 1 - The business problem
**Challenge.** Short-term rental markets differ strongly from one city to the next. Stakeholders need a trustworthy, interactive view of how Airbnb listings are distributed across 10 cities, how advertised prices vary, what listing characteristics go with higher prices, how hosts behave and how review activity looks. Counting listings or comparing raw prices is not enough: prices are in 10 different local currencies, many fields are incomplete and one of the two input files is partial.

**Why it matters.** Property owners, investors, tourism bodies and platform analysts use this kind of view to judge which markets are crowded, which property/room formats dominate, how a listing is priced relative to comparable listings and where data are too weak to support a decision.

**Intended users.** Market/property analysts and managers who are not data engineers; they need filters, clear currency labelling and visible data-quality warnings.

**Decisions it can support**
- Which cities / neighbourhoods / room formats to benchmark or monitor first.
- How to price a listing relative to a comparable set (same city, room type, capacity).
- Whether the host landscape is dominated by individuals or multi-listing operators.
- Which data to acquire before taking higher-stakes decisions.

**Limits of the evidence (stated up front)**
- Prices are *advertised* nightly prices in local currency. They are not revenue, profit, occupancy or bookings.
- Review records measure *review activity*, not satisfaction. There is no review text.
- Listing-level ratings come from Listings.csv and are saturated and missing for 32.7% of listings.
- The Reviews file is complete (5,373,143 records, 10 cities, 2008-11-16 to 2021-03-01); 2021 covers only three months. An earlier Paris-only export truncated at the Excel row limit was discarded (see `data_quality_assessment.md`).
- Findings are statistical associations, never causal explanations.

## Task 3 - Success criteria (measurable, tied to the Data Analytics track)
| # | Criterion | How it is measured | Target | Evidence |
|---|---|---|---|---|
| S1 | KPI accuracy | Independent recomputation of key figures in pandas vs the DuckDB model, then vs Power BI cards | 100% of checks match (77 pipeline checks, plus the Power BI test list) | `outputs/validation_results.csv`, `docs/validation_evidence.md` |
| S2 | Count reconciliation | Sum of listings by city = 279,712; sum of monthly review counts = total review records; listing-level review counts sum to the same total | Difference = 0 | Validation V01 to V07 |
| S3 | Filters behave | Totals and shares change correctly under city / room type / property filters; price visuals never aggregate across currencies | 10 of 10 filter tests pass | `docs/validation_evidence.md` section 3 |
| S4 | Data-quality transparency | Every known issue is detected, quantified and has a documented treatment; every limitation is visible in the dashboard | 100% of the issues of the brief covered (currency, missing values, duplicate review_id, no occupancy/revenue) | `data_quality_assessment.md`, `decisions_log.md`, dashboard text boxes |
| S5 | Reproducibility | A reviewer can rebuild all tables with one command from the raw CSVs | `python run_pipeline.py` runs without manual steps in under 2 minutes | `README.md` |
| S6 | Insight quality | At least 5 findings and 3 recommendations, each with evidence, action and an evaluation method | 6+ findings, 4 recommendations | `executive_summary.md` |
