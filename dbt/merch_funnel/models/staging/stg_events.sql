select user_pseudo_id,
event_name, 
timestamp_micros(event_timestamp) as event_ts,
(select value.int_value from unnest(event_params) where key = 'ga_session_id') as session_id,
device.category as device_category,
traffic_source.medium as traffic_medium,
geo.country as country,
ecommerce.purchase_revenue as purchase_revenue
from {{ source('ga4', 'events') }}