# Run the Champagne analytics project with dbt and Snowflake

This guide takes you from the [eight sample CSVs](../../data/sources/) to four reporting tables and a [Snowflake Semantic View](models/semantic/sem_sales.sql) for Cortex Analyst. The sample contains 11 orders across the US and Canada. You can compare your results with the [published CSV exports](../../data/outputs/).

**What you need**

Use Python 3.11, [uv](https://docs.astral.sh/uv/), Git and a browser on macOS or Linux. For the live build, you also need a Snowflake account with an available warehouse, browser-based OAuth and permission to create semantic views. Running queries consumes Snowflake credits.

## 1. Install the project

Start in a fresh terminal. If you already cloned the repository, start at its root and skip the first two commands.

```bash
git clone https://github.com/StanEM75/champagne-north-america-business-project.git
cd champagne-north-america-business-project
uv venv --python 3.11 .venv
source .venv/bin/activate
uv pip install -r requirements.txt
cd transformation/transfos
dbt --version
dbt deps
```

[requirements.txt](../../requirements.txt) pins dbt Core 1.10.8 and dbt-snowflake 1.10.0. [packages.yml](packages.yml) installs the Snowflake semantic view materialization and the monitoring package. Run all remaining terminal commands from this directory, next to [dbt_project.yml](dbt_project.yml).

## 2. Prepare Snowflake

Use a development database. The build creates or replaces project relations in its target schemas. The examples use an existing warehouse named `COMPUTE_WH` and a dedicated role named `CHAMPAGNE_DBT`. Substitute your warehouse name throughout if it differs.

Have an administrator run the following setup in a Snowsight worksheet. Replace `YOUR_USER` with the Snowflake user identifier. For an existing database or warehouse, the owner or a role with grant privileges may need to issue the grants.

```sql
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS CHAMPAGNE_DBT;

USE ROLE SECURITYADMIN;
GRANT ROLE CHAMPAGNE_DBT TO ROLE SYSADMIN;
GRANT ROLE CHAMPAGNE_DBT TO USER YOUR_USER;

USE ROLE SYSADMIN;
CREATE DATABASE IF NOT EXISTS PROJECT_CHAMPAGNE_RETAILER;
CREATE SCHEMA IF NOT EXISTS PROJECT_CHAMPAGNE_RETAILER.SALES;

USE ROLE SECURITYADMIN;
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE CHAMPAGNE_DBT;
GRANT USAGE, CREATE SCHEMA ON DATABASE PROJECT_CHAMPAGNE_RETAILER TO ROLE CHAMPAGNE_DBT;
GRANT USAGE ON SCHEMA PROJECT_CHAMPAGNE_RETAILER.PUBLIC TO ROLE CHAMPAGNE_DBT;
GRANT USAGE ON SCHEMA PROJECT_CHAMPAGNE_RETAILER.SALES TO ROLE CHAMPAGNE_DBT;
```

The role can create its own output schemas. If those schemas already belong to another role, ask their owner for the required schema and object permissions, or use a fresh target schema prefix in step 4.

## 3. Load the sample data

In Snowsight, use **Load data into a table** with a role that can create tables in `PROJECT_CHAMPAGNE_RETAILER.SALES`. Load each file into a new table named after the file without its extension. Use UTF-8, comma delimiters, double-quoted fields, the first row as headers and empty fields as SQL NULL. Use uppercase column names compatible with unquoted Snowflake identifiers.

| Source file | Target table | Rows | Import checks |
|---|---|---:|---|
| [distributors.csv](../../data/sources/distributors.csv) | DISTRIBUTORS | 2 | Keep distributor IDs as text. |
| [retailers.csv](../../data/sources/retailers.csv) | RETAILERS | 3 | Keep retailer IDs as text. |
| [products_catalog.csv](../../data/sources/products_catalog.csv) | PRODUCTS_CATALOG | 5 | Use VARCHAR for UPC and NUMBER(18,2) for prices. |
| [promotions.csv](../../data/sources/promotions.csv) | PROMOTIONS | 10 | Keep comma-separated SKUs in one PRODUCTS field. |
| [external_events.csv](../../data/sources/external_events.csv) | EXTERNAL_EVENTS | 10 | Preserve fractional impact scores. |
| [market_top_sellers.csv](../../data/sources/market_top_sellers.csv) | MARKET_TOP_SELLERS | 8 | Keep PERIOD as VARCHAR in YYYY-MM format. |
| [logistics_costs.csv](../../data/sources/logistics_costs.csv) | LOGISTICS_COSTS | 4 | Preserve decimal costs, duty rates and exchange rates. |
| [sales.csv](../../data/sources/sales.csv) | SALES | 11 | Use NUMBER(18,2) for UNIT_PRICE and integers for UNITS and DISCOUNT_APPLIED. |

Keep date inputs as VARCHAR so the [date macro](macros/correct_date_format.sql) can parse the original strings. The CSVs are external sources, so `dbt seed` does not load them. On repeat runs, avoid appending the same sample twice.

After loading, grant read access to the existing tables. Repeat this grant if you recreate the source tables.

```sql
USE ROLE SECURITYADMIN;
GRANT SELECT ON ALL TABLES IN SCHEMA PROJECT_CHAMPAGNE_RETAILER.SALES
    TO ROLE CHAMPAGNE_DBT;
```

The source database and schema are fixed in [sources.yml](models/raw/sources.yml). Changing the dbt target alone only changes where dbt writes its outputs.

## 4. Configure the dbt profile

Create `~/.dbt/profiles.yml` or merge the following top-level entry into your existing file. Preserve any other profiles. Keep this file outside Git.

```yaml
transfos:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "{{ env_var('SNOWFLAKE_ACCOUNT') }}"
      user: "{{ env_var('SNOWFLAKE_USER') }}"
      authenticator: oauth_authorization_code
      role: CHAMPAGNE_DBT
      warehouse: COMPUTE_WH
      database: PROJECT_CHAMPAGNE_RETAILER
      schema: PUBLIC
      threads: 4
```

Set these variables in the terminal running dbt. Use the organization and account name separated by a hyphen, without the Snowflake URL. Use the login name of the user who will sign in through the browser.

```bash
export SNOWFLAKE_ACCOUNT='your-org-your-account'
export SNOWFLAKE_USER='your-login-name'
dbt parse
dbt ls --select package:transfos --resource-type model --output name
dbt debug
```

The first two dbt commands check the project locally. Expect **24 project models**. The total in dbt's startup log also includes installed packages. The connection test opens a browser when authentication is required. Sign in with the same account and user, then check for `Connection test: [OK]`. This setup uses [Snowflake OAuth for local applications](https://docs.snowflake.com/en/user-guide/oauth-local-applications).

## 5. Build and test

```bash
dbt build --select package:transfos
```

The package selector keeps the build focused on this project and excludes the monitoring package's account-wide models. With the default schema prefix, expect these objects in `PROJECT_CHAMPAGNE_RETAILER`.

| Schema | Contents |
|---|---|
| PUBLIC_RAW | 8 views that standardize source records |
| PUBLIC_INTERMEDIATE | 11 tables covering sales, dimensions, logistics and relationships |
| PUBLIC_MARTS | 4 tables for sales, seasonality, event comparisons and data quality |
| PUBLIC_SEMANTIC | SEM_SALES, the sales semantic view |
| PUBLIC_DBT_TEST__AUDIT | Results stored by source tests configured with `store_failures` |

For targeted checks or a rebuild of the semantic view after its dependencies exist, use the commands below.

```bash
dbt test --select source:raw
dbt run --select sem_sales
```

## 6. Verify the results

Run this query in a Snowsight worksheet using the build role and warehouse. Keep USD and CAD separate.

```sql
USE ROLE CHAMPAGNE_DBT;
USE WAREHOUSE COMPUTE_WH;

SELECT currency,
       COUNT(DISTINCT transaction_id) AS orders,
       SUM(units_sold) AS bottles,
       SUM(sales_amount) AS sales_amount
FROM PROJECT_CHAMPAGNE_RETAILER.PUBLIC_MARTS.MAR_FCT_SALES
GROUP BY currency
ORDER BY currency;
```

| Currency | Orders | Bottles | Sales amount |
|---|---:|---:|---:|
| CAD | 5 | 36 | 1,980.00 |
| USD | 6 | 33 | 2,000.00 |

Check the same measures through the semantic view. The country breakdown should show 36 bottles in Canada and 33 in the US.

```sql
SELECT * FROM SEMANTIC_VIEW(
    PROJECT_CHAMPAGNE_RETAILER.PUBLIC_SEMANTIC.SEM_SALES
    DIMENSIONS sales.country
    METRICS sales.total_orders, sales.total_units_sold,
            sales.total_sales_usd, sales.total_sales_cad
);
```

If your role also has Cortex Analyst access, select `SEM_SALES` in Snowsight and ask “How many bottles did we sell by country?” Compare the answer with the SQL result. The sample demonstrates the calculations and is too small to establish market trends.

## Troubleshooting

| Symptom | What to check |
|---|---|
| `dbt: command not found` or a stale virtual environment | From this directory, run `source ../../.venv/bin/activate`. If you moved the repository, recreate the virtual environment from the repository root. |
| Missing profile | Check the top-level name `transfos` in `~/.dbt/profiles.yml` and run dbt from the directory containing `dbt_project.yml`. |
| OAuth user mismatch | Compare your browser login with `SNOWFLAKE_USER`. Confirm the account with `SELECT CURRENT_ORGANIZATION_NAME(), CURRENT_ACCOUNT_NAME(), CURRENT_USER();` in Snowsight. |
| Missing package or duplicate package directories | Check the [clean targets](dbt_project.yml) before running `dbt clean` and `dbt deps`. Cleaning removes generated artifacts and installed packages. |
| Insufficient privileges | Check warehouse usage, source table access and permission to create schemas. For an existing semantic schema, check CREATE SEMANTIC VIEW and ownership of existing objects. |
| Source test failure | Inspect the failing test's audit table in `PUBLIC_DBT_TEST__AUDIT` and compare the input with the [source definitions](models/raw/sources.yml). |
