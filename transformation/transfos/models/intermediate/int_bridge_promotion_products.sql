SELECT DISTINCT
    p.promo_id,
    TRIM(item.value) AS sku
FROM {{ ref('int_dim_promotions') }} AS p,
    LATERAL SPLIT_TO_TABLE(p.products, ',') AS item
WHERE TRIM(item.value) <> ''
