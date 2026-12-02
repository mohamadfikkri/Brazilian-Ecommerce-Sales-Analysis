# Brazilian E-Commerce Sales & Customer Behaviour Analysis

A data analyst portfolio project using **MySQL and Power BI** to examine sales performance, product categories and customer purchase frequency in the Olist Brazilian e-commerce dataset.

## Dashboard

![Power BI dashboard](dashboard.png)

The editable Power BI report is in [`PowerBI_Dashboard/brazilliance_ecommerce_dashboard.pbix`](PowerBI_Dashboard/brazilliance_ecommerce_dashboard.pbix). The PDF export is in the same directory.

## Validated headline metrics

| Metric | Value |
|---|---:|
| Delivered-order product sales | R$13,221,498.11 |
| Delivered orders | 96,478 |
| Average order value | R$137.04 |
| Repeat customer rate | 3.12% |
| Top five category contribution to all delivered-order product sales | 39.83% |

## Business questions

1. Where are delivered-order product sales concentrated geographically?
2. How do delivered-order product sales vary by month?
3. Which product categories lead in sales value?
4. How common are repeat customers and how frequently do they order?
5. What share of Delivered-order product sales comes from the five leading categories?

## Data workflow

1. **Cleaning** — inspected duplicates, string formatting, missing values and datatypes; used staging tables and backups.
2. **Analysis views** — created five reporting views: customers, orders, order items, products and category translations.
3. **SQL EDA** — investigated the five business questions using joins, CTEs, aggregation and `LAG()`.
4. **Join validation** — documented missing product and translation records.
5. **Power BI** — imported the views; created table relationships, DAX measures, charts, and a customer order-frequency slicer.
6. **Reconciliation** — compared Power BI KPI values against SQL results and reconciled the top-five category share.

## Main findings

- SP had the highest delivered-order product sales, followed by RJ and MG.
- The five leading categories generated **R$5,266,320.62** in delivered-order product sales.
- **2,997 of 96,096** unique customers were repeat customers (**3.12%**); **91.59%** of repeat customers placed exactly two recorded orders.
- Top-five contribution is **39.83% of all Delivered-order product sales**, compared with **40.36% of category-matched sales** in the original SQL analysis.

## Important definitions and limitations

- Delivered-order product sales are `SUM(price)` for `delivered` orders, excluding freight; this is **not payment-reconciled accounting revenue**.
- Repeat-customer analysis uses **all recorded orders**, not delivered orders only.
- SQL validation found **1,604 unmatched order-item rows** involving **611 distinct product IDs**, plus **13 product rows lacking a matching translation**. Counts were checked across all order statuses.
- The named-category breakdown excludes unmatched categories; total delivered-order product sales and the Top 5 percentage denominator retain all delivered-order item sales. Do not sum category-order counts as unique marketplace orders, because one order can include multiple categories.
- Full methodology and caveats are in [`SQL/REVIEW_NOTES.md`](SQL/REVIEW_NOTES.md) and the portfolio case study.

## Repository structure

```text
PowerBI_Dashboard/                Editable PBIX and exported PDF
SQL/                              3 documented SQL scripts and notes
dashboard.png                     Dashboard preview
Brazilian_Ecommerce_Case_Study.docx  Detailed project write-up
README.md                         This file
```

## Tools

MySQL Workbench · SQL · Power BI Desktop · DAX · Power Query

## Reproducing the work

Import the Olist source tables into MySQL, then review `SQL/01_Data_Cleaning.sql` and `SQL/02_Analysis_Views_and_EDA.sql` in order. **The SQL scripts preserve the original analysis workflow; they are not idempotent migrations** and may require adjustment if objects already exist. Power BI's imported MySQL connection must be updated for a different machine.



## Dataset Source

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, available on Kaggle. **Source:** [Olist Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) The analysis uses five datasets covering customers, orders, order items, products, and product category translations. The original CSV files are not included in this repository. They can be downloaded from the source above.
  
