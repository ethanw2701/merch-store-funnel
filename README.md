# Can a checkout reminder get more Google Merch Store shoppers to check out?
**Funnel analysis and A/B test on real GA4 e-commerce data (BigQuery, dbt, Python)**

> **The A/B test results in this project are simulated.** The funnel, the baseline rate and the traffic numbers come from real shopper data.

## The decision
**Don't launch the checkout reminder.** In a 3-week simulated test with 3,754 shoppers:
- **No clear gain in checkouts:** 46.0% of shoppers began checkout with the reminder and 45.4% without. A gap that small could easily be chance.
- **Fewer people bought:** 19.7% of shoppers purchased with the reminder and 22.9% without, or about 3 fewer buyers per 100 shoppers who added to cart.

**Next step:** find out why fewer shoppers bought when just as many began checkout, then test a revised reminder with more users.

## The question
Where do shoppers drop off on the Google Merchandise Store, and does fixing it work?

An e-commerce team wants more revenue without buying more traffic, so the goal is to get more of the shoppers who already show interest to check out.

## What I found in the funnel
From 271,105 sessions (Nov 26, 2020 to Jan 31, 2021):
- About 80% of sessions never view a product. This is the biggest drop.
- About 74% of sessions that view a product never add one to the cart.
- About 61% of sessions that add to cart never begin checkout.
- Mobile and desktop look nearly the same, so the test covers all devices.

I chose to test the cart-to-checkout step.

**Why the funnel starts on Nov 26:** before that date, 92% of purchases had no `add_to_cart` event, so the event was not being recorded reliably. Even after it, 24% of purchases are missing one, so the step counts are a lower bound.

![Funnel by device](readout/funnel_by_device.png)

## The test
Full plan: [experiment_plan.md](experiment_plan.md)

| | |
|---|---|
| **Change** | A "Ready to Checkout (1 Item in Cart)" button under "Add to Cart" |
| **Control** | The current page |
| **Hypothesis** | Reminding shoppers about their cart nudges more of them to check out |
| **Main metric** | Share of users who begin checkout, out of users who add to cart |
| **Guardrails** | Purchase rate and revenue per user must not get worse |
| **Who** | Users on any device, entering at their first add to cart, split 50/50 by user |
| **Baseline** | 43.88% of cart users begin checkout |
| **Smallest lift to detect** | 5 percentage points (alpha 0.05, power 80%) |
| **Sample size** | 1,560 users per group, 3 full weeks of traffic |
| **Ship rule** | Ship only if p < 0.05, the lift is positive and the guardrails hold |

## How the simulation works
There is no live site to test on, so the results are generated from the real checkout baseline above, plus purchase rates and order values that are assumptions. The true effect stays hidden until I've made the ship decision, and then I compare my call with the truth.

## Results
Full analysis: [notebooks/03_ab_test.ipynb](notebooks/03_ab_test.ipynb)

**Data checks passed.** I removed 26 duplicate rows. The split was consistent with 50/50 (1,920 treatment and 1,834 control, p = 0.16), and the test ran the planned 21 days.

| Metric | Control | Treatment | Difference (95% CI) | p-value | Reading |
|---|---|---|---|---|---|
| Began checkout (main) | 45.37% | 46.04% | +0.68pp (-2.51 to 3.86) | 0.68 | No lift detected |
| Purchased (guardrail) | 22.90% | 19.74% | -3.16pp (-5.78 to -0.54) | 0.018 | Got worse |
| Revenue per user (guardrail) | \$15.36 | \$13.78 | -\$1.58 (-\$3.99 to \$0.82) | 0.20 | Inconclusive |

The ship rule needed a significant positive lift and healthy guardrails. The test had neither, so the decision is not to ship.

### What was the truth?
I revealed the simulation's true effect only after committing my decision. The reminder really did raise checkout starts by 4.04pp, so my test missed a real effect (a false negative). It also really did lower purchases, by about 1.57pp. Not shipping was still the right call, because the reminder reduced purchases.

## Repo structure
```
merch-store-funnel/
├── README.md
├── experiment_plan.md    # test design, written before any results
├── original_plan.md      # the broader analysis I may do later
├── data_dictionary.md    # fields used and what they mean
├── sql/                  # first exploration queries
├── dbt/merch_funnel/     # stg_events and sessions models
├── notebooks/            # session export, funnel, sample size, A/B test
├── experiment/           # simulated test results and the true effect
├── readout/              # charts
└── data/                 # CSV exports (not uploaded to GitHub)
```

## Data
[Google's public GA4 sample](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset): `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`. One row is one event. I turned events into one row per session, with a 0/1 flag for each funnel step.

## Limitations
- The test results are simulated, so they show how I design and read a test, not that this button works in real life.
- The data is obfuscated, so some values are altered.
- The funnel covers about two months (Nov 26 to Jan 31), including the holidays, so the baseline may differ at other times of year.
- The funnel shows where shoppers leave, not why.

## Later
This project started as a broader analysis covering weekly retention, revenue by product, and the funnel by traffic source, country, and new vs returning shoppers. I narrowed it to the A/B test first. The full version is saved in [original_plan.md](original_plan.md).

## Tools
BigQuery SQL, dbt, Python (pandas, statsmodels, matplotlib), Git
