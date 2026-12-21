-- Start by filling existing null values and replace them by the expression 'Unknown value'
WITH products_catalog_with_null_values_filled AS
(
    SELECT
            sku,
            {{ input_unknown_value_for_null([
                'category',
                'brand',
                'cuvee'
            ]) }},
            CAST(upc AS VARCHAR) AS upc,
            bottle_size_ml,
            CAST(list_price_usd AS NUMBER(18, 2)) AS list_price_usd,
            CAST(list_price_cad AS NUMBER(18, 2)) AS list_price_cad,
            {{ correct_date_format('launch_date') }} AS launch_date
    FROM
            {{ source('raw', 'products_catalog') }}
),

-- Remove duplicates from the table
products_catalog_with_null_values_filled_and_no_duplicates AS
(
    SELECT
            DISTINCT *
    FROM
            products_catalog_with_null_values_filled
)

SELECT
        ----- IDs --------
        sku,
        upc AS universal_product_code,
        ----- Products details --------
        brand,
        category,
        ----- Metrics --------
        cuvee,
        bottle_size_ml,
        list_price_usd,
        list_price_cad,
        ----- Date --------
        launch_date
FROM
        products_catalog_with_null_values_filled_and_no_duplicates
