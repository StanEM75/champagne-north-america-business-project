-- Each check has its own eligible population. A line can fail several checks.
{% set checks = [
    ('mar_fct_sales', 'missing_date', 'is_date_missing', 'TRUE'),
    ('mar_fct_sales', 'missing_sku', 'is_sku_missing', 'TRUE'),
    ('mar_fct_sales', 'nonpositive_or_missing_quantity', 'units_sold IS NULL OR units_sold <= 0', 'TRUE'),
    ('mar_fct_sales', 'multiple_lines', 'has_multiple_lines', 'transaction_id IS NOT NULL'),
    ('mar_fct_sales', 'sales_review', 'needs_sales_review', 'TRUE'),
    ('mar_fct_sales', 'invalid_promotion', "promotion_status = 'INVALID'", 'promo_id IS NOT NULL'),
    ('mar_fct_sales', 'unverified_promotion', "promotion_status = 'UNVERIFIED'", 'promo_id IS NOT NULL'),
    ('mar_fct_sales', 'missing_promo_id', "promotion_status = 'MISSING_PROMO_ID'", 'discount_applied = 1'),
    ('int_dim_external_events', 'missing_event_date', 'NOT has_valid_event_date', 'TRUE'),
    ('int_fct_logistics_costs', 'missing_case_rate', 'is_case_rate_missing', 'TRUE'),
    ('int_fct_logistics_costs', 'discontinuous_leg', 'NOT is_leg_continuous', 'is_leg_continuous IS NOT NULL')
] %}
{% for model, check_name, failure, population in checks %}
SELECT
    '{{ model }}' AS model_name,
    '{{ check_name }}' AS check_name,
    COUNT(*) AS eligible_rows,
    COUNT(CASE WHEN {{ failure }} THEN 1 END) AS flagged_rows,
    ROUND(100.0 * COUNT(CASE WHEN {{ failure }} THEN 1 END) / NULLIF(COUNT(*), 0), 2) AS flagged_pct
FROM {{ ref(model) }}
WHERE {{ population }}
{% if not loop.last %}UNION ALL{% endif %}
{% endfor %}
