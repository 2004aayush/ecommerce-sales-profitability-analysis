
-- ==========================================
-- DATA CLEANING
-- Raw tables will NOT be modified.
-- ==========================================

USE ecommerce;


-- STEP 1: Remove old CLEAN tables only
-- Raw tables are completely safe.

DROP TABLE IF EXISTS order_items_rejected;
DROP TABLE IF EXISTS customers_clean;
DROP TABLE IF EXISTS products_clean;
DROP TABLE IF EXISTS orders_clean;
DROP TABLE IF EXISTS order_items_clean;
DROP TABLE IF EXISTS returns_clean;


-- STEP 2: Create clean tables
-- Structure will be copied from raw tables.

CREATE TABLE customers_clean LIKE customers_raw;
CREATE TABLE products_clean LIKE products_raw;
CREATE TABLE orders_clean LIKE orders_raw;
CREATE TABLE order_items_clean LIKE order_items_raw;
CREATE TABLE returns_clean LIKE returns_raw;

-- Separate table for invalid order items
CREATE TABLE order_items_rejected LIKE order_items_raw;


-- STEP 3: Copy data from RAW to CLEAN tables

INSERT INTO customers_clean
SELECT * FROM customers_raw;

INSERT INTO products_clean
SELECT * FROM products_raw;

-- DISTINCT removes completely identical duplicate rows.
INSERT INTO orders_clean
SELECT DISTINCT * FROM orders_raw;

INSERT INTO returns_clean
SELECT * FROM returns_raw;


-- STEP 4: Clean CUSTOMERS table

-- Remove extra spaces from text columns.
UPDATE customers_clean
SET
    customer_id = TRIM(customer_id),
    customer_name = NULLIF(TRIM(customer_name), ''),
    city = NULLIF(TRIM(city), ''),
    state = NULLIF(TRIM(state), '');

-- Blank states are now NULL.
-- We are NOT guessing missing states from city names.


-- STEP 5: Clean PRODUCTS table

-- Remove extra spaces and standardize category case.
UPDATE products_clean
SET
    product_id = TRIM(product_id),
    product_name = NULLIF(TRIM(product_name), ''),
    category = LOWER(NULLIF(TRIM(category), ''));


-- STEP 6: Clean ORDERS table

UPDATE orders_clean
SET
    order_id = TRIM(order_id),
    customer_id = TRIM(customer_id);

-- order_date and other fields are left unchanged
-- because their exact data types and formats
-- should be checked before converting them.


-- STEP 7: Clean ORDER ITEMS table

-- Clean table mein hi data copy karo
INSERT INTO order_items_clean
SELECT *
FROM order_items_raw
WHERE quantity > 0;

-- Invalid rows ko separate table mein copy karo
INSERT INTO order_items_rejected
SELECT *
FROM order_items_raw
WHERE quantity IS NULL OR quantity <= 0;

-- IDs ko clean table mein trim karo
UPDATE order_items_clean
SET
    order_id = TRIM(order_id),
    product_id = TRIM(product_id);

UPDATE order_items_rejected
SET
    order_id = TRIM(order_id),
    product_id = TRIM(product_id);

-- STEP 8: Clean RETURNS table

UPDATE returns_clean
SET
    return_id = TRIM(return_id),
    order_id = TRIM(order_id),
    return_reason = NULLIF(TRIM(return_reason), '');


-- STEP 9: Verify row counts

SELECT 'customers_raw' AS table_name, COUNT(*) AS total_rows
FROM customers_raw
UNION ALL
SELECT 'customers_clean', COUNT(*)
FROM customers_clean
UNION ALL
SELECT 'products_raw', COUNT(*)
FROM products_raw
UNION ALL
SELECT 'products_clean', COUNT(*)
FROM products_clean
UNION ALL
SELECT 'orders_raw', COUNT(*)
FROM orders_raw
UNION ALL
SELECT 'orders_clean', COUNT(*)
FROM orders_clean
UNION ALL
SELECT 'order_items_raw', COUNT(*)
FROM order_items_raw
UNION ALL
SELECT 'order_items_clean', COUNT(*)
FROM order_items_clean
UNION ALL
SELECT 'order_items_rejected', COUNT(*)
FROM order_items_rejected
UNION ALL
SELECT 'returns_raw', COUNT(*)
FROM returns_raw
UNION ALL
SELECT 'returns_clean', COUNT(*)
FROM returns_clean;


-- STEP 10: Check missing customer values

SELECT *
FROM customers_clean
WHERE customer_id IS NULL
   OR customer_name IS NULL
   OR city IS NULL
   OR state IS NULL;


-- STEP 11: Check duplicate order IDs

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders_clean
GROUP BY order_id
HAVING COUNT(*) > 1;


-- STEP 12: Check invalid quantities in clean table

SELECT *
FROM order_items_clean
WHERE quantity IS NULL OR quantity <= 0;


-- STEP 13: Check category values

SELECT
    category,
    COUNT(*) AS total_products
FROM products_clean
GROUP BY category
ORDER BY category;


-- STEP 14: Check missing discounts

SELECT COUNT(*) AS missing_discount_rows
FROM order_items_clean
WHERE discount_pct IS NULL;


-- STEP 15: Check rejected rows

SELECT *
FROM order_items_rejected;
