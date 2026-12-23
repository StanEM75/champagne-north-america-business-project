# Champagne North America — Business Analytics

![Project Image](https://img-3.journaldesfemmes.fr/3B37Y-OvZSFN2LzQvhmANAakuMk=/1500x/smart/b127cd46868e4e0bac10211eaba038cc/ccmcms-jdf/27988869.jpg)

## Overview

This project uses synthetic sales data to explore how a French champagne retailer could adapt its product range in the United States and Canada. A dbt pipeline transforms the data in Snowflake and exposes sales metrics to Cortex Analyst.

## Key Recommendations

These [11 synthetic orders](data/outputs/marts_fct_sales.csv) suggest two pilots to validate with real sales data.

- **Canada - Test a wider half-bottle range.** The 375 ml rosé accounted for 25 of 36 bottles sold. Offer a second cuvée in the same size to see whether demand follows the format or the wine.
- **United States - Pilot magnums for special occasions.** Four magnums accounted for 24% of US volume. Compare sales and gross margin per litre on event weekends with those on regular weekends.

## Tech Stack

| Technology | Role in the project |
|---|---|
| ![Snowflake](https://img.shields.io/badge/Snowflake-147DA7?style=flat&logo=snowflake&logoColor=white) | Stores the eight source tables and runs the SQL transformations. |
| <img src="https://cdn.jsdelivr.net/npm/simple-icons@v14/icons/dbt.svg" alt="dbt" width="20" height="20"> ![dbt Core](https://img.shields.io/badge/dbt%20Core-C94D30?style=flat) ![dbt-snowflake](https://img.shields.io/badge/dbt--snowflake-147DA7?style=flat&logo=snowflake&logoColor=white) | Build models in dependency order and run data quality tests. |
| ![SQL](https://img.shields.io/badge/SQL-147DA7?style=flat&logo=snowflake&logoColor=white) ![Jinja](https://img.shields.io/badge/Jinja-B41717?style=flat&logo=jinja&logoColor=white) | Calculate sales and logistics metrics and reuse logic across models. |
| ![YAML](https://img.shields.io/badge/YAML-A80030?style=flat&logo=yaml&logoColor=white) | Defines source tables, model documentation and test configuration. |
| ![Snowflake Semantic Views](https://img.shields.io/badge/Snowflake%20Semantic%20Views-147DA7?style=flat&logo=snowflake&logoColor=white) | Define sales metrics and relationships in [SEM_SALES](transformation/transfos/models/semantic/sem_sales.sql). |
| ![Cortex Analyst](https://img.shields.io/badge/Cortex%20Analyst-147DA7?style=flat&logo=snowflake&logoColor=white) | Uses the semantic view to answer questions about sales in natural language. |
| ![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white) | Runs dbt Core and the Snowflake adapter with the versions in [requirements.txt](requirements.txt). |

## Business Context

A French champagne retailer is expanding into the United States and Canada but faces several challenges:

- Limited visibility into sales performance across distributors.
- Incomplete and inconsistent commercial data.
- Limited understanding of local consumer preferences and seasonal demand.
- Logistics costs and distribution constraints affecting profitability.

The objective is to use data analytics to identify opportunities for improving sales performance and adapting the product offering to North American markets.

## Business Objectives

- **Sales performance:** Analyze sales trends across products, distributors and markets.
- **Seasonality:** Identify recurring events and periods associated with higher demand.
- **Market adaptation:** Understand product preferences and competitor trends.
- **Data quality:** Standardize fragmented datasets and improve data reliability.
- **Logistics:** Explore cost drivers and opportunities for supply chain optimization.

## Data Sources

The project uses synthetic datasets representing a champagne retailer operating in North America.

| Dataset | Purpose |
|---|---|
| **Sales** | 11 sample transactions in the United States and Canada (2024–2025) |
| **Product Catalog** | Champagne products, categories and pricing |
| **Distributors & Retailers** | North American distribution network |
| **Promotions** | Historical promotional campaigns |
| **External Events** | Holidays, festivals and events potentially influencing demand |
| **Market Top Sellers** | Proxy data describing competing products and market trends |
| **Logistics Costs** | Transport costs, transit times and duty rates by shipment leg |

## Data Pipeline Architecture

1. Load the [eight synthetic CSV files](data/sources/) into the Snowflake tables declared in [sources.yml](transformation/transfos/models/raw/sources.yml).
2. Run dbt to validate the sources, transform records and build the analytical tables.
3. Review the [sample outputs](data/outputs/) or query the sales metrics through Cortex Analyst using the deployed semantic view.

## Data Modeling

| Layer | Purpose |
|---|---|
| [Raw](transformation/transfos/models/raw/) | Standardize source fields, parse dates and remove exact duplicates from sales. |
| [Intermediate](transformation/transfos/models/intermediate/) | Calculate line amounts and volumes, check promotion eligibility and normalize logistics costs. |
| [Marts](transformation/transfos/models/marts/) | Report sales, seasonality, event comparisons and data quality indicators. |
| [Semantic](transformation/transfos/models/semantic/) | Connect sales to products, distributors and retailers. Keep USD and CAD sales in separate metrics. |

## Project Structure

- [Business objectives](documentation/Business_Objectives.md) and [interview questions](documentation/Interview_Questions.md) describe the business requirements.
- [Source CSVs](data/sources/) and [sample mart exports](data/outputs/) show the inputs and results.
- [dbt models](transformation/transfos/models/) and [macros](transformation/transfos/macros/) contain the transformation logic.
- [dbt_project.yml](transformation/transfos/dbt_project.yml) configures the layers and [packages.yml](transformation/transfos/packages.yml) lists the dbt packages.

*Personal project focused on analytics engineering, dbt, data quality and business intelligence in the North American market.*
