-- Transform the sales table
SELECT
        transaction_date,
        TO_CHAR(transaction_date, 'Mon') as transaction_month, -- Create a transaction_month column to join with external_events table
        transaction_id,
        transaction_country,
        -- transaction_state_province, -- We already have the information through the int_dim_retailers table linked to this table by retailer_id
        distributor_id,
        retailer_id,
        sales_channel,
        sku,
        -- product_name, -- We already have the information through the int_dim_products table linked to this table by sku
        -- bottle_size_ml, -- We already have the information through the int_dim_products table linked to this table by sku
        SUM(unit_price) AS unit_price,
        currency
FROM
        {{ ref('raw_fct_sales') }}
GROUP BY
        transaction_id,
        transaction_date,
        sku,
        currency,
        transaction_country,
        distributor_id,
        retailer_id,
        sales_channel
