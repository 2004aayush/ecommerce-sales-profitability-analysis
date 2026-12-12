-- =====================================
-- CHECK DATA QUALITY
-- =====================================
use ecommerce ;
-- Total Rows CHECK

SELECT 'customers_raw' AS table_name, COUNT(*) AS total_rows
FROM customers_raw
UNION ALL
SELECT 'order_items_raw', COUNT(*) FROM order_items_raw
UNION ALL
SELECT 'orders_raw' , COUNT(*) FROM orders_raw
UNION ALL
SELECT 'products_raw' ,COUNT(*) FROM products_raw
UNION ALL
SELECT 'return_raw' , COUNT(*) FROM returns_raw ;


-- Identify NULL VALUES

-- Check NULL values in customers_raw
SELECT
    COUNT(CASE WHEN customer_id IS NULL THEN 1 END) AS missing_customer_id,
    COUNT(CASE WHEN customer_name IS NULL THEN 1 END) AS missing_customer_name,
    COUNT(CASE WHEN city IS NULL THEN 1 END) AS missing_city,
    COUNT(CASE WHEN state IS NULL THEN 1 END) AS missing_state,
    COUNT(CASE WHEN signup_date IS NULL THEN 1 END) AS missing_signup_date
FROM customers_raw;

-- Check NULL VALUES in order_items_raw
SELECT 
	COUNT(CASE WHEN order_id IS NULL THEN 1 END ) AS order_id,
	COUNT(CASE WHEN product_id IS NULL THEN 1 END) AS product_id,
	COUNT(CASE WHEN quantity IS NULL THEN 1 END) AS quantity,
	COUNT(CASE WHEN selling_price IS NULL THEN 1 END) AS selling_price,
	COUNT(CASE WHEN discount_pct IS NULL THEN 1 END) as discount_pct
FROM order_items_raw;

-- CHECK NULL VALUES IN orders_raw
SELECT
	COUNT(CASE WHEN order_id IS NULL THEN 1 END ) AS orders_id,
	COUNT(CASE WHEN customer_id IS NULL THEN 1 END ) AS customer_id,
	COUNT(CASE WHEN order_date IS NULL THEN 1 END ) AS orders_date
FROM orders_raw;

-- CHECK NULL VALUES in products_raw
SELECT
	COUNT(CASE WHEN product_id IS NULL  THEN 1 END ) AS product_id,
	COUNT(CASE WHEN product_name IS NULL  THEN 1 END ) AS product_name,
	COUNT(CASE WHEN category IS NULL THEN 1 END ) AS category,
	COUNT(CASE WHEN cost_price IS NULL THEN 1 END ) AS cost_price,
	COUNT(CASE WHEN list_price IS NULL THEN 1 END ) AS list_price
FROM products_raw;

-- CHECK NULL VALUES in returns_raw
SELECT
	COUNT(CASE WHEN return_id IS NULL THEN 1 END ) AS return_id,
	COUNT(CASE WHEN order_id IS NULL THEN 1 END ) AS order_id,
	COUNT(CASE WHEN return_date IS NULL THEN 1 END ) AS  return_date,
	COUNT(CASE WHEN return_reason IS NULL THEN 1 END ) AS return_reason
FROM returns_raw;


-- CHECK Duplicate VALUES

SELECT customer_id , COUNT(*) AS OCCURRENCES
FROM customers_raw
GROUP BY customer_id 
HAVING COUNT(*) > 1;

SELECT order_id , COUNT(*) AS OCCURRENCES 
FROM orders_raw
GROUP BY order_id
HAVING COUNT(*)>1;

SELECT product_id , COUNT(*) AS OCCURRENCES
FROM products_raw
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT return_id , COUNT(*) AS OCCURRENCES
FROM returns_raw
GROUP BY return_id
HAVING COUNT(*) > 1;


-- CHECK INVALID VALUES

SELECT * FROM order_items_raw
	WHERE quantity <=0 OR 
	selling_price <=0 ;
	
SELECT * FROM products_raw 
	WHERE cost_price <=0 OR
	list_price <=0;
	

-- Check inconsistent product categories

SELECT category  , COUNT(DISTINCT category) AS COUNT FROM products_raw
	GROUP BY lower(trim(category))
	HAVING COUNT(DISTINCT category)>1;
	
-- CHECK Referential integrity

SELECT orders_raw.* FROM orders_raw 
	LEFT JOIN customers_raw
	ON orders_raw.customer_id=customers_raw.customer_id
	WHERE customers_raw.customer_id IS NULL;
	
SELECT order_items_raw.* FROM order_items_raw
	LEFT JOIN products_raw
	ON order_items_raw.product_id=products_raw.product_id
	WHERE products_raw.product_id IS NULL;
	
SELECT order_items_raw.* FROM order_items_raw
	LEFT JOIN orders_raw
	ON order_items_raw.order_id = orders_raw.order_id
	WHERE orders_raw.order_id IS NULL;
	
SELECT returns_raw.* FROM returns_raw
	LEFT JOIN orders_raw
    ON returns_raw.order_id = orders_raw.order_id
	WHERE orders_raw.order_id IS NULL;
	
-- Check missing or invalid order dates

SELECT * FROM orders_raw
	WHERE order_date IS NULL OR	
	TRIM(order_date) = '' OR
	DATE(order_date) IS NULL;
	
SELECT * FROM returns_raw
	WHERE return_date IS NULL OR
	TRIM(return_date) = '' OR
	DATE(return_date) IS NULL;
 