with cte_table as (
SELECT *
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
) 
SELECT COUNT(*) AS events,
COUNT(DISTINCT user_pseudo_id) AS users,
COUNT(DISTINCT event_date) AS days
FROM cte_table