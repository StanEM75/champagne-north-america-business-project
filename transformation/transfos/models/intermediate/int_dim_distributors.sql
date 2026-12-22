SELECT distributor_id, distributor_name, country AS distributor_country
FROM {{ ref('raw_dim_distributors') }}
