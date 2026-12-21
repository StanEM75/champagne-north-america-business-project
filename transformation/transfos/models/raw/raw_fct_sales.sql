-- Remove exact duplicates before casting, preserving source NULLs.
WITH distinct_sales AS (
    SELECT DISTINCT
        date, order_id, country, state_province,
        distributor_id, retailer_id, channel, sku,
        product_name, bottle_size_ml, unit_price, currency,
        units, invoice_id, promo_id, discount_applied
    FROM {{ source('raw', 'sales') }}
)

SELECT
        ----- Date --------
        {{ correct_date_format('date') }} AS transaction_date, -- Manage the different dates formats
        ----- Order dimensions --------
        CAST(order_id AS VARCHAR) AS transaction_id,
        ----- Geographic dimensions --------
        CAST(country AS VARCHAR) AS transaction_country,
        CAST(state_province AS VARCHAR) AS transaction_state_province,
        ----- Distribution dimensions --------
        CAST(distributor_id AS VARCHAR) AS distributor_id,
        CAST(retailer_id AS VARCHAR) AS retailer_id,
        CAST(channel AS VARCHAR) AS sales_channel,
        ----- Product dimensions --------
        CAST(sku AS VARCHAR) AS sku,
        CAST(product_name AS VARCHAR) AS product_name,
        CAST(bottle_size_ml AS NUMBER) AS bottle_size_ml,
        ----- Payment dimensions --------
        CAST(unit_price AS NUMBER(18, 2)) AS unit_price,
        CAST(currency AS VARCHAR) AS currency,
        CAST(units AS NUMBER) AS units_sold,
        CAST(invoice_id AS VARCHAR) AS invoice_id,
        ----- Promotion dimensions --------
        CAST(promo_id AS VARCHAR) AS promo_id,
        CAST(discount_applied AS NUMBER(18, 2)) AS discount_applied
FROM
        distinct_sales
