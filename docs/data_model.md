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
               bool in_review_file
               int review_rows }
    dim_listings { bigint listing_id PK
                   text city FK
                   text host_key "pseudonymised"
                   text room_type
                   text property_type
                   double price_clean "local currency"
                   double price_ratio_to_city_median "unitless"
                   int review_count "NULL = unknown" }
    fact_reviews_monthly { bigint listing_id FK
                           date review_month FK
                           int review_count }
    dim_calendar { date review_month PK
                   int year
                   text year_month }
```

| Table | Grain | Rows (final build) | Purpose |
|---|---|---|---|
| `dim_listings` | 1 row per listing | 279,712 | All listing, host, price and score attributes + cleaned flags |
| `fact_reviews_monthly` | listing x month | 2,123,729 | Pre-aggregated review activity (replaces 5,373,143 raw rows) |
| `dim_calendar` | month | 149 | Time axis for review activity (2008-11 to 2021-03) |
| `dim_city` | city | 10 | Country, **assumed** currency, review coverage and review rows |

**Why this design**
- Aggregating reviews to listing x month in DuckDB keeps Power BI fast and still allows every slicer (city, room type, ...) to filter review activity through `dim_listings`.
- Single-direction one-to-many relationships avoid ambiguity and double counting.
- `review_count` is a true count with the complete Reviews file. It would be NULL (unknown) outside the review scope if a partial file were supplied, so missing data is never mistaken for "no reviews".
- Raw tables stay in `airbnb.duckdb` (layer `raw_*`), cleaned layer is `stg_*` then the star schema: raw is never altered.

**Privacy by design**: `host_key` is a deterministic 12-character MD5 pseudonym used only to count hosts; `reviewer_id` is dropped; listing names and host locations are not exported; coordinates are rounded to 5 decimals. Because `host_id` is a small integer space, a public release should replace the MD5 with a salted HMAC (or drop the key from exported tables), and can coarsen coordinates to 3 decimals.
