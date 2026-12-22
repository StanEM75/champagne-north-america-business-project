WITH ranked AS (
    SELECT
        period, region, category, top_brand, estimated_units_sold,
        DENSE_RANK() OVER (
            PARTITION BY period, region ORDER BY estimated_units_sold DESC
        ) AS category_rank,
        LAG(period) OVER (PARTITION BY region, category ORDER BY period) AS prior_period,
        LAG(estimated_units_sold) OVER (
            PARTITION BY region, category ORDER BY period
        ) AS prior_units
    FROM {{ ref('raw_dim_market_top_sellers') }}
    WHERE category <> 'Unknown value'
        AND top_brand <> 'Unknown value'
        AND estimated_units_sold > 0
)
SELECT
    period, region, category, top_brand, estimated_units_sold, category_rank,
    CASE WHEN DATEDIFF('MONTH', prior_period, period) = 1
        THEN prior_units
    END AS previous_month_units_sold
FROM ranked
