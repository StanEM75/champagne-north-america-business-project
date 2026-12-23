{{ config(materialized='semantic_view') }}

TABLES (
    sales AS {{ ref('mar_fct_sales') }}
        PRIMARY KEY (sales_line_id),

    products AS {{ ref('int_dim_products') }}
        PRIMARY KEY (sku),

    distributors AS {{ ref('int_dim_distributors') }}
        PRIMARY KEY (distributor_id),

    retailers AS {{ ref('int_dim_retailers') }}
        PRIMARY KEY (retailer_id)
)

RELATIONSHIPS (
    sales_to_products AS
        sales(sku) REFERENCES products(sku),

    sales_to_distributors AS
        sales(distributor_id)
        REFERENCES distributors(distributor_id),

    sales_to_retailers AS
        sales(retailer_id)
        REFERENCES retailers(retailer_id)
)

FACTS (
    sales.quantity AS sales.units_sold,
    sales.amount AS sales.sales_amount,
    sales.volume AS sales.volume_sold_liters
)

DIMENSIONS (
    sales.sale_date AS sales.transaction_date,
    sales.sale_month AS sales.transaction_month,
    sales.sale_year AS sales.transaction_year,
    sales.country AS sales.transaction_country,
    sales.channel AS sales.sales_channel,
    sales.sale_currency AS sales.currency,

    products.product_brand AS products.brand,
    products.product_category AS products.category,
    products.product_cuvee AS products.cuvee,
    products.product_format AS products.bottle_format,

    distributors.name AS distributors.distributor_name,
    retailers.name AS retailers.retailer_name
)

METRICS (
    sales.total_units_sold AS SUM(sales.quantity)
        COMMENT = 'Total number of bottles sold',

    sales.total_volume_liters AS SUM(sales.volume)
        COMMENT = 'Total volume of champagne sold in liters',

    sales.total_orders AS COUNT(DISTINCT sales.transaction_id)
        COMMENT = 'Number of distinct orders',

    sales.total_sales_usd AS
        SUM(IFF(sales.currency = 'USD', sales.amount, NULL))
        COMMENT = 'Total recorded sales in USD',

    sales.total_sales_cad AS
        SUM(IFF(sales.currency = 'CAD', sales.amount, NULL))
        COMMENT = 'Total recorded sales in CAD'
)

COMMENT = 'Champagne sales performance across North America'