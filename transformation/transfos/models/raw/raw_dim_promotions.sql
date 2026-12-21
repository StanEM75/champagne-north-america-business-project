-- Start by filling existing null values and replace them by the expression 'Unknown value'
WITH promotions_with_null_values_filled AS
(
    SELECT
            promo_id,
            distributor_id,
            {{ input_unknown_value_for_null([
                'discount_type',
                'products',
                'description'
            ]) }},
            discount_value,
            start_date,
            end_date
    FROM
            {{ source('raw', 'promotions') }}
),

-- Remove duplicates from the table
promotions_with_null_values_filled_and_no_duplicates AS
(
    SELECT
            DISTINCT *
    FROM
            promotions_with_null_values_filled
)

SELECT
        ----- IDs --------
        CAST(promo_id AS VARCHAR) AS promo_id,
        CAST(distributor_id AS VARCHAR) AS distributor_id,
        ----- Dates --------
        {{ correct_date_format('start_date') }} AS start_date, -- Manage the different dates formats
        {{ correct_date_format('end_date') }} AS end_date, -- Manage the different dates formats
        ----- Products in promotion --------
        CAST(products AS VARCHAR) AS products,
        ----- Discount details --------
        CAST(discount_type AS VARCHAR) AS discount_type,
        CAST(discount_value AS NUMBER(18, 4)) AS discount_value,
        CAST(description AS VARCHAR) AS description
FROM
    promotions_with_null_values_filled_and_no_duplicates
