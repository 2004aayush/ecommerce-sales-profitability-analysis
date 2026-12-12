-- =====================================
-- E-COMMERCE SALES ANALYSIS
-- =====================================

USE ecommerce;


-- STEP 1: TOTAL REVENUE
SELECT SUM(selling_price * quantity) AS TOTAL_REVENUE 
FROM order_items_clean;

-- STEP 2 : TOTAL ORDER 
SELECT COUNT( distinct order_id) AS TOTAL_ORDER 
FROM orders_clean;

-- STEP 3 : TOTAL PRODUCTS SOLD
SELECT sum(quantity) AS TOTAL_SOLD_PRODUCT 
FROM order_items_clean;

-- STEP 4 : TOTAL ESTIMATED PROFIT
SELECT
    ROUND(
        SUM((oi.selling_price - p.cost_price) * oi.quantity),
        2
    ) AS estimated_profit
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id;
    
-- STEP 5: MONTHLY REVENUE ANALYSIS

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.quantity * oi.selling_price), 2) AS monthly_revenue
FROM orders_clean AS o
INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- STEP 6: CATEGORY-WISE SALES ANALYSIS

SELECT
    p.category,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

-- STEP 7: TOP 10 SELLING PRODUCTS

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- STEP 8: TOP 10 CUSTOMERS BY REVENUE

SELECT
    c.customer_id,
    c.customer_name,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_spent
FROM customers_clean AS c

INNER JOIN orders_clean AS o
    ON c.customer_id = o.customer_id

INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id

GROUP BY
    c.customer_id,
    c.customer_name

ORDER BY total_spent DESC
LIMIT 10;

-- STEP 9: AVERAGE ORDER VALUE (AOV)

SELECT
    ROUND(
        SUM(oi.quantity * oi.selling_price)
        / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders_clean AS o
INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id;

