# Where do Google Merch Store shoppers drop off?
**Product analytics on real GA4 e-commerce event data (BigQuery + SQL)**

> Status: planned · Dec 17 – Dec 26, 2026 · project 1 of 6

## Context
The Google Merchandise Store is a real online shop that sells Google-branded products. Google publishes an obfuscated copy of its Google Analytics 4 (GA4) event data as a public BigQuery dataset. Every row is one user event (a page view, a product view, an add-to-cart, a purchase), which is the same kind of raw clickstream a product analyst works with at an e-commerce or consumer-app company.

The data covers **Nov 1, 2020 → Jan 31, 2021**, so it includes the holiday shopping peak and the January slowdown.

## Business objective
An e-commerce product team wants to grow revenue without buying more traffic. The cheapest lever is **conversion**: getting more of the visitors who already arrive to actually buy.

This project answers:
1. **Where in the funnel do shoppers drop off?** (session → product view → add to cart → checkout → purchase)
2. **Who drops off most?** (device, traffic source, country, new vs returning)
3. **Do shoppers come back?** (weekly cohort retention, and how the holidays change it)
4. **Where is the most money at stake**, and **what A/B test should the team run first?**

## Data
| | |
|---|---|
| Source | `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` ([dataset page](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset)) |
| Grain | One row per event; one daily table per date (`events_YYYYMMDD`) |
| Key fields | `user_pseudo_id`, `event_name`, `event_timestamp`, `event_params` (nested), `device.category`, `traffic_source.medium`, `geo.country`, `ecommerce.purchase_revenue`, `items` (nested) |
| Access | Free [BigQuery sandbox](https://cloud.google.com/bigquery/docs/sandbox): no credit card, 1 TB of queries/month |
| Caveat | Obfuscated: some values are scrambled or redacted, so absolute numbers are illustrative; relative patterns are what matter |

## Approach
| Step | What | Output |
|---|---|---|
| 1 | Set up the BigQuery sandbox + repo; first query (events, users, days) | repo + first query |
| 2 | Learn the event schema; `UNNEST(event_params)` to pull the session id | `sql/01_explore.sql`, data dictionary |
| 3 | Build a **sessions table**: one row per session with 0/1 flags for each funnel step | `sql/02_sessions.sql` |
| 4 | **Funnel**: step-to-step and overall conversion; find the biggest leak | `sql/03_funnel.sql`, funnel chart |
| 5 | **Segment the funnel** by device, traffic source, country, new vs returning | `sql/04_segments.sql` |
| 6 | **Cohort retention** by first-visit week + holiday vs January comparison | `sql/05_retention.sql`, heatmap |
| 7 | **Revenue + products**: revenue per session, AOV, most viewed vs most bought, cart abandonment by item | `sql/06_revenue.sql` |
| 8 | **Propose an A/B test** on the biggest leak: hypothesis, primary metric, guardrails, randomization unit, power + run time from real baselines | `experiment_proposal.md` |
| 9 | 1-page readout for a PM + Looker Studio dashboard | `readout/readout.pdf`, dashboard link |
| 10 | Polish README, resume bullet, pin repo | this README |

## Metrics
- **Primary:** session → purchase conversion rate
- **Funnel steps:** view-item rate, add-to-cart rate, cart → checkout rate, checkout → purchase rate
- **Money:** revenue per session, average order value (AOV)
- **Engagement:** week-N retention by first-visit cohort

## Deliverables
- SQL files for every step in `sql/`
- `experiment_proposal.md`: the test I'd run first and why
- `readout/readout.pdf`: 1-page summary for a product manager
- Looker Studio dashboard (link + screenshot below)

## Repo structure
```
merch-store-funnel/
├── sql/            # one .sql file per analysis step
├── notebooks/      # charts built from exported query results
├── readout/        # 1-page readout + dashboard screenshot
├── data/           # small CSV exports only (gitignored)
└── README.md
```

## Results
_To be filled in as steps are completed._

## Limitations
- Obfuscated sample data: revenue and some identifiers are altered.
- Only 3 months, heavily affected by the holidays.
- Observational data: the A/B test is a **proposal**. Funnel gaps show where to look, not what causes them.

## Tools
BigQuery (SQL, `UNNEST`, window functions) · Looker Studio · Python (pandas, matplotlib, statsmodels for power analysis) · Git
