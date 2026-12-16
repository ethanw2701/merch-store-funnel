# Data dictionary

Source: `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` (one table per day, Nov 1 2020 – Jan 31 2021). **Grain: one row = one event.** No event ID column exists.

## Core fields

| Field | Type | Meaning | Used in |
|---|---|---|---|
| `event_name` | STRING | What the user did: `page_view`, `view_item`, `add_to_cart`, `begin_checkout`, `purchase`, … | A3, B, C |
| `event_timestamp` | INTEGER | When the event happened, in **microseconds since Jan 1 1970, UTC**. Convert with `TIMESTAMP_MICROS(event_timestamp)`. | B, D2 |
| `event_date` | STRING | Event date as `'YYYYMMDD'` in the store's reporting time zone (can differ from the UTC timestamp near midnight). Not a DATE type; compare in quotes. | A1, E |
| `user_pseudo_id` | STRING | Anonymous browser/device ID: our stand-in for a "user". (`user_id` exists but is empty in this dataset.) | A1, B, D2, E |
| `user_first_touch_timestamp` | INTEGER | When this user **first ever** visited the site, in microseconds UTC. Can be before Nov 1 2020 (users who visited before our data window). | E |
| `ga_session_id` | INTEGER | Session ID. Nested: `event_params` → key `'ga_session_id'` → `value.int_value`. **Only unique within one user**, so a session = (`user_pseudo_id`, `ga_session_id`). | A3, B |
| `ga_session_number` | INTEGER | GA's count of which session this is for the user (1 = first ever). Nested: `event_params` → key `'ga_session_number'` → `value.int_value`. Cross-check for new vs returning. | D2 |
| `page_location` | STRING | Full URL of the page. Nested: `event_params` → key `'page_location'` → `value.string_value`. | A3 |
| `device.category` | STRING | Device type: desktop, mobile, tablet. | D, E |
| `traffic_source.medium` | STRING | How the user **first ever** arrived (organic, cpc, referral, (none)). User-level, **not** this session's source. Obfuscated values like `<Other>` / `(data deleted)` appear. | D, E |
| `geo.country` | STRING | Country of the user, from IP. Some values obfuscated. | D |
| `ecommerce.purchase_revenue` | FLOAT | Order revenue (USD) on `purchase` events; NULL on all other events. Sum per session for session revenue. | B, F |
| `ecommerce.transaction_id` | STRING | Order ID on `purchase` events. Count distinct per session to catch duplicate purchase events before summing revenue. | B2, F |

## Product-level fields (nested in `items`)

`items` is a REPEATED RECORD: one entry per product on the event. Needs `UNNEST(items)` to use.

| Field | Type | Meaning | Used in |
|---|---|---|---|
| `items.item_name` | STRING | Product name, e.g. a hoodie or mug. | Product analysis (README step 7) |
| `items.item_category` | STRING | Product category. | Product analysis |
| `items.price` | FLOAT | Unit price of the product. | Product analysis |
| `items.quantity` | INTEGER | Units of this product on the event. | Product analysis |

## Additional Fields to Consider:

| Field | Type | Meaning |
|---|---|---|
| `ecommerce.purchase_revenue_in_usd` | FLOAT | Same as `purchase_revenue` here (store sells in USD). Use one consistently. |
| `engagement_time_msec` | INTEGER | Time engaged since the last event, in milliseconds. Nested in `event_params` (`value.int_value`). |
| `session_engaged` | STRING / INTEGER | Flag for an "engaged" session. Nested in `event_params`; check which value slot is filled before using. |

**Nested fields:** `event_params` and `items` are REPEATED RECORDs (lists), not JSON. Pull one key out of `event_params` with `(SELECT value.<slot> FROM UNNEST(event_params) WHERE key = '<key>')`, picking the slot that matches its type (`int_value` or `string_value`).