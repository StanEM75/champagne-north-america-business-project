SELECT
    promo_id,
    start_date,
    end_date,
    DATEDIFF('DAY', start_date, end_date) + 1 AS promotion_duration_days,
    distributor_id,
    NULLIF(products, 'Unknown value') AS products,
    discount_type,
    discount_value,
    description
FROM {{ ref('raw_dim_promotions') }}
