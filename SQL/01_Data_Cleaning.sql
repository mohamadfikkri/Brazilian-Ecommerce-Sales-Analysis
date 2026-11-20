-- OLIST E-COMMERCE | SCRIPT 01 OF 03 | DATA CLEANING
-- Purpose: Preserve the original cleaning workflow with clear dataset sections.
-- Execution note: This is a historical analysis log, not an idempotent rerun script.
-- CREATE TABLE / ALTER TABLE commands can fail if objects already exist.
-- Original SQL statements and inline results are preserved below.

-- Data cleaning

-- 1. Remove Duplicate
-- 2. Standardize the Data
-- 3. Null Values or blank values
-- 4. Remove any column


-- ============================================================================
-- 01  CUSTOMER DATASET
-- Purpose: Inspect source customers, create staging copy, check duplicates, standardization, and null/blank fields.
-- ============================================================================

SELECT *
FROM olist_customers_dataset;
-- Row duplciate check
-- Create duplicate table
CREATE TABLE  customers_staging
LIKE olist_customers_dataset;
INSERT customers_staging
SELECT *
FROM  olist_customers_dataset;
-- check for duplciate row
WITH duplicate_cust_staging AS
(
SELECT *, ROW_NUMBER()OVER(
PARTITION BY customer_id, customer_unique_id, customer_zip_code_prefix,
customer_city, customer_state) as row_num
FROM customers_staging
)
SELECT *
FROM duplicate_cust_staging
WHERE row_num>1; -- result no row duplicate

-- Standardize data
SELECT *
FROM customers_staging;
-- Check for data profiling
DESCRIBE customers_staging;
-- Check for spaces trailing
SELECT 
	SUM(CASE WHEN BINARY customer_id <> BINARY TRIM(customer_id) THEN 1 ELSE 0 END)
    AS id_spaces,
    SUM(CASE WHEN BINARY customer_unique_id <> BINARY TRIM(customer_unique_id) THEN 1
    ELSE 0 END) as unique_id_spaces,
    SUM(CASE WHEN BINARY customer_zip_code_prefix <> TRIM(customer_zip_code_prefix) THEN 1
    ELSE 0 END) as zip_spaces,
    SUM(CASE WHEN BINARY customer_city <> TRIM(customer_city) THEN 1 ELSE 0 END )
    AS city_spaces,
    SUM(CASE WHEN BINARY customer_state <> TRIM(customer_state) THEN 1 ELSE 0 END) 
    AS state_spaces
FROM customers_staging;
-- Check for city and state variations
SELECT COUNT(DISTINCT customer_city) as city, COUNT(DISTINCT BINARY customer_city) as city2
FROM customers_staging;
SELECT COUNT(DISTINCT customer_state) as state, COUNT(DISTINCT BINARY customer_state) as state2
FROM customers_staging;
-- Check for zip code length
SELECT DISTINCT(CHAR_LENGTH(customer_zip_code_prefix))
FROM customers_staging
WHERE customer_zip_code_prefix IS NOT NULL;
-- Check for state capitabization
SELECT 
SUM(CASE WHEN BINARY customer_state <> BINARY UPPER(customer_state) THEN 1 ELSE 0 END)
AS state_case
FROM customers_staging;
SELECT 
SUM(CASE WHEN BINARY customer_city <> BINARY LOWER(customer_city) THEN 1 ELSE 0 END)
AS state_city
FROM customers_staging;

-- Check for null and blank
SELECT 
SUM(CASE WHEN customer_id IS NULL OR customer_id = '' THEN 1 ELSE 0 END) AS customer,
SUM(CASE WHEN customer_unique_id IS NULL OR customer_unique_id = '' THEN 1 ELSE 0 END) AS unique_id,
SUM(CASE WHEN customer_zip_code_prefix IS NULL OR customer_zip_code_prefix = '' THEN 1 ELSE 0 END) AS zip,
SUM(CASE WHEN customer_city IS NULL OR customer_city = '' THEN 1 ELSE 0 END) AS city,
SUM(CASE WHEN customer_state IS NULL OR customer_state = '' THEN 1 ELSE 0 END) AS state
FROM customers_staging;
------------------------------------------------------------------------------------------------------------------------


-- ============================================================================
-- 02  ORDERS DATASET
-- Purpose: Create staging copy, check duplicates/status/date formats, normalize blanks, convert dates in a backup copy, and inspect nulls.
-- ============================================================================

SELECT *
FROM olist_orders_dataset;
-- Row duplciate check
-- Create duplicate table
CREATE TABLE  orders_staging
LIKE olist_orders_dataset;
INSERT orders_staging
SELECT *
FROM  olist_orders_dataset;
-- check for duplciate row
SELECT *
FROM orders_staging;
WITH duplicate_orders_staging AS
(
SELECT *, ROW_NUMBER()OVER(
PARTITION BY order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at,
order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date ) as row_num
FROM orders_staging
)
SELECT *
FROM duplicate_orders_staging
WHERE row_num>1; -- result no row duplicate

-- Standardize data
SELECT *
FROM orders_staging;
DESCRIBE orders_staging;
-- Check for the space trail
SELECT 
SUM(CASE WHEN order_id <> TRIM(order_id) THEN 1 ELSE 0 END) AS order_space,
SUM(CASE WHEN customer_id <> TRIM(customer_id) THEN 1 ELSE 0 END) AS customer_space,
SUM(CASE WHEN order_status <> TRIM(order_status) THEN 1 ELSE 0 END) AS status_space,
SUM(CASE WHEN order_purchase_timestamp <> TRIM(order_purchase_timestamp) THEN 1 ELSE 0 END)
AS  purchase_space,
SUM(CASE WHEN order_approved_at <> TRIM(order_approved_at) THEN 1 ELSE 0 END) AS approved_space,
SUM(CASE WHEN order_delivered_carrier_date <> TRIM(order_delivered_carrier_date) THEN 1 ELSE 0
END) AS carrier_space,
SUM(CASE WHEN order_delivered_customer_date <> TRIM(order_delivered_customer_date) THEN 1
ELSE 0 END) AS customer_space,
SUM(CASE WHEN order_estimated_delivery_date <> TRIM(order_estimated_delivery_date) THEN 1
ELSE 0 END) AS delivery_space 
FROM orders_staging; -- no extra space
-- Check for order status variation
SELECT DISTINCT(order_status)
FROM orders_staging;
-- Test convert to see any cchanges from the original date
SELECT 
order_purchase_timestamp,
STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s') AS converted_datetime
FROM orders_staging
LIMIT 10;
-- Check date validation all records
SELECT  COUNT(*) AS invalid_dates
FROM orders_staging
WHERE order_purchase_timestamp IS NOT NULL
AND STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s') IS NULL; -- 0 invalid date
SELECT  COUNT(*) AS invalid_dates
FROM orders_staging
WHERE order_approved_at IS NOT NULL
AND STR_TO_DATE(order_approved_at, '%Y-%m-%d %H:%i:%s') IS NULL; -- 160 invalid date
SELECT  COUNT(*) AS invalid_dates
FROM orders_staging
WHERE order_delivered_carrier_date IS NOT NULL
AND STR_TO_DATE(order_delivered_carrier_date, '%Y-%m-%d %H:%i:%s') IS NULL; -- 1783 invalid date
SELECT  COUNT(*) AS invalid_dates
FROM orders_staging
WHERE order_delivered_customer_date IS NOT NULL
AND STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s') IS NULL; -- 2965 invalid date
SELECT  COUNT(*) AS invalid_dates
FROM orders_staging
WHERE order_estimated_delivery_date IS NOT NULL
AND STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s') IS NULL; -- 0 invalid date
-- Check for validate blank values
SELECT 
SUM(CASE WHEN  TRIM(order_approved_at)= '' THEN 1 ELSE 0 END) AS approved_blanks,
SUM(CASE WHEN  TRIM(order_delivered_carrier_date)= '' THEN 1 ELSE 0 END) AS carrier_blanks,
SUM(CASE WHEN  TRIM(order_delivered_customer_date)= '' THEN 1 ELSE 0 END) AS customer_blanks
FROM orders_staging;
-- convert blank to NULL
UPDATE orders_staging
SET
 order_approved_at = NULLIF(TRIM(order_approved_at),''),
 order_delivered_carrier_date = NULLIF(TRIM(order_delivered_carrier_date),''),
 order_delivered_customer_date = NULLIF(TRIM(order_delivered_customer_date),'');
-- Verify NULL update
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(order_approved_at) AS approved_nulls,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS carrier_nulls,
    COUNT(*) - COUNT(order_delivered_customer_date) AS delivery_nulls
FROM orders_staging;

CREATE TABLE orders_staging_backup
LIKE orders_staging;
INSERT INTO orders_staging_backup
SELECT *
FROM orders_staging;
-- change datatype form text to datetime
ALTER TABLE orders_staging_backup
MODIFY COLUMN order_purchase_timestamp DATETIME,
MODIFY COLUMN order_approved_at DATETIME NULL,
MODIFY COLUMN order_delivered_carrier_date DATETIME NULL,
MODIFY COLUMN order_delivered_customer_date DATETIME NULL,
MODIFY COLUMN order_estimated_delivery_date DATETIME;
-- Check updated datatype
DESCRIBE orders_staging_backup;
-- Check preserve missing values 
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(order_approved_at) AS approved_nulls,
    COUNT(*) - COUNT(order_delivered_carrier_date) AS carrier_nulls,
    COUNT(*) - COUNT(order_delivered_customer_date) AS delivery_nulls
FROM orders_staging_backup;

-- Check for null and blank
SELECT
SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS id,
SUM(CASE WHEN customer_id IS NULL OR customer_id = '' THEN 1 ELSE 0 END) AS customer,
SUM(CASE WHEN order_status IS NULL OR order_status = '' THEN 1 ELSE 0 END) AS status_,
SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END) AS purchase,
SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS approved,
SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS carrier,
SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS delivered,
SUM(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 ELSE 0 END) AS estimated
FROM orders_staging_backup;

SELECT order_status, COUNT(*) AS total_null
FROM orders_staging_backup
WHERE order_delivered_customer_date IS NULL
GROUP BY order_status;
--------------------------------------------------------------------------------------------------------------------------


-- ============================================================================
-- 03  ORDER ITEMS DATASET
-- Purpose: Stage order items, check duplicate/format issues, convert date and currency data types, and verify values.
-- ============================================================================

SELECT *
FROM olist_order_items_dataset;
-- Row duplciate check
-- Create duplicate table
CREATE TABLE  orderitems_staging
LIKE olist_order_items_dataset;
INSERT orderitems_staging
SELECT *
FROM  olist_order_items_dataset;
-- check for duplciate row
SELECT *
FROM orderitems_staging;
WITH duplicate_orderitems_staging AS
(
SELECT *, ROW_NUMBER()OVER(
PARTITION BY order_id, order_item_id, product_id, seller_id,
shipping_limit_date, price, freight_value ) as row_num
FROM orderitems_staging
)
SELECT *
FROM duplicate_orderitems_staging
WHERE row_num>1; -- result no row duplicate

-- Standardize data
DESCRIBE orderitems_staging;
SELECT *
FROM orderitems_staging;
-- Check for space trail
SELECT 
SUM(CASE WHEN CHAR_LENGTH(order_id) <> CHAR_LENGTH(TRIM(order_id)) THEN 1 ELSE 0 END) AS id_space,
SUM(CASE WHEN CHAR_LENGTH(product_id) <> CHAR_LENGTH(TRIM(product_id)) THEN 1 ELSE 0 END) AS product_space,
SUM(CASE WHEN CHAR_LENGTH(seller_id) <> CHAR_LENGTH(TRIM(seller_id)) THEN 1 ELSE 0 END) AS seller_space,
SUM(CASE WHEN CHAR_LENGTH(shipping_limit_date) <> CHAR_LENGTH(TRIM(shipping_limit_date)) THEN 1 ELSE 0 END) AS shipping_space
FROM orderitems_staging;
-- Check order item id range
SELECT DISTINCT(order_item_id)
FROM orderitems_staging;
-- Check and validate date format
SELECT shipping_limit_date, STR_TO_DATE(shipping_limit_date, '%Y-%m-%d %H:%i:%s') AS limit_date
FROM orderitems_staging;
SELECT COUNT(*) AS invalid_date
FROM orderitems_staging
WHERE shipping_limit_date IS NOT NULL
AND STR_TO_DATE(shipping_limit_date, '%Y-%m-%d %H:%i:%s') IS NULL; -- 0 invalidate dates
SELECT
COUNT(*) AS total_rows,
SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END) AS null_values,
SUM(CASE WHEN shipping_limit_date ='' THEN 1 ELSE 0 END) AS blank_values
FROM orderitems_staging;
-- Create orderitems staging backup
CREATE TABLE orderitems_staging_backup
LIKE orderitems_staging;
INSERT INTO orderitems_staging_backup
SELECT *
FROM orderitems_staging;
SELECT *
FROM orderitems_staging_backup;
-- Change the date dataype and verify
ALTER TABLE orderitems_staging
MODIFY COLUMN shipping_limit_date DATETIME;
DESCRIBE orderitems_staging;
SELECT COUNT(*)
FROM orderitems_staging;	
-- Check for the prize and freight value and range
SELECT MAX(price), MIN(price), MAX(freight_value), MIN(freight_value)
FROM orderitems_staging;
SELECT COUNT(*)
FROM orderitems_staging
WHERE ABS((price *100) -ROUND(price *100)) > 0.000001;
SELECT COUNT(*)
FROM orderitems_staging
WHERE ABS((freight_value *100) -ROUND(freight_value *100)) > 0.000001;
-- convert price and freight value datatype
ALTER TABLE orderitems_staging
MODIFY COLUMN price DECIMAL(12,2),
MODIFY COLUMN freight_value DECIMAL(12,2);
DESCRIBE orderitems_staging;
SELECT *
FROM orderitems_staging;
SELECT 
(SELECT SUM(price) FROM orderitems_staging)-(SELECT SUM(price) FROM orderitems_staging_backup) as differece_price,
(SELECT SUM(freight_value) FROM orderitems_staging)-(SELECT SUM(freight_value) FROM orderitems_staging_backup) as differece_freight;

-- Check for null and blank
SELECT 
SUM(CASE WHEN order_id IS NULL OR order_id = '' THEN 1 ELSE 0 END) AS id,
SUM(CASE WHEN order_item_id IS NULL THEN 1 ELSE 0 END) AS item,
SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) AS product,
SUM(CASE WHEN seller_id IS NULL OR seller_id = '' THEN 1 ELSE 0 END) AS seller,
SUM(CASE WHEN shipping_limit_date IS NULL THEN 1 ELSE 0 END) AS shipping,
SUM(CASE WHEN price IS NULL  THEN 1 ELSE 0 END) AS price,
SUM(CASE WHEN freight_value IS NULL  THEN 1 ELSE 0 END) AS freight 
FROM orderitems_staging;
------------------------------------------------------------------------------------------------------------------


-- ============================================================================
-- 04  PRODUCTS DATASET
-- Purpose: Stage products, check duplicates, profile field ranges, and inspect missing values.
-- ============================================================================

SELECT *
FROM olist_products_dataset;
CREATE TABLE  product_staging
LIKE olist_products_dataset;
INSERT product_staging
SELECT *
FROM  olist_products_dataset;
-- check for duplciate row
SELECT *
FROM product_staging;
WITH duplicate_product_staging AS
(
SELECT *, ROW_NUMBER()OVER(
PARTITION BY product_id, product_category_name, product_name_lenght, product_description_lenght, product_photos_qty,
product_weight_g, product_length_cm, product_height_cm, product_width_cm) AS row_num
FROM product_staging
)
SELECT *
FROM duplicate_product_staging
WHERE row_num>1; -- result no row duplicate

DESCRIBE product_staging;
SELECT 
SUM(CASE WHEN CHAR_LENGTH(product_id) <> CHAR_LENGTH(TRIM(product_id)) THEN 1 ELSE 0 END)
AS product_space,
SUM(CASE WHEN CHAR_LENGTH(product_category_name) <> CHAR_LENGTH(TRIM(product_category_name))
THEN 1 ELSE 0 END) AS category_space
FROM product_staging;

SELECT MAX(product_name_lenght),MIN(product_name_lenght),
MAX(product_description_lenght), MIN(product_description_lenght),
MAX(product_photos_qty), MIN(product_photos_qty),
MAX(product_weight_g), MIN(product_weight_g),
MAX(product_length_cm), MIN(product_length_cm),
MAX(product_height_cm), MIN(product_height_cm),
MAX(product_width_cm), MIN(product_width_cm) 
FROM product_staging;

-- Check for null and blank
SELECT 
SUM(CASE WHEN product_id IS NULL OR product_id = '' THEN 1 ELSE 0 END) AS product,
SUM(CASE WHEN product_category_name IS NULL OR product_category_name= '' THEN 1 ELSE 0 END) AS category,
SUM(CASE WHEN product_name_lenght IS NULL THEN 1 ELSE 0 END) AS namelength,
SUM(CASE WHEN product_description_lenght IS NULL THEN 1 ELSE 0 END) AS descriptionl,
SUM(CASE WHEN product_photos_qty IS NULL THEN 1 ELSE 0 END) AS photos,
SUM(CASE WHEN product_weight_g IS NULL  THEN 1 ELSE 0 END) AS weight,
SUM(CASE WHEN product_length_cm IS NULL  THEN 1 ELSE 0 END) AS length,
SUM(CASE WHEN product_height_cm IS NULL  THEN 1 ELSE 0 END) AS height,
SUM(CASE WHEN product_width_cm IS NULL  THEN 1 ELSE 0 END) AS width 
FROM product_staging;
DESCRIBE product_staging;
---------------------------------------------------------------------------------------------------------


-- ============================================================================
-- 05  PRODUCT CATEGORY TRANSLATION
-- Purpose: Inspect category lookup, check duplicates/spaces, back up the original, and rename the imported column.
-- ============================================================================

SELECT *
FROM product_category_name_translation;

WITH duplicate_name_translation AS
(
	SELECT *, ROW_NUMBER()OVER(
    PARTITION BY ï»¿product_category_name, product_category_name_english) AS row_num
    FROM product_category_name_translation
)
SELECT *
FROM duplicate_name_translation
WHERE row_num > 1;

DESCRIBE product_category_name_translation;
SELECT 
SUM(CASE WHEN CHAR_LENGTH(ï»¿product_category_name) <> CHAR_LENGTH(TRIM(ï»¿product_category_name))
THEN 1 ELSE 0 END) AS oriname_space,
SUM(CASE WHEN CHAR_LENGTH(product_category_name_english) <> CHAR_LENGTH(TRIM(product_category_name_english))
 THEN 1 ELSE 0 END) AS engname_space
FROM product_category_name_translation;

CREATE TABLE product_category_name_translation_backup
LIKE product_category_name_translation;
INSERT INTO product_category_name_translation_backup
SELECT *
FROM product_category_name_translation;

SELECT *
FROM product_category_name_translation_backup;
-- Rename column 
ALTER TABLE product_category_name_translation
RENAME COLUMN ï»¿product_category_name TO product_category_name;
DESCRIBE product_category_name_translation;
