# Professional posts

## LinkedIn

**Final post (copy-paste):**

Week 1 of the @AnalystLab Africa Experience Lab — Airbnb market intelligence built from 279,712 listings and 5,373,143 review records across 10 cities.

The project in three blocks:

- Preparation: a reproducible SQL/DuckDB pipeline that loads the raw files, cleans them and builds a star schema (a monthly review fact table plus listing, city and calendar dimensions).

- Analysis: 12 KPI families covering supply, advertised prices, host behaviour and review activity, with two guardrails. Prices stay in their local currency (no conversion, and a price total is deliberately blank until exactly one city is selected), and missing values are never turned into zeros.

- Delivery: a 4-page Power BI dashboard (market overview, pricing, host performance, review activity) with filters synced across pages.

Validation: every figure is recomputed independently of the pipeline. 77 cross-checks in pandas (77 match, 0 mismatch) cover volumes, prices by city, review coverage, duplicates and scope. Then 14 filter tests in Power BI (22 assertions) check that the dashboard responds correctly to its relationships and slicers — 14/14 pass. The pipeline is also run twice to confirm the output tables are byte-identical (SHA-256).

Tools: DuckDB, Python, SQL, Power BI, DAX.
Code, documentation and screenshots: https://github.com/yannick-maya/data-Air-BNB

#AnalystLabAfrica #DataAnalytics #PowerBI #SQL #DuckDB #DataQuality

**How to publish:**
1. Type `@AnalystLab` in the post, then select the official *AnalystLab Africa* page from the dropdown (a plain text mention does not notify them).
2. Attach 2-3 images: `screenshots/01_page1_market_overview.png`, `screenshots/02_page2_pricing_all_cities.png`, `screenshots/04_page4_review_activity.png`.
3. Put the link in the post body, not only in the first comment (the brief asks for the link).
4. Post on a weekday morning (09:00-11:00 local), then reply to comments within the first hour.

## LinkedIn - version française

```
Semaine 1 de l'AnalystLab Africa Experience Lab — intelligence de marché Airbnb construite à partir de 279 712 annonces et 5 373 143 avis, sur 10 villes.

Le projet en trois blocs :

- Préparation : un pipeline SQL/DuckDB reproductible qui charge les fichiers bruts, les nettoie et construit un modèle en étoile (une table de faits des avis mensuels et des dimensions annonces, villes et calendrier).

- Analyse : 12 familles de KPI couvrant l'offre, les prix affichés, le comportement des hôtes et l'activité des avis, avec deux garde-fous. Les prix restent dans leur devise locale (aucune conversion, et le total des prix est volontairement vide tant qu'une seule ville n'est pas sélectionnée), et les valeurs manquantes ne sont jamais transformées en zéros.

- Restitution : un tableau de bord Power BI de 4 pages (vue marché, prix, performance des hôtes, activité des avis) avec des filtres synchronisés entre les pages.

Validation : chaque chiffre est recalculé indépendamment du pipeline. 77 contrôles croisés en pandas (77 conformes, 0 écart) portent sur les volumes, les prix par ville, la couverture des avis, les doublons et le périmètre. Puis 14 tests de filtres dans Power BI (22 assertions) vérifient que le tableau de bord réagit correctement à ses relations et à ses slicers — 14/14 validés. Le pipeline est aussi exécuté deux fois pour confirmer que les tables de sortie sont identiques octet pour octet (SHA-256).

Outils : DuckDB, Python, SQL, Power BI, DAX.
Code, documentation et captures d'écran : https://github.com/yannick-maya/data-Air-BNB

#AnalystLabAfrica #DataAnalytics #PowerBI #SQL #DuckDB #DataQuality
```

## X (Twitter)
Week 1 @analystlabafric: Airbnb market intelligence on 279,712 listings and 5,373,143 reviews across 10 cities. Reproducible DuckDB/SQL pipeline, star-schema Power BI dashboard, 77 independent pandas checks + 14 dashboard filter tests (14/14). Prices kept in local currencies, never mixed. https://github.com/yannick-maya/data-Air-BNB #AnalystLabAfrica
