-- ============================================================================
-- FlexiMart Data Warehouse Schema
-- Database: fleximart_dw
-- Schema Type: Star Schema
-- ============================================================================

-- Create database
CREATE DATABASE IF NOT EXISTS fleximart_dw;
USE fleximart_dw;

-- Drop existing tables (for clean setup)
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_product;
DROP TABLE IF EXISTS dim_customer;

-- ============================================================================
-- DIMENSION TABLE: dim_date
-- ============================================================================
-- Purpose: Time dimension for temporal analysis
-- Type: Conformed dimension
-- Grain: One row per day
-- ============================================================================

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL,
    day_of_week VARCHAR(10) NOT NULL,
    day_of_month INT NOT NULL,
    month INT NOT NULL,
    month_name VARCHAR(10) NOT NULL,
    quarter VARCHAR(2) NOT NULL,
    year INT NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

-- Create indexes for common query patterns
CREATE INDEX idx_date_year_month ON dim_date(year, month);
CREATE INDEX idx_date_quarter ON dim_date(year, quarter);
CREATE INDEX idx_date_is_weekend ON dim_date(is_weekend);

-- ============================================================================
-- DIMENSION TABLE: dim_product
-- ============================================================================
-- Purpose: Product dimension for product hierarchy analysis
-- Type: Slowly Changing Dimension Type 1
-- Grain: One row per product
-- ============================================================================

CREATE TABLE dim_product (
    product_key INT PRIMARY KEY AUTO_INCREMENT,
    product_id VARCHAR(20) UNIQUE NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    subcategory VARCHAR(50),
    unit_price DECIMAL(10,2) NOT NULL
);

-- Create indexes for hierarchical queries
CREATE INDEX idx_product_category ON dim_product(category);
CREATE INDEX idx_product_subcategory ON dim_product(category, subcategory);
CREATE INDEX idx_product_id ON dim_product(product_id);

-- ============================================================================
-- DIMENSION TABLE: dim_customer
-- ============================================================================
-- Purpose: Customer dimension for customer and geographic analysis
-- Type: Slowly Changing Dimension Type 1
-- Grain: One row per customer
-- ============================================================================

CREATE TABLE dim_customer (
    customer_key INT PRIMARY KEY AUTO_INCREMENT,
    customer_id VARCHAR(20) UNIQUE NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    customer_segment VARCHAR(20) DEFAULT 'Regular'
);

-- Create indexes for geographic and segmentation queries
CREATE INDEX idx_customer_city ON dim_customer(city);
CREATE INDEX idx_customer_state ON dim_customer(state);
CREATE INDEX idx_customer_segment ON dim_customer(customer_segment);
CREATE INDEX idx_customer_id ON dim_customer(customer_id);

-- ============================================================================
-- FACT TABLE: fact_sales
-- ============================================================================
-- Purpose: Sales transaction facts
-- Grain: One row per product per order (transaction line-item level)
-- Measures: quantity_sold, unit_price, discount_amount, total_amount
-- ============================================================================

CREATE TABLE fact_sales (
    sale_key INT PRIMARY KEY AUTO_INCREMENT,
    date_key INT NOT NULL,
    product_key INT NOT NULL,
    customer_key INT NOT NULL,
    quantity_sold INT NOT NULL CHECK (quantity_sold > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    discount_amount DECIMAL(10,2) DEFAULT 0 CHECK (discount_amount >= 0),
    total_amount DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    
    -- Foreign key constraints
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (product_key) REFERENCES dim_product(product_key),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
);

-- Create indexes for common join and filter patterns
CREATE INDEX idx_fact_date ON fact_sales(date_key);
CREATE INDEX idx_fact_product ON fact_sales(product_key);
CREATE INDEX idx_fact_customer ON fact_sales(customer_key);

-- Composite indexes for common query patterns
CREATE INDEX idx_fact_date_product ON fact_sales(date_key, product_key);
CREATE INDEX idx_fact_date_customer ON fact_sales(date_key, customer_key);
CREATE INDEX idx_fact_product_customer ON fact_sales(product_key, customer_key);

-- ============================================================================
-- Create materialized aggregate tables (optional, for performance)
-- ============================================================================

-- Monthly sales summary
CREATE TABLE IF NOT EXISTS agg_monthly_sales (
    year INT,
    month INT,
    category VARCHAR(50),
    total_revenue DECIMAL(15,2),
    total_quantity INT,
    num_transactions INT,
    PRIMARY KEY (year, month, category)
);

-- Customer lifetime value summary
CREATE TABLE IF NOT EXISTS agg_customer_ltv (
    customer_key INT PRIMARY KEY,
    total_orders INT,
    total_revenue DECIMAL(15,2),
    avg_order_value DECIMAL(10,2),
    first_purchase_date INT,
    last_purchase_date INT,
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key)
);

-- ============================================================================
-- Verification Queries
-- ============================================================================

-- Verify schema creation
SHOW TABLES;

-- Check table structures
DESCRIBE dim_date;
DESCRIBE dim_product;
DESCRIBE dim_customer;
DESCRIBE fact_sales;

-- ============================================================================
-- End of Schema Creation
-- ============================================================================
