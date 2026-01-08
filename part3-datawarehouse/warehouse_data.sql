-- ============================================================================
-- FlexiMart Data Warehouse - Sample Data
-- Database: fleximart_dw
-- ============================================================================

USE fleximart_dw;

-- ============================================================================
-- POPULATE dim_date
-- Minimum: 30 dates (January-February 2024)
-- Including weekdays and weekends
-- ============================================================================

INSERT INTO dim_date (date_key, full_date, day_of_week, day_of_month, month, month_name, quarter, year, is_weekend) VALUES
-- January 2024
(20240101, '2024-01-01', 'Monday', 1, 1, 'January', 'Q1', 2024, FALSE),
(20240102, '2024-01-02', 'Tuesday', 2, 1, 'January', 'Q1', 2024, FALSE),
(20240103, '2024-01-03', 'Wednesday', 3, 1, 'January', 'Q1', 2024, FALSE),
(20240104, '2024-01-04', 'Thursday', 4, 1, 'January', 'Q1', 2024, FALSE),
(20240105, '2024-01-05', 'Friday', 5, 1, 'January', 'Q1', 2024, FALSE),
(20240106, '2024-01-06', 'Saturday', 6, 1, 'January', 'Q1', 2024, TRUE),
(20240107, '2024-01-07', 'Sunday', 7, 1, 'January', 'Q1', 2024, TRUE),
(20240108, '2024-01-08', 'Monday', 8, 1, 'January', 'Q1', 2024, FALSE),
(20240109, '2024-01-09', 'Tuesday', 9, 1, 'January', 'Q1', 2024, FALSE),
(20240110, '2024-01-10', 'Wednesday', 10, 1, 'January', 'Q1', 2024, FALSE),
(20240111, '2024-01-11', 'Thursday', 11, 1, 'January', 'Q1', 2024, FALSE),
(20240112, '2024-01-12', 'Friday', 12, 1, 'January', 'Q1', 2024, FALSE),
(20240113, '2024-01-13', 'Saturday', 13, 1, 'January', 'Q1', 2024, TRUE),
(20240114, '2024-01-14', 'Sunday', 14, 1, 'January', 'Q1', 2024, TRUE),
(20240115, '2024-01-15', 'Monday', 15, 1, 'January', 'Q1', 2024, FALSE),
(20240116, '2024-01-16', 'Tuesday', 16, 1, 'January', 'Q1', 2024, FALSE),
(20240117, '2024-01-17', 'Wednesday', 17, 1, 'January', 'Q1', 2024, FALSE),
(20240118, '2024-01-18', 'Thursday', 18, 1, 'January', 'Q1', 2024, FALSE),
(20240119, '2024-01-19', 'Friday', 19, 1, 'January', 'Q1', 2024, FALSE),
(20240120, '2024-01-20', 'Saturday', 20, 1, 'January', 'Q1', 2024, TRUE),
(20240121, '2024-01-21', 'Sunday', 21, 1, 'January', 'Q1', 2024, TRUE),
(20240122, '2024-01-22', 'Monday', 22, 1, 'January', 'Q1', 2024, FALSE),
(20240123, '2024-01-23', 'Tuesday', 23, 1, 'January', 'Q1', 2024, FALSE),
(20240124, '2024-01-24', 'Wednesday', 24, 1, 'January', 'Q1', 2024, FALSE),
(20240125, '2024-01-25', 'Thursday', 25, 1, 'January', 'Q1', 2024, FALSE),
(20240126, '2024-01-26', 'Friday', 26, 1, 'January', 'Q1', 2024, FALSE),
(20240127, '2024-01-27', 'Saturday', 27, 1, 'January', 'Q1', 2024, TRUE),
(20240128, '2024-01-28', 'Sunday', 28, 1, 'January', 'Q1', 2024, TRUE),
(20240129, '2024-01-29', 'Monday', 29, 1, 'January', 'Q1', 2024, FALSE),
(20240130, '2024-01-30', 'Tuesday', 30, 1, 'January', 'Q1', 2024, FALSE),
(20240131, '2024-01-31', 'Wednesday', 31, 1, 'January', 'Q1', 2024, FALSE),
-- February 2024
(20240201, '2024-02-01', 'Thursday', 1, 2, 'February', 'Q1', 2024, FALSE),
(20240202, '2024-02-02', 'Friday', 2, 2, 'February', 'Q1', 2024, FALSE),
(20240203, '2024-02-03', 'Saturday', 3, 2, 'February', 'Q1', 2024, TRUE),
(20240204, '2024-02-04', 'Sunday', 4, 2, 'February', 'Q1', 2024, TRUE),
(20240205, '2024-02-05', 'Monday', 5, 2, 'February', 'Q1', 2024, FALSE),
(20240206, '2024-02-06', 'Tuesday', 6, 2, 'February', 'Q1', 2024, FALSE),
(20240207, '2024-02-07', 'Wednesday', 7, 2, 'February', 'Q1', 2024, FALSE),
(20240208, '2024-02-08', 'Thursday', 8, 2, 'February', 'Q1', 2024, FALSE),
(20240209, '2024-02-09', 'Friday', 9, 2, 'February', 'Q1', 2024, FALSE),
(20240210, '2024-02-10', 'Saturday', 10, 2, 'February', 'Q1', 2024, TRUE),
(20240211, '2024-02-11', 'Sunday', 11, 2, 'February', 'Q1', 2024, TRUE),
(20240212, '2024-02-12', 'Monday', 12, 2, 'February', 'Q1', 2024, FALSE),
(20240213, '2024-02-13', 'Tuesday', 13, 2, 'February', 'Q1', 2024, FALSE),
(20240214, '2024-02-14', 'Wednesday', 14, 2, 'February', 'Q1', 2024, FALSE),
(20240215, '2024-02-15', 'Thursday', 15, 2, 'February', 'Q1', 2024, FALSE);

-- ============================================================================
-- POPULATE dim_product
-- Minimum: 15 products across 3 categories
-- Varied prices from ₹100 to ₹100,000
-- ============================================================================

INSERT INTO dim_product (product_id, product_name, category, subcategory, unit_price) VALUES
-- Electronics (High-value products)
('P001', 'Samsung Galaxy S21', 'Electronics', 'Smartphones', 45999.00),
('P002', 'Apple MacBook Pro', 'Electronics', 'Laptops', 125000.00),
('P003', 'HP Laptop 15s', 'Electronics', 'Laptops', 52999.00),
('P004', 'Sony WH-1000XM5 Headphones', 'Electronics', 'Audio', 29990.00),
('P005', 'Dell 27-inch 4K Monitor', 'Electronics', 'Monitors', 32999.00),
-- Fashion (Mid-range products)
('P006', 'Levi\'s Jeans', 'Fashion', 'Clothing', 2999.00),
('P007', 'Nike Running Shoes', 'Fashion', 'Footwear', 4499.00),
('P008', 'Adidas T-Shirt', 'Fashion', 'Clothing', 1299.00),
('P009', 'Puma Sneakers', 'Fashion', 'Footwear', 4599.00),
('P010', 'H&M Formal Shirt', 'Fashion', 'Clothing', 1999.00),
-- Groceries (Low-value, high-volume products)
('P011', 'Organic Almonds 1kg', 'Groceries', 'Dry Fruits', 899.00),
('P012', 'Basmati Rice 5kg', 'Groceries', 'Staples', 650.00),
('P013', 'Organic Honey 500g', 'Groceries', 'Organic', 450.00),
('P014', 'Masoor Dal 1kg', 'Groceries', 'Staples', 120.00),
('P015', 'Green Tea 100 Bags', 'Groceries', 'Beverages', 350.00);

-- ============================================================================
-- POPULATE dim_customer
-- Minimum: 12 customers across 4 cities
-- Different customer segments
-- ============================================================================

INSERT INTO dim_customer (customer_id, customer_name, city, state, customer_segment) VALUES
-- Mumbai customers
('C001', 'Rahul Sharma', 'Mumbai', 'Maharashtra', 'Premium'),
('C002', 'Priya Patel', 'Mumbai', 'Maharashtra', 'Regular'),
('C003', 'Amit Kumar', 'Mumbai', 'Maharashtra', 'Premium'),
-- Bangalore customers
('C004', 'Sneha Reddy', 'Bangalore', 'Karnataka', 'Regular'),
('C005', 'Vikram Singh', 'Bangalore', 'Karnataka', 'Premium'),
('C006', 'Anjali Mehta', 'Bangalore', 'Karnataka', 'New'),
-- Delhi customers
('C007', 'Ravi Verma', 'Delhi', 'Delhi', 'Regular'),
('C008', 'Pooja Iyer', 'Delhi', 'Delhi', 'Premium'),
('C009', 'Karthik Nair', 'Delhi', 'Delhi', 'Regular'),
-- Hyderabad customers
('C010', 'Deepa Gupta', 'Hyderabad', 'Telangana', 'New'),
('C011', 'Arjun Rao', 'Hyderabad', 'Telangana', 'Premium'),
('C012', 'Lakshmi Krishnan', 'Hyderabad', 'Telangana', 'Regular');

-- ============================================================================
-- POPULATE fact_sales
-- Minimum: 40 sales transactions
-- Realistic patterns: higher sales on weekends, varied quantities
-- ============================================================================

INSERT INTO fact_sales (date_key, product_key, customer_key, quantity_sold, unit_price, discount_amount, total_amount) VALUES
-- January 2024 transactions
-- Week 1
(20240102, 1, 1, 1, 45999.00, 2000.00, 43999.00),  -- Samsung phone with discount
(20240103, 2, 2, 1, 125000.00, 5000.00, 120000.00), -- MacBook Pro with discount
(20240104, 6, 3, 2, 2999.00, 0.00, 5998.00),        -- Levi's jeans
(20240105, 12, 4, 3, 650.00, 0.00, 1950.00),        -- Rice
(20240106, 7, 5, 1, 4499.00, 500.00, 3999.00),      -- Nike shoes (weekend)
(20240106, 11, 6, 2, 899.00, 0.00, 1798.00),        -- Almonds (weekend)
(20240107, 4, 1, 1, 29990.00, 1500.00, 28490.00),   -- Headphones (weekend)
-- Week 2
(20240108, 3, 7, 1, 52999.00, 2000.00, 50999.00),   -- HP Laptop
(20240109, 14, 8, 5, 120.00, 0.00, 600.00),         -- Dal bulk purchase
(20240110, 8, 9, 3, 1299.00, 0.00, 3897.00),        -- T-shirts
(20240111, 5, 10, 1, 32999.00, 1500.00, 31499.00),  -- Dell Monitor
(20240112, 9, 11, 1, 4599.00, 600.00, 3999.00),     -- Puma sneakers
(20240113, 1, 12, 1, 45999.00, 0.00, 45999.00),     -- Samsung phone (weekend)
(20240114, 13, 2, 4, 450.00, 0.00, 1800.00),        -- Honey (weekend)
-- Week 3
(20240115, 2, 3, 1, 125000.00, 0.00, 125000.00),    -- MacBook Pro (premium customer)
(20240116, 6, 4, 1, 2999.00, 300.00, 2699.00),      -- Jeans with discount
(20240117, 7, 5, 2, 4499.00, 0.00, 8998.00),        -- Nike shoes pair
(20240118, 12, 6, 2, 650.00, 0.00, 1300.00),        -- Rice
(20240119, 15, 7, 5, 350.00, 0.00, 1750.00),        -- Green tea
(20240120, 4, 8, 1, 29990.00, 2000.00, 27990.00),   -- Headphones (weekend)
(20240121, 10, 9, 2, 1999.00, 0.00, 3998.00),       -- Formal shirts (weekend)
-- Week 4
(20240122, 3, 10, 1, 52999.00, 1000.00, 51999.00),  -- HP Laptop
(20240123, 8, 11, 4, 1299.00, 200.00, 4996.00),     -- T-shirts bulk
(20240124, 11, 12, 3, 899.00, 0.00, 2697.00),       -- Almonds
(20240125, 1, 1, 1, 45999.00, 1500.00, 44499.00),   -- Samsung phone (repeat customer)
(20240126, 9, 2, 1, 4599.00, 0.00, 4599.00),        -- Puma sneakers
(20240127, 5, 3, 1, 32999.00, 2000.00, 30999.00),   -- Dell Monitor (weekend)
(20240128, 14, 4, 10, 120.00, 0.00, 1200.00),       -- Dal bulk (weekend)
-- January end
(20240129, 6, 5, 2, 2999.00, 500.00, 5498.00),      -- Jeans
(20240130, 7, 6, 1, 4499.00, 0.00, 4499.00),        -- Nike shoes
(20240131, 13, 7, 3, 450.00, 0.00, 1350.00),        -- Honey

-- February 2024 transactions
-- Week 1
(20240201, 2, 8, 1, 125000.00, 10000.00, 115000.00), -- MacBook Pro big discount
(20240202, 12, 9, 4, 650.00, 0.00, 2600.00),         -- Rice
(20240203, 4, 10, 1, 29990.00, 0.00, 29990.00),      -- Headphones (weekend)
(20240204, 8, 11, 5, 1299.00, 300.00, 6195.00),      -- T-shirts (weekend)
-- Week 2
(20240205, 1, 12, 1, 45999.00, 1000.00, 44999.00),   -- Samsung phone
(20240206, 10, 1, 3, 1999.00, 0.00, 5997.00),        -- Formal shirts
(20240207, 3, 2, 1, 52999.00, 0.00, 52999.00),       -- HP Laptop
(20240208, 15, 3, 10, 350.00, 50.00, 3450.00),       -- Green tea bulk
(20240209, 9, 4, 1, 4599.00, 500.00, 4099.00),       -- Puma sneakers
(20240210, 7, 5, 2, 4499.00, 1000.00, 7998.00),      -- Nike shoes (weekend)
(20240211, 11, 6, 4, 899.00, 0.00, 3596.00),         -- Almonds (weekend)
-- Week 3
(20240212, 5, 7, 1, 32999.00, 0.00, 32999.00),       -- Dell Monitor
(20240213, 6, 8, 3, 2999.00, 600.00, 8397.00),       -- Jeans bulk
(20240214, 13, 9, 6, 450.00, 0.00, 2700.00),         -- Honey Valentine's Day
(20240215, 14, 10, 8, 120.00, 0.00, 960.00);         -- Dal

-- ============================================================================
-- Data Verification
-- ============================================================================

-- Count records in each table
SELECT 'dim_date' AS table_name, COUNT(*) AS record_count FROM dim_date
UNION ALL
SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL
SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL
SELECT 'fact_sales', COUNT(*) FROM fact_sales;

-- Verify date range
SELECT 
    MIN(full_date) AS start_date, 
    MAX(full_date) AS end_date,
    COUNT(DISTINCT CASE WHEN is_weekend = TRUE THEN date_key END) AS weekend_days,
    COUNT(DISTINCT CASE WHEN is_weekend = FALSE THEN date_key END) AS weekdays
FROM dim_date;

-- Verify product distribution by category
SELECT 
    category,
    COUNT(*) AS product_count,
    MIN(unit_price) AS min_price,
    MAX(unit_price) AS max_price,
    ROUND(AVG(unit_price), 2) AS avg_price
FROM dim_product
GROUP BY category;

-- Verify customer distribution by city
SELECT 
    city,
    state,
    COUNT(*) AS customer_count,
    GROUP_CONCAT(DISTINCT customer_segment) AS segments
FROM dim_customer
GROUP BY city, state;

-- Verify sales data summary
SELECT 
    COUNT(*) AS total_transactions,
    SUM(quantity_sold) AS total_units_sold,
    ROUND(SUM(total_amount), 2) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS avg_transaction_value,
    ROUND(SUM(discount_amount), 2) AS total_discounts
FROM fact_sales;

-- Verify referential integrity
SELECT 'Date Keys Check' AS check_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASSED'
        ELSE 'FAILED'
    END AS status
FROM fact_sales f
LEFT JOIN dim_date d ON f.date_key = d.date_key
WHERE d.date_key IS NULL
UNION ALL
SELECT 'Product Keys Check',
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASSED'
        ELSE 'FAILED'
    END
FROM fact_sales f
LEFT JOIN dim_product p ON f.product_key = p.product_key
WHERE p.product_key IS NULL
UNION ALL
SELECT 'Customer Keys Check',
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASSED'
        ELSE 'FAILED'
    END
FROM fact_sales f
LEFT JOIN dim_customer c ON f.customer_key = c.customer_key
WHERE c.customer_key IS NULL;

-- ============================================================================
-- End of Data Population
-- ============================================================================
