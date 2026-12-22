-- Cover all observed days, including days without transactions.
WITH RECURSIVE observations AS (
    SELECT transaction_date AS d FROM {{ ref('raw_fct_sales') }}
    UNION ALL SELECT event_date FROM {{ ref('int_dim_external_events') }}
    UNION ALL SELECT start_date FROM {{ ref('int_dim_promotions') }}
    UNION ALL SELECT end_date FROM {{ ref('int_dim_promotions') }}
    UNION ALL SELECT launch_date FROM {{ ref('int_dim_products') }}
    UNION ALL SELECT period FROM {{ ref('int_fct_market_top_sellers') }}
    UNION ALL SELECT LAST_DAY(period) FROM {{ ref('int_fct_market_top_sellers') }}
), calendar (calendar_date, last_date) AS (
    SELECT MIN(d), MAX(d) FROM observations HAVING MIN(d) IS NOT NULL
    UNION ALL
    SELECT DATEADD('DAY', 1, calendar_date), last_date
    FROM calendar WHERE calendar_date < last_date
)
SELECT
    calendar_date,
    YEAR(calendar_date) AS calendar_year,
    QUARTER(calendar_date) AS calendar_quarter,
    DATE_TRUNC('MONTH', calendar_date) AS month_start,
    MONTH(calendar_date) AS month_number,
    DAYOFWEEKISO(calendar_date) AS iso_weekday
FROM calendar
