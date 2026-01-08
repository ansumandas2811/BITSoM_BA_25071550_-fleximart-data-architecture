-- ============================================================================
-- FlexiMart Data Warehouse - OLAP Analytics Queries
-- Part 3.3: Analytical Reporting
-- ============================================================================

USE fleximart_dw;

-- ============================================================================
-- Query 1: Monthly Sales Drill-Down Analysis (5 marks)
-- ============================================================================
-- Business Scenario: "The CEO wants to see sales performance broken down by 
-- time periods. Start with yearly total, then quarterly, then monthly sales 
-- for 2024."
--
-- Demonstrates: Drill-down from Year → Quarter → Month
-- ============================================================================

SELECT 
    d.year,
    d.quarter,
    d.month_name,
    d.month,
    COUNT(DISTINCT f.sale_key) AS total_orders,
    SUM(f.quantity_sold) AS total_quantity,
    ROUND(SUM(f.total_amount), 2) AS total_sales,
    ROUND(AVG(f.total_amount), 2) AS avg_order_value
FROM 
    fact_sales f
    INNER JOIN dim_date d ON f.date_key = d.date_key
WHERE 
    d.year = 2024
GROUP BY 
    d.year, d.quarter, d.month, d.month_name
ORDER BY 
    d.year, d.month;

-- Alternative: Hierarchical rollup showing yearly, quarterly, and monthly totals
-- Using GROUP BY with ROLLUP for hierarchical aggregation
SELECT 
    d.year,
    d.quarter,
    d.month_name,
    ROUND(SUM(f.total_amount), 2) AS total_sales,
    SUM(f.quantity_sold) AS total_quantity
FROM 
    fact_sales f
    INNER JOIN dim_date d ON f.date_key = d.date_key
WHERE 
    d.year = 2024
GROUP BY 
    d.year, d.quarter, d.month_name WITH ROLLUP
ORDER BY 
    d.year, d.quarter, FIELD(d.month_name, 'January', 'February', 'March', 'April', 
            'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December');


-- ============================================================================
-- Query 2: Product Performance Analysis (5 marks)
-- ============================================================================
-- Business Scenario: "The product manager needs to identify top-performing 
-- products. Show the top 10 products by revenue, along with their category, 
-- total units sold, and revenue contribution percentage."
--
-- Includes: Revenue percentage calculation
-- ============================================================================

WITH product_revenue AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(f.quantity_sold) AS units_sold,
        ROUND(SUM(f.total_amount), 2) AS revenue
    FROM 
        fact_sales f
        INNER JOIN dim_product p ON f.product_key = p.product_key
    GROUP BY 
        p.product_id, p.product_name, p.category
),
total_revenue AS (
    SELECT SUM(revenue) AS overall_revenue
    FROM product_revenue
)
SELECT 
    pr.product_name,
    pr.category,
    pr.units_sold,
    pr.revenue,
    CONCAT(ROUND((pr.revenue / tr.overall_revenue * 100), 2), '%') AS revenue_percentage,
    RANK() OVER (ORDER BY pr.revenue DESC) AS revenue_rank
FROM 
    product_revenue pr
    CROSS JOIN total_revenue tr
ORDER BY 
    pr.revenue DESC
LIMIT 10;

-- Alternative without CTE (using subquery)
SELECT 
    p.product_name,
    p.category,
    SUM(f.quantity_sold) AS units_sold,
    ROUND(SUM(f.total_amount), 2) AS revenue,
    CONCAT(
        ROUND(
            (SUM(f.total_amount) / (SELECT SUM(total_amount) FROM fact_sales) * 100), 
            2
        ), 
        '%'
    ) AS revenue_percentage
FROM 
    fact_sales f
    INNER JOIN dim_product p ON f.product_key = p.product_key
GROUP BY 
    p.product_id, p.product_name, p.category
ORDER BY 
    revenue DESC
LIMIT 10;


-- ============================================================================
-- Query 3: Customer Segmentation Analysis (5 marks)
-- ============================================================================
-- Business Scenario: "Marketing wants to target high-value customers. Segment 
-- customers into 'High Value' (>₹50,000 spent), 'Medium Value' (₹20,000-₹50,000), 
-- and 'Low Value' (<₹20,000). Show count of customers and total revenue in each 
-- segment."
--
-- Uses: CASE statement for segmentation
-- ============================================================================

WITH customer_spending AS (
    SELECT 
        c.customer_key,
        c.customer_name,
        c.city,
        c.customer_segment AS original_segment,
        ROUND(SUM(f.total_amount), 2) AS total_spent,
        COUNT(DISTINCT f.sale_key) AS order_count
    FROM 
        fact_sales f
        INNER JOIN dim_customer c ON f.customer_key = c.customer_key
    GROUP BY 
        c.customer_key, c.customer_name, c.city, c.customer_segment
),
customer_value_segments AS (
    SELECT 
        *,
        CASE 
            WHEN total_spent > 50000 THEN 'High Value'
            WHEN total_spent >= 20000 AND total_spent <= 50000 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS value_segment
    FROM 
        customer_spending
)
SELECT 
    value_segment AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(SUM(total_spent), 2) AS total_revenue,
    ROUND(AVG(total_spent), 2) AS avg_revenue_per_customer,
    ROUND(AVG(order_count), 1) AS avg_orders_per_customer,
    ROUND(MIN(total_spent), 2) AS min_spending,
    ROUND(MAX(total_spent), 2) AS max_spending
FROM 
    customer_value_segments
GROUP BY 
    value_segment
ORDER BY 
    FIELD(value_segment, 'High Value', 'Medium Value', 'Low Value');

-- Show individual customers in each segment
SELECT 
    CASE 
        WHEN SUM(f.total_amount) > 50000 THEN 'High Value'
        WHEN SUM(f.total_amount) >= 20000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment,
    c.customer_name,
    c.city,
    COUNT(DISTINCT f.sale_key) AS total_orders,
    ROUND(SUM(f.total_amount), 2) AS total_revenue,
    ROUND(AVG(f.total_amount), 2) AS avg_order_value
FROM 
    fact_sales f
    INNER JOIN dim_customer c ON f.customer_key = c.customer_key
GROUP BY 
    c.customer_key, c.customer_name, c.city
ORDER BY 
    total_revenue DESC;


-- ============================================================================
-- BONUS ANALYTICS QUERIES
-- ============================================================================

-- Bonus Query 1: Weekend vs Weekday Sales Performance
-- Demonstrates: Slice and dice by temporal attribute

SELECT 
    CASE 
        WHEN d.is_weekend = TRUE THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(DISTINCT f.sale_key) AS total_transactions,
    SUM(f.quantity_sold) AS total_units,
    ROUND(SUM(f.total_amount), 2) AS total_revenue,
    ROUND(AVG(f.total_amount), 2) AS avg_transaction_value,
    ROUND(SUM(f.discount_amount), 2) AS total_discounts
FROM 
    fact_sales f
    INNER JOIN dim_date d ON f.date_key = d.date_key
GROUP BY 
    d.is_weekend
ORDER BY 
    day_type;


-- Bonus Query 2: Category Performance by City (Geographic Analysis)
-- Demonstrates: Drill-across multiple dimensions

SELECT 
    c.city,
    c.state,
    p.category,
    COUNT(DISTINCT f.sale_key) AS transactions,
    SUM(f.quantity_sold) AS units_sold,
    ROUND(SUM(f.total_amount), 2) AS revenue,
    ROUND(AVG(f.total_amount), 2) AS avg_transaction
FROM 
    fact_sales f
    INNER JOIN dim_customer c ON f.customer_key = c.customer_key
    INNER JOIN dim_product p ON f.product_key = p.product_key
GROUP BY 
    c.city, c.state, p.category
ORDER BY 
    c.city, revenue DESC;


-- Bonus Query 3: Time-Series Analysis with Moving Average
-- Demonstrates: Advanced analytical function

SELECT 
    d.full_date,
    d.day_of_week,
    ROUND(SUM(f.total_amount), 2) AS daily_revenue,
    ROUND(
        AVG(SUM(f.total_amount)) OVER (
            ORDER BY d.full_date 
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 
        2
    ) AS moving_avg_3day,
    ROUND(
        SUM(SUM(f.total_amount)) OVER (
            ORDER BY d.full_date
        ), 
        2
    ) AS cumulative_revenue
FROM 
    fact_sales f
    INNER JOIN dim_date d ON f.date_key = d.date_key
GROUP BY 
    d.full_date, d.day_of_week
ORDER BY 
    d.full_date;


-- Bonus Query 4: Product Category Mix Analysis
-- Shows: Revenue contribution by category with percentage

SELECT 
    p.category,
    COUNT(DISTINCT p.product_key) AS num_products,
    SUM(f.quantity_sold) AS total_units_sold,
    ROUND(SUM(f.total_amount), 2) AS total_revenue,
    CONCAT(
        ROUND(
            (SUM(f.total_amount) / (SELECT SUM(total_amount) FROM fact_sales) * 100), 
            2
        ), 
        '%'
    ) AS revenue_share,
    ROUND(AVG(f.unit_price), 2) AS avg_unit_price,
    ROUND(AVG(f.discount_amount), 2) AS avg_discount
FROM 
    fact_sales f
    INNER JOIN dim_product p ON f.product_key = p.product_key
GROUP BY 
    p.category
ORDER BY 
    total_revenue DESC;


-- Bonus Query 5: Customer Loyalty Analysis (Repeat Purchase)
-- Identifies: Customers with multiple purchases

SELECT 
    c.customer_name,
    c.city,
    c.customer_segment,
    COUNT(DISTINCT f.sale_key) AS total_purchases,
    COUNT(DISTINCT DATE(d.full_date)) AS purchase_days,
    ROUND(SUM(f.total_amount), 2) AS lifetime_value,
    ROUND(SUM(f.total_amount) / COUNT(DISTINCT f.sale_key), 2) AS avg_order_value,
    MIN(d.full_date) AS first_purchase,
    MAX(d.full_date) AS last_purchase,
    DATEDIFF(MAX(d.full_date), MIN(d.full_date)) AS customer_tenure_days
FROM 
    fact_sales f
    INNER JOIN dim_customer c ON f.customer_key = c.customer_key
    INNER JOIN dim_date d ON f.date_key = d.date_key
GROUP BY 
    c.customer_key, c.customer_name, c.city, c.customer_segment
HAVING 
    COUNT(DISTINCT f.sale_key) > 1
ORDER BY 
    lifetime_value DESC;


-- Bonus Query 6: Discount Effectiveness Analysis
-- Analyzes: Impact of discounts on sales

SELECT 
    p.category,
    CASE 
        WHEN f.discount_amount > 0 THEN 'With Discount'
        ELSE 'No Discount'
    END AS discount_status,
    COUNT(*) AS transaction_count,
    ROUND(AVG(f.total_amount), 2) AS avg_transaction_value,
    ROUND(SUM(f.total_amount), 2) AS total_revenue,
    ROUND(AVG(f.discount_amount), 2) AS avg_discount_amount,
    ROUND(AVG(f.quantity_sold), 2) AS avg_quantity
FROM 
    fact_sales f
    INNER JOIN dim_product p ON f.product_key = p.product_key
GROUP BY 
    p.category, discount_status
ORDER BY 
    p.category, discount_status;


-- Bonus Query 7: Top Revenue Days Analysis
-- Identifies: Best performing days

SELECT 
    d.full_date,
    d.day_of_week,
    d.month_name,
    CASE 
        WHEN d.is_weekend = TRUE THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(DISTINCT f.sale_key) AS transactions,
    SUM(f.quantity_sold) AS units_sold,
    ROUND(SUM(f.total_amount), 2) AS daily_revenue,
    RANK() OVER (ORDER BY SUM(f.total_amount) DESC) AS revenue_rank
FROM 
    fact_sales f
    INNER JOIN dim_date d ON f.date_key = d.date_key
GROUP BY 
    d.full_date, d.day_of_week, d.month_name, d.is_weekend
ORDER BY 
    daily_revenue DESC
LIMIT 10;


-- Bonus Query 8: Product Subcategory Deep Dive
-- Demonstrates: Hierarchical product analysis

SELECT 
    p.category,
    p.subcategory,
    COUNT(DISTINCT p.product_key) AS products_in_subcategory,
    SUM(f.quantity_sold) AS total_units_sold,
    ROUND(SUM(f.total_amount), 2) AS subcategory_revenue,
    ROUND(AVG(f.unit_price), 2) AS avg_selling_price,
    COUNT(DISTINCT f.customer_key) AS unique_customers
FROM 
    fact_sales f
    INNER JOIN dim_product p ON f.product_key = p.product_key
GROUP BY 
    p.category, p.subcategory
ORDER BY 
    p.category, subcategory_revenue DESC;


-- ============================================================================
-- Executive Dashboard Summary Query
-- ============================================================================
-- Comprehensive overview for executive reporting

SELECT 
    'Total Revenue' AS metric,
    CONCAT('₹', FORMAT(SUM(total_amount), 2)) AS value
FROM fact_sales
UNION ALL
SELECT 
    'Total Transactions',
    FORMAT(COUNT(*), 0)
FROM fact_sales
UNION ALL
SELECT 
    'Total Units Sold',
    FORMAT(SUM(quantity_sold), 0)
FROM fact_sales
UNION ALL
SELECT 
    'Average Transaction Value',
    CONCAT('₹', FORMAT(AVG(total_amount), 2))
FROM fact_sales
UNION ALL
SELECT 
    'Total Discounts Given',
    CONCAT('₹', FORMAT(SUM(discount_amount), 2))
FROM fact_sales
UNION ALL
SELECT 
    'Unique Customers',
    FORMAT(COUNT(DISTINCT customer_key), 0)
FROM fact_sales
UNION ALL
SELECT 
    'Products Sold',
    FORMAT(COUNT(DISTINCT product_key), 0)
FROM fact_sales
UNION ALL
SELECT 
    'Date Range',
    CONCAT(
        MIN(d.full_date), 
        ' to ', 
        MAX(d.full_date)
    )
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key;


-- ============================================================================
-- End of Analytics Queries
-- ============================================================================
