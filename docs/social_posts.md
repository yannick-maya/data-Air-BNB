# Professional posts

## LinkedIn

**Final post (copy-paste):**

Week 1 of the @AnalystLab Africa Experience Lab — Airbnb market intelligence on 279,712 listings and 5,373,143 review records across 10 cities.

What I built: a reproducible SQL/DuckDB pipeline, an independent pandas validation (77/77 checks), a star-schema Power BI model, and a 4-page dashboard covering supply, advertised prices, host indicators and review activity.

Three things this project taught me:

1. Validation changes conclusions. The first review file I received was cut at Excel's row limit (1,048,575 rows) and covered Paris only. Rebuilding on the complete file moved every review KPI — and made the cross-city comparison honest.

2. Ten currencies, zero conversions. Instead of adding prices that do not share a unit, I analysed each city in its own currency and used a unitless price index for comparisons. On the dashboard, a price total is deliberately blank until exactly one city is selected.

3. Stating limits is part of the deliverable. Advertised price is not revenue; review activity is not satisfaction; a missing host response rate is not a zero.

Extra check: 14 dashboard filter tests (22 assertions) reconcile the Power BI numbers with the pipeline — 14/14 pass.

Tools: DuckDB, Python, SQL, Power BI, DAX.
Code, documentation and screenshots: https://github.com/yannick-maya/data-Air-BNB

#AnalystLabAfrica #DataAnalytics #PowerBI #SQL #DuckDB #DataQuality

**How to publish:**
1. Type `@AnalystLab` in the post, then select the official *AnalystLab Africa* page from the dropdown (a plain text mention does not notify them).
2. Attach 2-3 images: `screenshots/01_page1_market_overview.png`, `screenshots/02_page2_pricing_all_cities.png`, `screenshots/04_page4_review_activity.png`.
3. Put the link in the post body, not only in the first comment (the brief asks for the link).
4. Post on a weekday morning (09:00-11:00 local), then reply to comments within the first hour.

## X (Twitter)
Week 1 @analystlabafric: Airbnb market intelligence on 279K listings and 5.37M reviews across 10 cities. DuckDB + SQL + Power BI. Biggest lesson: validate before you visualise - my first review file was cut at Excel's row limit and covered one city. Rebuilt on the complete file. Prices analysed per currency, never mixed. https://github.com/yannick-maya/data-Air-BNB #AnalystLabAfrica
