-- OLIST E-COMMERCE | SCRIPT 02 OF 03 | ANALYSIS VIEWS & EDA
-- Purpose: Build five analysis views and answer the project's five business questions.
-- Note: Original queries, order, filters and calculations are preserved.
-- Sales terminology: SUM(order-item price) for delivered orders; freight excluded.

-- ============================================================================
-- STEP 01: CREATE ANALYSIS-READY VIEWS
-- Purpose: Select the relevant columns from staging data for analysis.
-- The SELECT * queries inspect source tables; COUNT(*) queries verify view row totals.
-- ============================================================================

-- 01A: Customer identity and location
SELECT *
FROM customers_staging;
CREATE VIEW customers_analysis AS
SELECT customer_id, customer_unique_id, customer_state
From customers_staging;
SELECT COUNT(*)
FROM customers_analysis;

-- 01B: Order identity, customer linkage, status, and purchase timestamp
SELECT *
FROM orders_staging_backup;
CREATE VIEW orders_analysis AS
SELECT order_id, customer_id, order_status, order_purchase_timestamp
FROM orders_staging_backup;
SELECT COUNT(*)
FROM orders_analysis;

-- 01C: Order-item identifiers and product price
SELECT *
FROM orderitems_staging;
CREATE VIEW orderitems_analysis AS
SELECT order_id, order_item_id, product_id, price
FROM orderitems_staging;
SELECT COUNT(*)
FROM orderitems_analysis;

-- 01D: Product identity and original category
SELECT *
FROM product_staging;
CREATE VIEW product_analysis AS
SELECT product_id, product_category_name
FROM product_staging;
SELECT COUNT(*)
FROM product_analysis;

-- 01E: Original category to English category-name mapping
SELECT* 
FROM product_category_name_translation;
CREATE VIEW product_category_translation_analysis AS
SELECT product_category_name, product_category_name_english
FROM product_category_name_translation;
SELECT COUNT(*)
FROM product_category_translation_analysis;

-- ============================================================================
-- STEP 02: INSPECT ANALYSIS VIEWS
-- Purpose: Preview data available for the business-question queries.
-- ============================================================================

-- Exploratory Data Analysis (EDA)

SELECT *
FROM customers_analysis;
SELECT *
FROM orders_analysis;
SELECT *
FROM orderitems_analysis;
SELECT *
FROM product_analysis;
SELECT *
FROM product_category_translation_analysis;


-- ============================================================================
-- STEP 03: CATEGORY SALES CONCENTRATION — TOP FIVE SHARE
-- Purpose: Calculate each known category's share of matched delivered-item sales,
-- then sum the five highest category shares.
-- Finding from analysis: 40.36% (rounded category shares).
-- Limitation: INNER JOIN excludes order items with no matching product.
-- ============================================================================

-- Product wtih highest sales list
WITH product_sales_list AS
(
SELECT p.product_category_name, oi.order_id, oi.price
FROM orders_analysis AS o
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
JOIN product_analysis AS p
	ON oi.product_id = p.product_id
WHERE order_status = 'delivered'
),
product_sales_list2 AS
(
SELECT product_category_name,
COUNT(DISTINCT order_id) AS total_order,
SUM(price) AS total_sales,
ROUND((SUM(price)/(SELECT SUM(price) FROM product_sales_list))*100,2) AS sales_percentage
FROM product_sales_list
GROUP BY product_category_name
ORDER BY total_sales DESC
)
SELECT SUM(sales_percentage) AS top_5
FROM 
(SELECT sales_percentage
 FROM product_sales_list2
 ORDER BY total_sales DESC
 LIMIT 5) AS top5;


-- ============================================================================
-- STEP 04: REPEAT CUSTOMER ANALYSIS
-- Purpose: Explore order frequency per customer_unique_id and compute repeat rate.
-- Note: These queries use customer records without filtering by order status.
-- ============================================================================

-- repeated customer percentage
SELECT
(SELECT COUNT(DISTINCT customer_id) 
FROM customers_analysis) AS total_order,
(SELECT COUNT(DISTINCT customer_unique_id)
FROM customers_analysis) AS total_unique;

-- 04A: Frequency distribution among customers with more than one record.
WITH order_frequency_list AS
(
SELECT customer_unique_id, COUNT(customer_id) AS order_frequency
FROM customers_analysis
GROUP BY customer_unique_id
HAVING order_frequency > 1
)
SELECT order_frequency, COUNT(*) AS total_unique_customer,
ROUND((COUNT(*) /(SELECT COUNT(*) FROM order_frequency_list)*100), 2) AS repeated_percentage
FROM order_frequency_list
GROUP BY order_frequency
ORDER BY repeated_percentage DESC;

-- 04B: Overall share of unique customers with multiple customer records.
WITH order_frequency_list AS
(
SELECT customer_unique_id, COUNT(customer_id) AS order_frequency
FROM customers_analysis
GROUP BY customer_unique_id
)
SELECT
COUNT(*) AS total_unique_customer,
SUM(CASE WHEN order_frequency > 1 THEN 1 ELSE 0 END) AS customer_order_more1,
ROUND((SUM(CASE WHEN order_frequency > 1 THEN 1 ELSE 0 END)/COUNT(*))*100, 2)
AS repeated_percentage
FROM  order_frequency_list;


-- ============================================================================
-- STEP 05: TOP PRODUCT CATEGORIES BY SALES VALUE
-- Purpose: Rank the five categories with the highest matched delivered-item sales.
-- ============================================================================

-- Product wtih highest sales list
WITH product_sales_list AS
(
SELECT p.product_category_name, oi.order_id, oi.price
FROM orders_analysis AS o
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
JOIN product_analysis AS p
	ON oi.product_id = p.product_id
WHERE order_status = 'delivered'
)
SELECT product_category_name,
COUNT(DISTINCT order_id) AS total_order,
SUM(price) AS total_sales
FROM product_sales_list
GROUP BY product_category_name
ORDER BY total_sales DESC
LIMIT 5;

-- ============================================================================
-- STEP 06: SALES PERFORMANCE BY CUSTOMER STATE
-- Purpose: Compare delivered sales value, distinct order volume, and average
-- product value per order for the three highest-ranked states on each metric.
-- ============================================================================

-- Check market revnue 
-- by total state revenue
SELECT c.customer_state,
SUM(oi.price) AS state_revenue
FROM customers_analysis AS c
JOIN orders_analysis AS o
	ON c.customer_id = o.customer_id
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
WHERE order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY state_revenue DESC
LIMIT 3;

-- by state total order
SELECT c.customer_state,
COUNT(DISTINCT o.order_id) AS state_total_order
FROM customers_analysis AS c
JOIN orders_analysis AS o
	ON c.customer_id = o.customer_id
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
WHERE order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY state_total_order DESC
LIMIT 3;

-- by average value per order
SELECT c.customer_state,
ROUND(SUM(oi.price)/COUNT(DISTINCT o.order_id), 2) AS average_value_per_order
FROM customers_analysis AS c
JOIN orders_analysis AS o
	ON c.customer_id = o.customer_id
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
WHERE order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_value_per_order DESC
LIMIT 3;

-- ============================================================================
-- STEP 07: MONTHLY SALES TREND AND MONTH-ON-MONTH DECREASES
-- Purpose: Aggregate delivered-item sales by purchase year/month and use LAG()
-- to identify months whose sales declined from the immediately previous month.
-- ============================================================================

-- Monthly sales trend

WITH monthly_sales_list AS
(
SELECT  YEAR(o.order_purchase_timestamp) AS years, 
MONTH(o.order_purchase_timestamp) AS months,
SUM(oi.price) AS monthly_sale
FROM customers_analysis AS c
JOIN orders_analysis AS o
	ON c.customer_id = o.customer_id
JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
WHERE order_status = 'delivered'
GROUP BY years, months
ORDER BY years ASC, months ASC
),
monthly_sales_trend AS
(
SELECT *,
(monthly_sale - LAG(monthly_sale)OVER(ORDER BY years, months)) AS diff_from_previous 
FROM monthly_sales_list
)
SELECT *
FROM monthly_sales_trend
WHERE diff_from_previous < 0 ;
