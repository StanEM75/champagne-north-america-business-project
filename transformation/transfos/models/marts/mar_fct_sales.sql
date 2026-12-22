-- Fingerprint the source line, excluding derived values and promotion checks.
SELECT
    SHA2(TO_JSON(ARRAY_CONSTRUCT(
        transaction_id, invoice_id, TO_CHAR(transaction_date, 'YYYY-MM-DD'),
        transaction_country, transaction_state_province, distributor_id,
        retailer_id, sales_channel, sku, bottle_size_ml, units_sold,
        unit_price, currency, promo_id, discount_applied
    )), 256) AS sales_line_id,
    s.*,
    transaction_date IS NULL AS is_date_missing,
    sku IS NULL AS is_sku_missing,
    CASE
        WHEN promo_id IS NULL AND discount_applied = 1 THEN 'MISSING_PROMO_ID'
        WHEN promo_id IS NULL THEN 'NO_PROMO_ID'
        WHEN NOT is_promotion_product_valid OR NOT is_promotion_distributor_valid
            OR NOT is_promotion_date_valid THEN 'INVALID'
        WHEN is_promotion_product_valid AND is_promotion_distributor_valid
            AND is_promotion_date_valid THEN 'VALID'
        ELSE 'UNVERIFIED'
    END AS promotion_status,
    CASE
        WHEN transaction_id IS NULL OR transaction_date IS NULL OR sku IS NULL
            OR units_sold IS NULL OR units_sold <= 0 OR unit_price IS NULL
            OR unit_price <= 0 OR currency IS NULL OR currency NOT IN ('USD', 'CAD')
            OR has_multiple_lines THEN TRUE
        ELSE FALSE
    END AS needs_sales_review
FROM {{ ref('int_fct_sales') }} AS s
