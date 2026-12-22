SELECT retailer_id, retailer_name, country AS retailer_country, retailer_type
FROM {{ ref('raw_dim_retailers') }}
