-- Start by filling existing null values and replace them by the expression 'Unknown value'
WITH market_top_sellers_with_null_values_filled AS
(
    SELECT
            period,
            {{ input_unknown_value_for_null([
                'region',
                'category',
                'top_brand'
            ]) }},
            est_units
    FROM
            {{ source('raw', 'market_top_sellers') }}
),

-- Remove duplicates from the table
market_top_sellers_with_null_values_filled_and_no_duplicates AS
(
    SELECT
            DISTINCT *
    FROM
            market_top_sellers_with_null_values_filled
)

SELECT
        ----- Date --------
        TRY_TO_DATE(TRIM(TO_VARCHAR(period)) || '-01', 'YYYY-MM-DD') AS period,
        ----- Geographical details --------
        CAST(region AS VARCHAR) AS region,
        ----- Dimensions --------
        CAST(category AS VARCHAR) AS category,
        CAST(top_brand AS VARCHAR) AS top_brand,
        ----- KPI --------
        CAST(est_units AS NUMBER(18, 2)) AS estimated_units_sold
FROM
        market_top_sellers_with_null_values_filled_and_no_duplicates
