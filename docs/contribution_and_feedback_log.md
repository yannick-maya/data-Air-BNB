# Individual contribution, collaboration and feedback record

> Pre-filled from the repository history and verifiable artefacts. Replace the bracketed fields and add real names/dates before submission. Do not claim integration with another track unless their work was actually used (brief section 7).

## Individual contribution (Track A)
- Data preparation and quality assessment: **Yannick Maya** - defined the analytical scope, reviewed the source files, and validated the 28 raw-layer checks. Pipeline code and check definitions were drafted with AI assistance, then executed and verified against the data.
- Data model and Power BI dashboard: **Yannick Maya** - star-schema design, KPI definitions, DAX measures and the 4-page layout; Power BI file built in Power BI Desktop. Model/DAX drafts were prepared with AI assistance and reviewed before use.
- KPI definitions and validation: **Yannick Maya** - 12 KPI families, 77 independent pandas checks (77 MATCH / 0 MISMATCH), reconciliation of review totals, deterministic re-run check, and Power BI filter tests T1-T14.

**AI assistance disclosure:** an AI coding assistant was used to help draft the DuckDB/SQL/pandas code and the documentation. Every output in this repository was executed on the source data and checked independently; no figure was invented or copied without verification.

## Shared definitions agreed with the team (brief section 7)
| Concept | Definition used | Agreed with (name/track) | Date |
|---|---|---|---|
| Listing count | `COUNT(DISTINCT listing_id)` from Listings | [Track A internal - confirm with team] | [date] |
| Advertised price | Listing `price` in local currency, `> 0`; never pooled across currencies | [Track A internal - confirm with team] | [date] |
| Review count | Records in Reviews, de-duplicated only on exact `(listing_id, review_id)` pairs | [Track A internal - confirm with team] | [date] |
| Listing-level rating | `review_scores_rating` from Listings.csv (0-100), not derived from Reviews | [Track A internal - confirm with team] | [date] |

## Outputs consumed from / provided to other tracks
| Direction | Track | What | Evidence (file, message, date) |
|---|---|---|---|
| Provided | [ML / GenAI / DS - only if actually used] | `data/processed/*.csv`, KPI tables in `outputs/kpi/` | [message/date] |
| Received | [track] | [what you reused] | [message/date] |

If no exchange happened, write "None - Track A worked independently" and delete the placeholder rows.

## Feedback received and improvements made
| Date | Feedback (from whom) | Change made | Evidence |
|---|---|---|---|
| [date] | [mentor / peer / reviewer] | [what changed in the pipeline, KPI or dashboard] | [commit hash or file] |

If no external feedback was received, state it explicitly here rather than inventing a review.
