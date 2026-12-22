-- Keep all dated lines. Compare exact calendar periods, even across gaps.
WITH monthly AS (
    SELECT
        transaction_month,
        transaction_country,
        currency,
        COUNT(*) AS line_count,
        COUNT(DISTINCT transaction_id) AS order_count,
        SUM(units_sold) AS units_sold,
        SUM(volume_sold_liters) AS volume_sold_liters,
        SUM(sales_amount) AS sales_amount,
        SUM(CASE WHEN needs_sales_review THEN 1 ELSE 0 END) AS review_line_count
    FROM {{ ref('mar_fct_sales') }}
    WHERE transaction_date IS NOT NULL
    GROUP BY transaction_month, transaction_country, currency
)
SELECT
    m.*,
    pm.units_sold AS previous_month_units,
    py.units_sold AS previous_year_units,
    pm.sales_amount AS previous_month_amount,
    py.sales_amount AS previous_year_amount,
    ROUND(100 * (m.sales_amount - pm.sales_amount) / NULLIF(pm.sales_amount, 0), 2) AS mom_growth_pct,
    ROUND(100 * (m.sales_amount - py.sales_amount) / NULLIF(py.sales_amount, 0), 2) AS yoy_growth_pct
FROM monthly AS m
LEFT JOIN monthly AS pm
    ON pm.transaction_month = DATEADD('MONTH', -1, m.transaction_month)
    AND pm.transaction_country = m.transaction_country AND pm.currency = m.currency
LEFT JOIN monthly AS py
    ON py.transaction_month = DATEADD('YEAR', -1, m.transaction_month)
    AND py.transaction_country = m.transaction_country AND py.currency = m.currency
