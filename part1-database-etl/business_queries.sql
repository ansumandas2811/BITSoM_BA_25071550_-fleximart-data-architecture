-- ============================================================================
-- FlexiMart Business Queries
-- Part 1.3: Business Query Implementation
-- ============================================================================

USE fleximart;

-- ============================================================================
-- Query 1: Customer Purchase History
-- ============================================================================
-- Business Question: "Generate a detailed report showing each customer's name, 
-- email, total number of orders placed, and total amount spent. Include only 
-- customers who have placed at least 2 orders and spent more than ₹5,000. 
-- Order by total amount spent in descending order."
--
-- Expected to return customers with 2+ orders and >5000 spent
-- ============================================================================

SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM 
    customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE 
    o.status = 'Completed'
GROUP BY 
    c.customer_id, c.first_name, c.last_name, c.email
HAVING 
    COUNT(DISTINCT o.order_id) >= 2
    AND SUM(o.total_amount) > 5000
ORDER BY 
    total_spent DESC;


-- ============================================================================
-- Query 2: Product Sales Analysis
-- ============================================================================
-- Business Question: "For each product category, show the category name, 
-- number of different products sold, total quantity sold, and total revenue 
-- generated. Only include categories that have generated more than ₹10,000 
-- in revenue. Order by total revenue descending."
--
-- Expected to return categories with >10000 revenue
-- ============================================================================

SELECT 
    p.category,
    COUNT(DISTINCT p.product_id) AS num_products,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.subtotal) AS total_revenue
FROM 
    products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
WHERE 
    o.status = 'Completed'
GROUP BY 
    p.category
HAVING 
    SUM(oi.subtotal) > 10000
ORDER BY 
    total_revenue DESC;


-- ============================================================================
-- Query 3: Monthly Sales Trend
-- ============================================================================
-- Business Question: "Show monthly sales trends for the year 2024. For each 
-- month, display the month name, total number of orders, total revenue, and 
-- the running total of revenue (cumulative revenue from January to that month)."
--
-- Expected to show monthly and cumulative revenue
-- Uses window function (SUM() OVER) for running total
-- ============================================================================

SELECT 
    MONTHNAME(order_date) AS month_name,
    MONTH(order_date) AS month_num,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_amount) AS monthly_revenue,
    SUM(SUM(total_amount)) OVER (ORDER BY MONTH(order_date)) AS cumulative_revenue
FROM 
    orders
WHERE 
    YEAR(order_date) = 2024
    AND status = 'Completed'
GROUP BY 
    YEAR(order_date), MONTH(order_date), MONTHNAME(order_date)
ORDER BY 
    month_num;


-- ============================================================================
-- Alternative Query 3 (Using Subquery instead of Window Function)
-- ============================================================================
-- This version calculates cumulative revenue using a correlated subquery
-- instead of window functions for databases that don't support OVER clause
-- ============================================================================

SELECT 
    monthly.month_name,
    monthly.month_num,
    monthly.total_orders,
    monthly.monthly_revenue,
    (SELECT SUM(o2.total_amount)
     FROM orders o2
     WHERE YEAR(o2.order_date) = 2024
       AND MONTH(o2.order_date) <= monthly.month_num
       AND o2.status = 'Completed') AS cumulative_revenue
FROM (
    SELECT 
        MONTHNAME(order_date) AS month_name,
        MONTH(order_date) AS month_num,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(total_amount) AS monthly_revenue
    FROM 
        orders
    WHERE 
        YEAR(order_date) = 2024
        AND status = 'Completed'
    GROUP BY 
        YEAR(order_date), MONTH(order_date), MONTHNAME(order_date)
) AS monthly
ORDER BY 
    monthly.month_num;


-- ============================================================================
-- BONUS QUERIES: Additional Business Insights
-- ============================================================================

-- Bonus Query 1: Top 10 Best-Selling Products
-- Shows products by revenue with units sold

SELECT 
    p.product_name,
    p.category,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.subtotal) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2) AS avg_selling_price
FROM 
    products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    INNER JOIN orders o ON oi.order_id = o.order_id
WHERE 
    o.status = 'Completed'
GROUP BY 
    p.product_id, p.product_name, p.category
ORDER BY 
    total_revenue DESC
LIMIT 10;


-- Bonus Query 2: Customer Lifetime Value Ranking
-- Ranks customers by total spending with order count

SELECT 
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o.total_amount) AS lifetime_value,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    MAX(o.order_date) AS last_order_date
FROM 
    customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE 
    o.status = 'Completed'
GROUP BY 
    c.customer_id, c.first_name, c.last_name, c.city
ORDER BY 
    lifetime_value DESC
LIMIT 20;


-- Bonus Query 3: Category Performance by Month
-- Shows which categories perform best in different months

SELECT 
    MONTHNAME(o.order_date) AS month_name,
    p.category,
    COUNT(DISTINCT o.order_id) AS orders_count,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.subtotal) AS category_revenue
FROM 
    orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p ON oi.product_id = p.product_id
WHERE 
    YEAR(o.order_date) = 2024
    AND o.status = 'Completed'
GROUP BY 
    MONTH(o.order_date), MONTHNAME(o.order_date), p.category
ORDER BY 
    MONTH(o.order_date), category_revenue DESC;


-- ============================================================================
-- End of Business Queries
-- ============================================================================
