-- ==========================================
-- PURPOSE: Business Insights
-- ==========================================

USE ecommerce;


-- STEP 1: HIGHEST REVENUE GENERATING CATEGORY

SELECT
    p.category,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC
LIMIT 1;

-- STEP 2: LOWEST REVENUE GENERATING CATEGORY

SELECT
    p.category,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue ASC
LIMIT 1;

-- STEP 3: HIGHEST PROFIT GENERATING PRODUCT

SELECT
    p.product_id,
    p.product_name,
    ROUND(
        SUM((oi.selling_price - p.cost_price) * oi.quantity),
        2
    ) AS estimated_profit
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY estimated_profit DESC
LIMIT 1;

-- STEP 4: LOWEST PROFIT GENERATING PRODUCT

SELECT
    p.product_id,
    p.product_name,
    ROUND(
        SUM((oi.selling_price - p.cost_price) * oi.quantity),
        2
    ) AS estimated_profit
FROM order_items_clean AS oi
INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY estimated_profit ASC
LIMIT 1;

-- STEP 5: MONTH-OVER-MONTH REVENUE GROWTH

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(oi.quantity * oi.selling_price) AS revenue
    FROM orders_clean AS o
    INNER JOIN order_items_clean AS oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),

revenue_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(revenue, 2) AS current_revenue,
    ROUND(previous_month_revenue, 2) AS previous_revenue,
    ROUND(
        (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS growth_percentage
FROM revenue_comparison
ORDER BY sales_month;

-- STEP 6: REPEAT CUSTOMERS ANALYSIS

SELECT
    COUNT(*) AS repeat_customers
FROM (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders_clean
    GROUP BY customer_id
    HAVING COUNT(DISTINCT order_id) > 1
) AS customer_orders;

-- STEP 7: REPEAT CUSTOMER PERCENTAGE

SELECT
    ROUND(
        COUNT(CASE WHEN total_orders > 1 THEN 1 END)
        * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM (
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM orders_clean
    GROUP BY customer_id
) AS customer_orders;

-- STEP 8: ORDER RETURN RATE

SELECT
    COUNT(DISTINCT r.order_id) AS returned_orders,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        COUNT(DISTINCT r.order_id) * 100.0
        / COUNT(DISTINCT o.order_id),
        2
    ) AS return_rate_percentage
FROM orders_clean AS o
LEFT JOIN returns_clean AS r
    ON o.order_id = r.order_id;
    
    -- STEP 9: RETURN REASON ANALYSIS

SELECT
    return_reason,
    COUNT(*) AS total_returns
FROM returns_clean
GROUP BY return_reason
ORDER BY total_returns DESC;

-- STEP 11: REVENUE RECONCILIATION

SELECT
    (
        SELECT ROUND(SUM(quantity * selling_price), 2)
        FROM order_items_clean
    ) AS total_revenue,

    (
        SELECT ROUND(SUM(quantity * selling_price), 2)
        FROM order_items_clean
    ) AS verified_revenue;
    
    -- STEP 13: STATE-WISE REVENUE ANALYSIS

SELECT
    c.state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM customers_clean AS c
INNER JOIN orders_clean AS o
    ON c.customer_id = o.customer_id
INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id
GROUP BY c.state
ORDER BY total_revenue DESC;

-- STEP 14: CITY-WISE REVENUE ANALYSIS

SELECT
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue
FROM customers_clean AS c
INNER JOIN orders_clean AS o
    ON c.customer_id = o.customer_id
INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id
GROUP BY c.city
ORDER BY total_revenue DESC;

-- STEP 15: DISCOUNT-WISE SALES ANALYSIS

SELECT
    discount_pct,
    COUNT(*) AS total_order_items,
    SUM(quantity) AS total_quantity_sold,
    ROUND(
        SUM(quantity * selling_price), 2
    ) AS total_revenue
FROM order_items_clean
GROUP BY discount_pct
ORDER BY discount_pct;

-- STEP 17: PRODUCT-WISE PROFIT MARGIN

SELECT
    p.product_id,
    p.product_name,

    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue,

    ROUND(
        SUM(
            (oi.selling_price - p.cost_price) * oi.quantity
        ), 2
    ) AS estimated_profit,

    ROUND(
        SUM(
            (oi.selling_price - p.cost_price) * oi.quantity
        ) * 100.0
        / NULLIF(SUM(oi.quantity * oi.selling_price), 0),
        2
    ) AS profit_margin_percentage

FROM order_items_clean AS oi

INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id

GROUP BY
    p.product_id,
    p.product_name

ORDER BY profit_margin_percentage DESC;

-- STEP 17: PRODUCT-WISE PROFIT MARGIN

SELECT
    p.product_id,
    p.product_name,

    ROUND(
        SUM(oi.quantity * oi.selling_price), 2
    ) AS total_revenue,

    ROUND(
        SUM(
            (oi.selling_price - p.cost_price) * oi.quantity
        ), 2
    ) AS estimated_profit,

    ROUND(
        SUM(
            (oi.selling_price - p.cost_price) * oi.quantity
        ) * 100.0
        / NULLIF(SUM(oi.quantity * oi.selling_price), 0),
        2
    ) AS profit_margin_percentage

FROM order_items_clean AS oi

INNER JOIN products_clean AS p
    ON oi.product_id = p.product_id

GROUP BY
    p.product_id,
    p.product_name

ORDER BY profit_margin_percentage DESC;

-- STEP 19: MONTHLY ORDER VOLUME ANALYSIS

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders_clean
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY total_orders DESC;

-- STEP 20: AVERAGE REVENUE PER CUSTOMER

SELECT
    ROUND(
        SUM(oi.quantity * oi.selling_price)
        / COUNT(DISTINCT o.customer_id),
        2
    ) AS average_revenue_per_customer

FROM orders_clean AS o

INNER JOIN order_items_clean AS oi
    ON o.order_id = oi.order_id;
    
    -- STEP 21: CUSTOMER SEGMENTATION

SELECT
    customer_id,
    customer_name,
    total_spent,

    CASE
        WHEN total_spent >= 50000 THEN 'High Spending'
        WHEN total_spent >= 20000 THEN 'Medium Spending'
        ELSE 'Low Spending'
    END AS customer_segment

FROM (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.selling_price) AS total_spent

    FROM customers_clean AS c

    INNER JOIN orders_clean AS o
        ON c.customer_id = o.customer_id

    INNER JOIN order_items_clean AS oi
        ON o.order_id = oi.order_id

    GROUP BY
        c.customer_id,
        c.customer_name
) AS customer_data

ORDER BY total_spent DESC;

-- STEP 22: CUSTOMER SEGMENT COUNT

SELECT
    customer_segment,
    COUNT(*) AS total_customers
FROM (
    SELECT
        customer_id,
        CASE
            WHEN total_spent >= 50000 THEN 'High Spending'
            WHEN total_spent >= 20000 THEN 'Medium Spending'
            ELSE 'Low Spending'
        END AS customer_segment
    FROM (
        SELECT
            c.customer_id,
            SUM(oi.quantity * oi.selling_price) AS total_spent
        FROM customers_clean AS c
        INNER JOIN orders_clean AS o
            ON c.customer_id = o.customer_id
        INNER JOIN order_items_clean AS oi
            ON o.order_id = oi.order_id
        GROUP BY c.customer_id
    ) AS customer_data
) AS segments
GROUP BY customer_segment
ORDER BY total_customers DESC;

-- STEP 23: REVENUE CONTRIBUTION BY CUSTOMER SEGMENT

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        SUM(oi.quantity * oi.selling_price) AS total_spent
    FROM customers_clean AS c
    INNER JOIN orders_clean AS o
        ON c.customer_id = o.customer_id
    INNER JOIN order_items_clean AS oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_id
),

customer_segments AS (
    SELECT
        customer_id,
        total_spent,
        CASE
            WHEN total_spent >= 50000 THEN 'High Spending'
            WHEN total_spent >= 20000 THEN 'Medium Spending'
            ELSE 'Low Spending'
        END AS customer_segment
    FROM customer_revenue
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_spent), 2) AS segment_revenue,
    ROUND(
        SUM(total_spent) * 100.0
        / (SELECT SUM(total_spent) FROM customer_revenue),
        2
    ) AS revenue_contribution_percentage
FROM customer_segments
GROUP BY customer_segment
ORDER BY segment_revenue DESC;