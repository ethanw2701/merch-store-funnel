# Experiment plan: Increasing Conversion to Checkout with Reminders

## 1. Problem
About 60% of sessions that cart an item never checkout the item. This is similar on all devices.

## 2. Change
After looking at the Google Merch Store website, one potential change to the user journey process is to remind the user there is an item in their cart and to remind them to checkout. 

Control: the current Google Merch page.
Treatment: the same page, but with a "Ready to Checkout (1 Item in Cart)" button underneath "Add to Cart". 

## 3. Hypothesis
If we remind users to checkout, then percentage of users who add an item to cart and checkout will go up, because they are being nudged into this behavior.

## 4. Main metric
Percentage of users who checkout, out of users who add an item to cart.

## 5. Guardrails (must not get worse)
- Percentage of users who make a purchase (cannot have less sales from any change)
- Revenue per user 

## 6. Who is in the test
All devices. Users enter the test when they first add an item to their cart.

Split 50/50 by user, not by session, because we don't want users to come back multiple times and see both versions.

## 7. Ship rule
- Run the experiment until each group has 1560 users (power analysis result); analyze results once each is complete
- Ship if statistically significant (p-value < 0.05), lift is positive, and guardrails do not suffer
- Do not ship otherwise


More Details:
Baseline (current % of users who checkout after adding item): 43.88% (across all devices)
Standard Error of the mean: 0.45%


MDE: 5 percentage point increase in percentage of users who checkout out of users who added item to cart
Alpha: 0.05 (False-positive rate we are willing to accept)
Power: 80%


How many users? 1,560 per group (02_funnel.ipynb does the power analysis)
How long to run the experiment? 3 full weeks (3,120 users ÷ ~179 cart users per day ≈ 17.4 days, rounded up to full weeks). By then each group should have at least 1,560 users. We analyze once, at the end.


Note: the test results will be simulated.
