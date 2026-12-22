-- Keep one row per distinct source line. Multiple lines may be corrections.
WITH sales AS (
    SELECT
        transaction_id,
        invoice_id,

        -- Calendar dimensions
        transaction_date,
        DATE_TRUNC('MONTH', transaction_date) AS transaction_month,
        YEAR(transaction_date) AS transaction_year,
        QUARTER(transaction_date) AS transaction_quarter,
        MONTH(transaction_date) AS transaction_month_number,

        -- Geography and distribution
        transaction_country,
        transaction_state_province,
        distributor_id,
        retailer_id,
        sales_channel,

        -- Product and line measures in the recorded currency
        sku,
        bottle_size_ml,
        units_sold,
        unit_price,
        units_sold * unit_price AS sales_amount,
        units_sold * bottle_size_ml / 1000.0 AS volume_sold_liters,
        currency,

        -- Promotion details
        promo_id,
        discount_applied,

        -- Missing order IDs cannot be grouped into a single transaction.
        CASE WHEN transaction_id IS NOT NULL THEN
            COUNT(*) OVER (PARTITION BY transaction_id)
        END AS transaction_line_count,
        transaction_line_count > 1 AS has_multiple_lines
    FROM {{ ref('raw_fct_sales') }}
)
SELECT
    s.*,
    CASE
        WHEN s.promo_id IS NULL OR s.sku IS NULL OR p.products IS NULL THEN NULL
        ELSE b.sku IS NOT NULL
    END AS is_promotion_product_valid,
    s.distributor_id = p.distributor_id AS is_promotion_distributor_valid,
    -- A missing boundary can disprove eligibility, but cannot confirm it.
    CASE
        WHEN s.transaction_date < p.start_date OR s.transaction_date > p.end_date THEN FALSE
        WHEN p.start_date IS NOT NULL AND p.end_date IS NOT NULL
            THEN s.transaction_date BETWEEN p.start_date AND p.end_date
    END AS is_promotion_date_valid
FROM sales AS s
LEFT JOIN {{ ref('int_dim_promotions') }} AS p ON s.promo_id = p.promo_id
LEFT JOIN {{ ref('int_bridge_promotion_products') }} AS b
    ON s.promo_id = b.promo_id AND s.sku = b.sku
