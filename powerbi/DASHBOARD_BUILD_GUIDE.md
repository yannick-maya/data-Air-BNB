# Power BI build guide (Track A) - 4 pages

> The `.pbix` file itself must be built by you in Power BI Desktop (it cannot be generated outside Power BI).
> Everything it needs is prepared: clean tables (`data/processed/`), M queries, DAX measures, theme and this layout.
> Estimated build time: 3 to 4 hours.

## 0. Setup (30 min)
1. Run `python run_pipeline.py` (creates `data/processed/*.csv`).
2. Power BI Desktop > **Transform data > Manage parameters** > new text parameter `DataFolder` = full path of `data/processed`.
3. Paste the 4 queries of `power_query_load.m` (Blank Query > Advanced Editor). Name them exactly: `dim_listings`, `fact_reviews_monthly`, `dim_calendar`, `dim_city`. Close & Apply.
4. **View > Themes > Browse for themes** > `theme_airbnb.json`.
5. **Model view** - relationships (all *Single* direction, one-to-many, dimension filters fact):

| From (1) | To (many) |
|---|---|
| `dim_city[city]` | `dim_listings[city]` |
| `dim_listings[listing_id]` | `fact_reviews_monthly[listing_id]` |
| `dim_calendar[review_month]` | `fact_reviews_monthly[review_month]` |

6. Column tools: `dim_calendar[year_month]` > *Sort by column* `review_month`; `dim_listings[accommodates_band]` > sort by `accommodates`; hide technical columns (`host_key`, `latitude`/`longitude` stay visible for maps only).
7. Create the `_Measures` table and paste every measure of `measures.dax`. Format: rates/shares as %, prices with 0 decimals, scores with 1 decimal.
8. **Privacy**: do not add `host_key` to any visual (it is only used for counting). `reviewer_id` and listing names are not in the model on purpose.

## 1. Slicers (synced across pages: View > Sync slicers)
City, Room type, Property type group, Accommodates band, Superhost (host_is_superhost), Price quartile in city.
Add a **Reset filters bookmark** button on every page.

## 2. Page 1 - Airbnb Market Overview
| Visual | Fields |
|---|---|
| 3 cards | `[Total Listings]`, `[Cities Represented]`, `[Hosts (pseudonymised)]` |
| Bar chart (sorted desc) | Axis `dim_listings[city]`, Values `[Total Listings]`, data labels + `[Share of Listings %]` in tooltip |
| Donut / 100% bar | Legend `room_type`, Values `[Total Listings]` |
| Bar chart (top 10) | Axis `property_type`, Values `[Total Listings]`, Top N filter = 10 |
| Map (optional) | `latitude`, `longitude`, size `[Total Listings]` (filter to one city for readability) |
| Text box | "Counts of advertised listings. Not occupancy, not bookings." |

## 3. Page 2 - Pricing and Property Analysis
> Banner text box on top: **"Prices are advertised nightly prices in each city's LOCAL currency. Never compare raw amounts across cities."**

| Visual | Fields |
|---|---|
| Card | `[Price Currency Note]` (dynamic) |
| Clustered bar (one bar per city) | Axis `city`, Values `[Median Price (local)]` - labels show `[Currency Label]` in tooltip. Header shows each city in its own currency, totals are blank by design |
| Table | `city`, `currency_code`, `[Listings with Valid Price]`, `[P25 Price (local)]`, `[Median Price (local)]`, `[Mean Price (local)]`, `[P75 Price (local)]`, `[Mean-to-Median Ratio (skew)]` |
| Box / column by room type | Axis `room_type`, Values `[Median Price (local)]` (works once ONE city is selected; otherwise blank, which is intended) |
| Line chart (comparable across cities) | Axis `accommodates_band`, Legend `city`, Values `[Price Index vs City Median]` - unitless, this is the ONLY visual that compares cities on price |
| Column chart | Axis `bedrooms` (or band), Values `[Median Price (local)]` (single city) |
| Scatter | X `[Avg Guests Accommodated]`, Y `[Price Index vs City Median]`, Details `city` |
| Card x3 | `[Listings with Invalid Price (<= 0)]`, `[Extreme Price Listings]`, `[Bedrooms Missing %]` (data-quality context) |

## 4. Page 3 - Host Performance Analysis
| Visual | Fields |
|---|---|
| Cards | `[Listings per Host (in dataset)]`, `[Multi-listing Host Listings %]`, `[Superhost %]` |
| Bar | `city` x `[Listings per Host (in dataset)]` |
| Table / matrix | `city`, `[Avg Host Response Rate]`, `[Response Rate Coverage %]`, `[Avg Host Acceptance Rate]`, `[Acceptance Rate Coverage %]`, `[Superhost %]`, `[Identity Verified %]`, `[Instant Bookable %]` |
| Stacked 100% bar | Axis `city`, Legend `host_response_time` (include blanks: "(Blank)" = not reported) |
| Column | `host_since_year` x `[Total Listings]` (host tenure of current listings) |
| Text box | "Response/acceptance indicators are missing for ~40-46% of listings. Averages describe only listings where the host reported them." |

## 5. Page 4 - Review Activity and Listing Scores
| Visual | Fields |
|---|---|
| Cards | `[Total Review Records]` (5,373,143), `[Listings with Reviews]` (193,556), `[Avg Reviews per Reviewed Listing]` (27.8), `[Cities with Review Records]` (10) |
| Line chart | Axis `dim_calendar[year_month]`, Values `[Total Review Records]`; annotate that 2021 covers three months only |
| Column | Axis `dim_calendar[month_name]` (sorted by `month_number`), Values `[Total Review Records]`, filter `year` 2015-2019 (complete years before COVID-19) |
| Bar (Top 10) | Axis `listing_id`, Values `[Total Review Records]` (Top N = 10) |
| Bar | Axis `city`, Values `[Avg Overall Rating (0-100)]`, plus `[Rating Coverage %]` in tooltip - all 10 cities (ratings live in Listings) |
| Bar | Axis `property_type_group`, Values `[Avg Overall Rating (0-100)]` |
| Scatter | X `dim_listings[review_count]`, Y `dim_listings[review_scores_rating]`, Details `listing_id` (log axis X) |
| Text box | "Review records show activity, not satisfaction. 'Rating' is the listing-level aggregate from Listings.csv. 2021 covers three months only." |

## 6. Quality checklist before screenshots
- [ ] Every page has a title, a data-limitation text box and the synced slicers.
- [ ] No visual sums/averages prices across cities (Median Price (local) is blank at total level).
- [ ] Alt text on every visual (Format > General > Alt text).
- [ ] Colours from the theme only; at most one accent colour per chart.
- [ ] Run the tests in `docs/validation_evidence.md` (section 3) and save the screenshots.
- [ ] Export 4 page screenshots to `screenshots/` (names in `screenshots/README.md`).
- [ ] Save as `powerbi/Airbnb_Market_Intelligence.pbix`.
