SELECT
    sku,
    universal_product_code,
    brand,
    category,
    cuvee,
    CAST(bottle_size_ml AS INTEGER) AS bottle_size_ml,
    CASE CAST(bottle_size_ml AS INTEGER)
        WHEN 375 THEN 'Half Bottle'
        WHEN 750 THEN 'Standard Bottle'
        WHEN 1500 THEN 'Magnum'
        ELSE 'Other'
    END AS bottle_format,
    list_price_usd,
    list_price_cad,
    ROUND(list_price_usd * 1000 / NULLIF(CAST(bottle_size_ml AS INTEGER), 0), 2) AS price_per_liter_usd,
    ROUND(list_price_cad * 1000 / NULLIF(CAST(bottle_size_ml AS INTEGER), 0), 2) AS price_per_liter_cad,
    launch_date
FROM {{ ref('raw_dim_products_catalog') }}
