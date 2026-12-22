-- Compare recorded volumes, never allocate sales to an event.
-- The day-only bridge cannot represent windows or events without sales.
WITH events AS (
    SELECT DISTINCT event_date, event_country, event_region, event_type, event_name
    FROM {{ ref('int_dim_external_events') }}
    WHERE has_valid_event_date
), daily AS (
    SELECT transaction_date, transaction_country, transaction_state_province,
        SUM(units_sold) AS units_sold
    FROM {{ ref('mar_fct_sales') }}
    WHERE transaction_date IS NOT NULL
    GROUP BY transaction_date, transaction_country, transaction_state_province
), observations AS (
    SELECT
        e.*,
        DATEDIFF('DAY', e.event_date, d.transaction_date) AS day_offset,
        SUM(d.units_sold) AS daily_units
    FROM events AS e
    LEFT JOIN daily AS d
        ON d.transaction_country = e.event_country
        AND (e.event_region IS NULL OR d.transaction_state_province = e.event_region)
        AND d.transaction_date BETWEEN DATEADD('DAY', -7, e.event_date)
            AND DATEADD('DAY', 7, e.event_date)
    GROUP BY e.event_date, e.event_country, e.event_region, e.event_type, e.event_name, d.transaction_date
)
SELECT
    event_date, event_country, event_region, event_type, event_name,
    event_region IS NOT NULL AS is_region_confirmed,
    COUNT(CASE WHEN day_offset < 0 THEN daily_units END) AS days_observed_before,
    COUNT(CASE WHEN day_offset > 0 THEN daily_units END) AS days_observed_after,
    SUM(CASE WHEN day_offset < 0 THEN daily_units END) AS units_before,
    SUM(CASE WHEN day_offset = 0 THEN daily_units END) AS units_event_day,
    SUM(CASE WHEN day_offset > 0 THEN daily_units END) AS units_after,
    AVG(CASE WHEN day_offset < 0 THEN daily_units END) AS avg_daily_units_before,
    AVG(CASE WHEN day_offset > 0 THEN daily_units END) AS avg_daily_units_after
FROM observations
GROUP BY event_date, event_country, event_region, event_type, event_name
