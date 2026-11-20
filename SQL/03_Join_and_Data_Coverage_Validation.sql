-- OLIST E-COMMERCE | SCRIPT 03 OF 03 | JOIN / DATA COVERAGE VALIDATION
-- Purpose: Identify unmatched records across analytical table relationships.
-- Note: Original SQL, join directions, and inline result comments are preserved.
-- The fourth check below tests translation-to-products coverage, not the reverse.

-- ============================================================================
-- STEP 01: PREVIEW ANALYSIS VIEWS
-- Purpose: Inspect the current contents of each dataset before join checks.
-- ============================================================================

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
-- STEP 02: ORDERS → CUSTOMERS MATCH COVERAGE
-- Purpose: Find orders without a corresponding customer_id in customers_analysis.
-- Recorded result: 0 unmatched orders.
-- ============================================================================

-- join customer and orders table check any uninclude data
SELECT *
FROM customers_analysis AS c
RIGHT JOIN orders_analysis AS o
 ON c.customer_id = o.customer_id
WHERE c.customer_id is NULL; -- 0 result

-- ============================================================================
-- STEP 03: ORDER ITEMS → ORDERS MATCH COVERAGE
-- Purpose: Find order-item records with no matching order_id.
-- Recorded result: 0 unmatched order-item rows.
-- ============================================================================

SELECT *
FROM orders_analysis AS o
RIGHT JOIN orderitems_analysis AS oi
	ON o.order_id = oi.order_id
WHERE o.order_id is NULL;-- 0 result

-- ============================================================================
-- STEP 04: ORDER ITEMS → PRODUCTS MATCH COVERAGE
-- Purpose: Find order items whose product_id is absent from product_analysis.
-- Recorded result: 1,604 unmatched order-item rows.
-- ============================================================================

SELECT p.product_id, oi.product_id
FROM product_analysis AS p
RIGHT JOIN orderitems_analysis AS oi
	ON p.product_id = oi.product_id
WHERE p.product_id is NULL;-- 1604 rows null

-- ============================================================================
-- STEP 05: CATEGORY LOOKUP → PRODUCTS MATCH COVERAGE (ORIGINAL CHECK)
-- Purpose: Find translation entries without a matching product category.
-- Important: RIGHT JOIN preserves translation rows, not product rows.
-- Recorded result: 0 unmatched translation rows.
-- ============================================================================

SELECT *
FROM product_analysis AS p
RIGHT JOIN product_category_translation_analysis AS pcta
	ON p.product_category_name = pcta.product_category_name
WHERE p.product_category_name is NULL;-- 0 rows

-- ============================================================================
-- STEP 06: INDIVIDUAL MISSING-PRODUCT SPOT CHECK
-- Purpose: Look up one example of a missing product_id in the staging table.
-- Recorded result from this check: 0 rows.
-- ============================================================================

SELECT *
FROM product_staging
WHERE product_id = '9285d022b4e0e6b7cafc4f587a281fb';

-- ============================================================================
-- STEP 07: SOURCE PRODUCT COVERAGE — COUNTS
-- Purpose: Quantify missing order-item rows and distinct missing product IDs
-- against the source product_staging table.
-- Recorded results: 1,604 order items, 611 distinct product IDs.
-- ============================================================================

SELECT
    COUNT(*) AS unmatched_order_items,
    COUNT(DISTINCT oi.product_id) AS unmatched_unique_products
FROM orderitems_analysis AS oi
LEFT JOIN product_staging AS ps
    ON oi.product_id = ps.product_id
WHERE ps.product_id IS NULL;


-- ============================================================================
-- STEP 08: PRODUCTS → CATEGORY TRANSLATION COVERAGE
-- Purpose: Count products whose category has no matching English translation.
-- Recorded result: 13 product rows without a matching translation.
-- ============================================================================

SELECT
    COUNT(*) AS products_without_translation
FROM product_analysis AS p
LEFT JOIN product_category_translation_analysis AS pcta
    ON p.product_category_name = pcta.product_category_name
WHERE pcta.product_category_name IS NULL;
