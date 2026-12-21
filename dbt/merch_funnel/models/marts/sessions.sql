-- take stg_events and group by session_id
SELECT 
user_pseudo_id,
session_id,
MIN(event_ts) as session_start, 
ANY_VALUE(device_category) as device_category, 
ANY_VALUE(traffic_medium) as traffic_medium, 
ANY_VALUE(country) as country,
MAX(IF(event_name = 'view_item', 1, 0)) as viewed_item,
SUM(IF(event_name = 'add_to_cart', 1, 0)) as n_add_to_cart_events,
MAX(IF(event_name = 'add_to_cart', 1, 0)) as added_to_cart,
MAX(IF(event_name = 'begin_checkout', 1, 0)) as began_checkout,
MAX(IF(event_name = 'purchase', 1, 0)) as purchased,
COALESCE(SUM(purchase_revenue),0) as session_revenue
FROM {{ ref('stg_events') }}
GROUP BY user_pseudo_id, session_id