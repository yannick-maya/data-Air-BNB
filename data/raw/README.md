# data/raw

Place the ORIGINAL files here (never edit them):
- `Listings.csv` - 279,712 rows, 33 columns, UTF-8. SHA-256: `49DF8BB3C6DB9CC1FACAF21FE4876AFE05955A013794B0AFC51670E06CF9DF42`
- `Reviews.csv` - 5,373,143 rows, 4 columns, ISO dates (`yyyy-mm-dd`). SHA-256: `F0163D09E65BD9C88BEC899EBA77EDD07101CF05B7AAC2D2B0D745320E1D8E3F`
- `Listings_data_dictionary.csv`, `Reviews_data_dictionary.csv`

Notes:
- Use the UTF-8 copy of `Listings.csv`. The copy in `data/new data/` is not valid UTF-8 (byte 0x81) and DuckDB rejects it; the root copy has the same 279,712 rows.
- An earlier `Reviews.csv` of 1,048,575 rows (Paris only, truncated at Excel's row limit) is obsolete. Do not use it for the final numbers.
- The pipeline accepts both `m/d/yyyy` and ISO `yyyy-mm-dd` dates, so either export works.
- These files are excluded from Git (`.gitignore`); they are hundreds of MB.
