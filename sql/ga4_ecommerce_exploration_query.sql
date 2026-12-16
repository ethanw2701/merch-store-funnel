-- Count events by event_name for Dec 1, 2020, sorted from most to least common
SELECT event_name, COUNT(event_name) as num_events
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201201`
WHERE 1=1
AND event_date = '20201201'
GROUP BY event_name
ORDER BY num_events DESC;


-- pull ga_session_id and page_location out of event_params with UNNEST
SELECT concat(user_pseudo_id, "_", event_timestamp, "_", event_name) as unique_id,
event_name, ep.key, coalesce(cast(ep.value.int_value as string), ep.value.string_value) as value
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_20201201`,UNNEST(event_params) as ep
WHERE 1=1
AND (ep.key = 'ga_session_id' OR ep.key = 'page_location');
