-- Match distinct sales locations on the event day. Unknown event scope is
-- flagged separately so it is never assumed to cover the entire country.
WITH locations AS (
    SELECT DISTINCT transaction_date, transaction_country, transaction_state_province
    FROM {{ ref('int_fct_sales') }}
)
SELECT DISTINCT
    l.transaction_date,
    l.transaction_country,
    l.transaction_state_province,
    e.event_name,
    e.event_type,
    e.event_region IS NOT NULL AS is_region_confirmed
FROM locations AS l
JOIN {{ ref('int_dim_external_events') }} AS e
    ON l.transaction_date = e.event_date
    AND l.transaction_country = e.event_country
    AND (l.transaction_state_province = e.event_region OR e.event_region IS NULL)
