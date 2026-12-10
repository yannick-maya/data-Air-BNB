// =====================================================================================
// Power Query (M) - load the 4 processed tables into Power BI Desktop
// How to use:
//   1. Home > Transform data > Manage Parameters > New: name = DataFolder, type = Text,
//      value = full path of the folder data/processed  (example: C:\Users\you\airbnb-market-intelligence\data\processed)
//   2. For each table below: Home > New Source > Blank Query > Advanced Editor > paste > rename the query to the table name.
//   3. Close & Apply.
// =====================================================================================

// ---------------- dim_listings ----------------
let
    Source = Csv.Document(File.Contents(DataFolder & "\dim_listings.csv"),
                [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {
        {"listing_id", Int64.Type}, {"host_key", type text}, {"host_since_date", type date}, {"host_since_year", Int64.Type},
        {"host_response_time", type text}, {"host_response_rate", type number}, {"host_acceptance_rate", type number},
        {"host_is_superhost", type logical}, {"host_total_listings_count", Int64.Type}, {"host_listings_in_dataset", Int64.Type},
        {"host_is_multi_listing", type logical}, {"host_has_profile_pic", type logical}, {"host_identity_verified", type logical},
        {"neighbourhood", type text}, {"district", type text}, {"city", type text}, {"country", type text}, {"currency_code", type text},
        {"latitude", type number}, {"longitude", type number}, {"property_type", type text}, {"property_type_group", type text},
        {"room_type", type text}, {"accommodates", Int64.Type}, {"accommodates_band", type text}, {"bedrooms", type number},
        {"bedrooms_missing", type logical}, {"amenity_count", Int64.Type},
        {"has_wifi", type logical}, {"has_kitchen", type logical}, {"has_air_conditioning", type logical}, {"has_washer", type logical},
        {"has_workspace", type logical}, {"has_elevator", type logical}, {"has_free_parking", type logical}, {"has_pool", type logical},
        {"price_local", type number}, {"price_valid", type logical}, {"price_clean", type number}, {"price_extreme", type logical},
        {"price_ratio_to_city_median", type number}, {"price_quartile_in_city", type text},
        {"minimum_nights", Int64.Type}, {"minimum_nights_clean", Int64.Type}, {"maximum_nights", Int64.Type}, {"maximum_nights_clean", Int64.Type},
        {"instant_bookable", type logical},
        {"review_scores_rating", type number}, {"review_scores_accuracy", type number}, {"review_scores_cleanliness", type number},
        {"review_scores_checkin", type number}, {"review_scores_communication", type number}, {"review_scores_location", type number},
        {"review_scores_value", type number}, {"has_review_score", type logical},
        {"review_count_extract", Int64.Type}, {"first_review_date", type date}, {"last_review_date", type date}, {"in_review_scope", type logical}
    }, "en-US")
in
    Typed

// ---------------- fact_reviews_monthly ----------------
let
    Source = Csv.Document(File.Contents(DataFolder & "\fact_reviews_monthly.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {{"listing_id", Int64.Type}, {"review_month", type date}, {"review_count", Int64.Type}}, "en-US")
in
    Typed

// ---------------- dim_calendar ----------------
let
    Source = Csv.Document(File.Contents(DataFolder & "\dim_calendar.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {{"review_month", type date}, {"year", Int64.Type}, {"month_number", Int64.Type},
                {"month_name", type text}, {"quarter", type text}, {"year_month", type text}}, "en-US")
in
    Typed

// ---------------- dim_city ----------------
let
    Source = Csv.Document(File.Contents(DataFolder & "\dim_city.csv"), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted, {{"city", type text}, {"country", type text}, {"currency_code", type text},
                {"listing_count", Int64.Type}, {"in_review_extract", type logical}, {"review_rows_in_extract", Int64.Type}}, "en-US")
in
    Typed
