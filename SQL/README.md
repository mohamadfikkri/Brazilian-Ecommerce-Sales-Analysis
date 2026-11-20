# Olist E-Commerce — SQL Portfolio

This folder documents the original SQL cleaning, analysis, and data-coverage workflow for the Olist Brazilian e-commerce dataset. Query logic and execution order are preserved; documentation is added as SQL comments.

## Files and run order

1. `01_Data_Cleaning.sql` — inspect five source datasets; create staging tables; check duplicate rows, string/date/number consistency, missing values, and backup/column-renaming operations.
2. `02_Analysis_Views_and_EDA.sql` — create five analysis views, inspect their contents, and answer five business questions: state sales, monthly trends, categories, repeat customers, and category concentration.
3. `03_Join_and_Data_Coverage_Validation.sql` — verify the matching coverage of customers, orders, order items, products, and category translations.
4. `REVIEW_NOTES.md` — separate methodological caveats and Power BI follow-up items. No original SQL has been silently corrected.

## Metric definitions

- **Delivered product sales value:** `SUM(oi.price)` for `order_status = 'delivered'`; excludes freight, and is not verified payment revenue.
- **Distinct orders:** `COUNT(DISTINCT order_id)` when grouping order-item rows.
- **Repeat customer rate:** customers with more than one customer record divided by distinct `customer_unique_id` values; in the original query this is not restricted to delivered orders.
- **Top-five category concentration:** original calculation sums rounded percentage shares for categories with matching product records; reported finding: **40.36%** of category-matched delivered product sales.

## Important

These scripts document an executed learning/analysis workflow. They are not designed as repeatable database migrations: rerunning `CREATE TABLE`, `CREATE VIEW`, or `ALTER TABLE` against existing objects may produce errors. The scripts depend on the original Olist source tables already being imported into MySQL.
