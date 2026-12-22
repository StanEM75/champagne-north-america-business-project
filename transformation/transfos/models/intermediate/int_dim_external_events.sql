SELECT
    event_date,
    event_date IS NOT NULL AS has_valid_event_date,
    DATE_TRUNC('MONTH', event_date) AS event_month,
    YEAR(event_date) AS event_year,
    MONTH(event_date) AS event_month_number,
    DAYOFWEEKISO(event_date) AS event_day_of_week,
    event_country,
    NULLIF(event_region, 'Unknown value') AS event_region,
    event_type,
    event_name,
    impact_score
FROM {{ ref('raw_dim_external_events') }}
WHERE event_name <> 'Unknown value' AND impact_score > 0
