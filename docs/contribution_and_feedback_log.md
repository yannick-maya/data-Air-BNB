# Individual contribution, collaboration and feedback record

> Status as of 2026-12-13, filled from the repository history and verifiable artefacts. Only facts that can be checked in this repository are recorded; nothing is inferred or invented.

## Individual contribution (Track A)
- Data preparation and quality assessment: **Yannick Maya** - defined the analytical scope, reviewed the source files, and validated the 28 raw-layer checks. Pipeline code and check definitions were drafted with AI assistance, then executed and verified against the data.
- Data model and Power BI dashboard: **Yannick Maya** - star-schema design, KPI definitions, DAX measures and the 4-page layout; Power BI file built in Power BI Desktop. Model/DAX drafts were prepared with AI assistance and reviewed before use.
- KPI definitions and validation: **Yannick Maya** - 12 KPI families, 77 independent pandas checks (77 MATCH / 0 MISMATCH), reconciliation of review totals, deterministic re-run check, and Power BI filter tests T1-T14 (14/14 pass, 22/22 assertions).

**AI assistance disclosure:** an AI coding assistant was used to help draft the DuckDB/SQL/pandas code and the documentation. Every output in this repository was executed on the source data and checked independently; no figure was invented or copied without verification.

## Shared definitions (brief section 7)
No definition was negotiated with another track. The four concepts below were fixed in Track A and aligned with the definitions given in the assignment brief (sections 5 and 6), so that a reviewer can re-derive every KPI from the files.

| Concept | Definition used | Validated against | Date |
|---|---|---|---|
| Listing count | `COUNT(DISTINCT listing_id)` from Listings | Assignment brief (sections 5-6) and `docs/kpi_definition_sheet.md` | 2026-12-13 |
| Advertised price | Listing `price` in local currency, `> 0`; never pooled across currencies | Assignment brief (currency requirement) and KPI sheet | 2026-12-13 |
| Review count | Records in Reviews, de-duplicated only on exact `(listing_id, review_id)` pairs | Assignment brief and `docs/data_model.md` | 2026-12-13 |
| Listing-level rating | `review_scores_rating` from Listings.csv (0-100), not derived from Reviews | Assignment brief and KPI sheet (K20) | 2026-12-13 |

## Outputs consumed from / provided to other tracks
**None - Track A worked independently.** No data, KPI table or dashboard asset was exchanged with the ML, GenAI or DS tracks during Week 1, so no integration is claimed.

## Feedback received and improvements made
**No external feedback was received before submission** (no mentor, peer or reviewer comment). Improvements during the build were self-driven and are traceable in the Git history, for example:

| Date | Origin | Change made | Evidence |
|---|---|---|---|
| 2026-12-11 | Self-check against the assignment brief | Replaced the truncated review file with the complete 5,373,143-record file and rebuilt every review KPI | commit `006900a`, `docs/validation_evidence.md` |
| 2026-12-11 | Deterministic re-run check | Added tie-breakers to every `ORDER BY` so KPI tables are byte-identical between runs | `docs/decisions_log.md`, `outputs/kpi/` |
| 2026-12-13 | Power BI validation tests | Fixed two measures that used `COUNT()` on a Boolean column (`Superhost %`, `Identity Verified %`) after T11 rejected them | commit `a57402e`, `docs/validation_evidence.md` section 3 |

If external feedback arrives after submission, add a row here with the date, the source and the change made - do not retroactively claim feedback that was not received.
