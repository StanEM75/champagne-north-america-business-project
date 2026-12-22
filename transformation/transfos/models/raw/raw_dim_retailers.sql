SELECT
    retailer_id,
    retailer_name,
    country,
    type AS retailer_type
FROM {{ source('raw', 'retailers') }}
