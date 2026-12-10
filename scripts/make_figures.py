"""make_figures.py - supporting charts (matplotlib) from outputs/kpi/*.csv.
These are ANALYSIS PREVIEWS used in the written docs. They are NOT the Power BI dashboard screenshots."""
from pathlib import Path
import pandas as pd, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
K = ROOT / "outputs/kpi"; F = ROOT / "docs/figures"; F.mkdir(parents=True, exist_ok=True)
rd = lambda n: pd.read_csv(K / f"{n}.csv")
plt.rcParams.update({"font.size": 10, "axes.spines.top": False, "axes.spines.right": False, "figure.dpi": 130})
C1, C2 = "#FF5A5F", "#00A699"

# 1 listings by city
d = rd("kpi_q01_listings_by_city").sort_values("listings")
fig, ax = plt.subplots(figsize=(7, 4)); ax.barh(d.city, d.listings, color=C1)
for y, (v, s) in enumerate(zip(d.listings, d.share_of_listings_pct)): ax.text(v, y, f"  {v:,} ({s:.1f}%)", va="center", fontsize=8)
ax.set_title("Listings by city (n = 279,712)"); ax.set_xlim(0, d.listings.max() * 1.25); ax.set_xlabel("Number of listings")
fig.tight_layout(); fig.savefig(F / "fig1_listings_by_city.png"); plt.close(fig)

# 2 median price by city, local currency labelled
d = rd("kpi_q04_price_by_city").sort_values("median_price")
fig, ax = plt.subplots(figsize=(7.5, 4)); ax.barh(d.city + " (" + d.currency_code + ")", d.median_price, color=C2)
for y, v in enumerate(d.median_price): ax.text(v, y, f"  {v:,.0f}", va="center", fontsize=8)
ax.set_title("Median advertised nightly price, LOCAL currency\n(bars are NOT comparable across cities - different currencies)", fontsize=10)
ax.set_xlim(0, d.median_price.max() * 1.15); fig.tight_layout(); fig.savefig(F / "fig2_median_price_local_currency.png"); plt.close(fig)

# 3 price ratio by capacity (unitless -> comparable)
d = rd("kpi_q10_price_by_capacity")
fig, ax = plt.subplots(figsize=(7.5, 4.2))
order = ["1", "2", "3", "4", "5", "6", "7", "8", "9+"]
for city, g in d.groupby("city"):
    g = g.set_index("accommodates_band").reindex(order)
    ax.plot(order, g.median_ratio_to_city_median, marker="o", ms=3, lw=1, alpha=.85, label=city)
ax.axhline(1, color="grey", lw=.8, ls="--"); ax.set_yscale("log")
ax.set_title("Median price as a multiple of the city median, by guest capacity\n(unitless ratio: comparable across currencies)", fontsize=10)
ax.set_xlabel("Guests accommodated"); ax.set_ylabel("x city median (log scale)"); ax.legend(fontsize=7, ncol=2)
fig.tight_layout(); fig.savefig(F / "fig3_price_ratio_by_capacity.png"); plt.close(fig)

# 4 reviews over time
d = rd("kpi_q08_reviews_by_month"); d["review_month"] = pd.to_datetime(d.review_month)
fig, ax = plt.subplots(figsize=(8, 3.8)); ax.plot(d.review_month, d.review_records, color=C1, lw=1.5)
ax.axvspan(pd.Timestamp("2019-07-01"), d.review_month.max(), color="grey", alpha=.12)
ax.text(pd.Timestamp("2019-08-01"), d.review_records.max() * .93, "Unreliable zone:\nextract truncated\n(listings after ~2019\nare missing)", fontsize=7.5, va="top")
ax.set_title("Monthly review records in the supplied extract (Paris only, partial)"); ax.set_ylabel("Review records")
fig.tight_layout(); fig.savefig(F / "fig4_reviews_over_time.png"); plt.close(fig)

# 5 host indicators
d = rd("kpi_q09_host_indicators_by_city").sort_values("avg_host_response_rate_pct")
fig, ax = plt.subplots(1, 2, figsize=(9, 4), sharey=True)
ax[0].barh(d.city, d.avg_host_response_rate_pct, color=C2); ax[0].set_title("Avg host response rate (%)\n(only listings where reported)", fontsize=9)
ax[1].barh(d.city, d.superhost_pct, color=C1); ax[1].set_title("Superhost share of listings (%)", fontsize=9)
for a in ax:
    for y, v in enumerate(a.patches): a.text(v.get_width(), y, f" {v.get_width():.1f}", va="center", fontsize=7.5)
fig.tight_layout(); fig.savefig(F / "fig5_host_indicators.png"); plt.close(fig)

# 6 rating distribution coverage
d = rd("kpi_q06_score_saturation_by_city").sort_values("pct_of_rated_listings_at_100")
fig, ax = plt.subplots(figsize=(7.5, 4)); ax.barh(d.city, d.pct_of_rated_listings_at_100, color=C1)
for y, v in enumerate(d.pct_of_rated_listings_at_100): ax.text(v, y, f" {v:.1f}%", va="center", fontsize=8)
ax.set_title("Share of rated listings with a perfect 100 overall rating\n(rating scale is saturated: weak at separating listings)", fontsize=10)
fig.tight_layout(); fig.savefig(F / "fig6_rating_saturation.png"); plt.close(fig)
print("figures written to", F)
