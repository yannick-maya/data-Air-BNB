# Data model (star schema)

```mermaid
erDiagram
    dim_city ||--o{ dim_listings : "city"
    dim_listings ||--o{ fact_reviews_monthly : "listing_id"
    dim_calendar ||--o{ fact_reviews_monthly : "review_month"
    dim_city { text city PK
               text country
               text currency_code
               int listing_count
               bool in_review_extract }
    dim_listings { bigint listing_id PK
                   text city FK
                   text host_key "pseudonymised"
                   text room_type
                   text property_type
                   double price_clean "local currency"
                   double price_ratio_to_city_median "unitless"
                   int review_count_extract "NULL = unknown" }
    fact_reviews_monthly { bigint listing_id FK
                           date review_month FK
                           int review_count }
    dim_calendar { date review_month PK
                   int year
                   text year_month }
```

| Table | Grain | Rows (current extract) | Purpose |
|---|---|---|---|
| `dim_listings` | 1 row per listing | 279,712 | All listing, host, price and score attributes + cleaned flags |
| `fact_reviews_monthly` | listing x month | 437,041 | Pre-aggregated review activity (replaces 1,048,575 raw rows; 5.4M in the full file) |
| `dim_calendar` | month | 141 | Time axis for review activity |
| `dim_city` | city | 10 | Country, **assumed** currency, review coverage flag |

**Why this design**
- Aggregating reviews to listing x month in DuckDB keeps Power BI fast and still allows every slicer (city, room type, ...) to filter review activity through `dim_listings`.
- Single-direction one-to-many relationships avoid ambiguity and double counting.
- `review_count_extract` is NULL (unknown) outside the review scope instead of 0, so nobody mistakes missing data for "no reviews".
- Raw tables stay in `airbnb.duckdb` (layer `raw_*`), cleaned layer is `stg_*` then the star schema: raw is never altered.

**Privacy by design**: `host_key` is an md5-based pseudonym (12 characters) used only to count hosts; `reviewer_id` is dropped; listing names and host locations are not exported; coordinates are rounded to 5 decimals (and Airbnb already obfuscates them).
