# FlexiMart Data Warehouse - Star Schema Design

## Section 1: Schema Overview

### FACT TABLE: fact_sales

**Grain:** One row per product per order line item (transaction line-item level)

**Business Process:** Sales transactions capturing each product sold in customer orders

**Measures (Numeric Facts):**
- `quantity_sold` (INT): Number of units sold in this transaction
- `unit_price` (DECIMAL(10,2)): Price per unit at time of sale (historical pricing)
- `discount_amount` (DECIMAL(10,2)): Discount applied to this line item
- `total_amount` (DECIMAL(10,2)): Final amount after discount (quantity × unit_price - discount)

**Foreign Keys (Dimension References):**
- `date_key` (INT) → References dim_date.date_key
- `product_key` (INT) → References dim_product.product_key
- `customer_key` (INT) → References dim_customer.customer_key

**Primary Key:**
- `sale_key` (INT, AUTO_INCREMENT): Surrogate key uniquely identifying each fact record

**Design Rationale:**
The fact table stores additive measures that can be aggregated across all dimensions. The grain is at the transaction line-item level (one row per product per order), allowing detailed analysis of individual product sales while supporting roll-up aggregations to order, customer, or time period levels.

---

### DIMENSION TABLE: dim_date

**Purpose:** Date dimension for time-based analysis (conformed dimension)

**Type:** Conformed dimension (can be shared across multiple fact tables)

**Attributes:**
- `date_key` (INT, PRIMARY KEY): Surrogate key in YYYYMMDD format (e.g., 20240115 for Jan 15, 2024)
- `full_date` (DATE): Actual calendar date
- `day_of_week` (VARCHAR(10)): Day name (Monday, Tuesday, etc.)
- `day_of_month` (INT): Day number (1-31)
- `month` (INT): Month number (1-12)
- `month_name` (VARCHAR(10)): Month name (January, February, etc.)
- `quarter` (VARCHAR(2)): Quarter identifier (Q1, Q2, Q3, Q4)
- `year` (INT): Four-digit year (2023, 2024, etc.)
- `is_weekend` (BOOLEAN): Flag indicating weekend (TRUE/FALSE)

**Design Rationale:**
The date dimension enables time-series analysis, trend identification, and temporal aggregations. Pre-calculating attributes like quarter, day_of_week, and is_weekend eliminates runtime computations. The date_key in YYYYMMDD format provides chronological sorting and is human-readable during debugging.

---

### DIMENSION TABLE: dim_product

**Purpose:** Product dimension storing current and historical product information

**Type:** Slowly Changing Dimension Type 1 (overwrite on change)

**Attributes:**
- `product_key` (INT, PRIMARY KEY, AUTO_INCREMENT): Surrogate key
- `product_id` (VARCHAR(20)): Natural/business key from source system
- `product_name` (VARCHAR(100)): Product name/description
- `category` (VARCHAR(50)): High-level product category (Electronics, Fashion, Groceries)
- `subcategory` (VARCHAR(50)): Detailed product subcategory (Smartphones, Laptops, etc.)
- `unit_price` (DECIMAL(10,2)): Current product price (note: historical prices in fact table)

**Design Rationale:**
The product dimension supports drill-down analysis from category to subcategory to individual products. Surrogate keys (product_key) insulate the data warehouse from source system changes (e.g., if product_id changes). The current unit_price provides reference, while fact_sales.unit_price preserves historical pricing.

---

### DIMENSION TABLE: dim_customer

**Purpose:** Customer dimension for customer segmentation and geographic analysis

**Type:** Slowly Changing Dimension Type 1 (overwrite on change)

**Attributes:**
- `customer_key` (INT, PRIMARY KEY, AUTO_INCREMENT): Surrogate key
- `customer_id` (VARCHAR(20)): Natural/business key from source system
- `customer_name` (VARCHAR(100)): Full customer name
- `city` (VARCHAR(50)): Customer's city of residence
- `state` (VARCHAR(50)): Customer's state/region
- `customer_segment` (VARCHAR(20)): Segmentation category (Premium, Regular, New)

**Design Rationale:**
The customer dimension enables geographic analysis (sales by city/state) and customer segmentation analysis. Including both city and state supports hierarchical rollup (city → state → national). Customer segments enable targeted analysis of customer behavior patterns.

---

## Section 2: Design Decisions (150 words)

### Granularity Choice: Transaction Line-Item Level

I chose transaction line-item granularity (one row per product per order) to maximize analytical flexibility. This detailed grain supports both atomic-level analysis (individual product sales) and aggregated insights (daily totals, monthly trends). It enables drill-down from yearly sales → quarterly → monthly → daily → individual transactions, and drill-across analysis combining customer, product, and time dimensions.

### Surrogate Keys vs. Natural Keys

Surrogate keys (auto-increment integers) provide several advantages: **performance** (integer joins are faster than string joins), **stability** (source system key changes don't break warehouse relationships), **uniformity** (consistent key type across all dimensions), and **independence** (warehouse remains operational even if source systems renumber entities). Natural keys (product_id, customer_id) are retained as attributes for reference and source system reconciliation.

### Drill-Down and Roll-Up Support

This design supports dimensional **drill-down** (Year → Quarter → Month → Day via dim_date; Category → Subcategory → Product via dim_product; State → City → Customer via dim_customer) and **roll-up** (aggregating line items to orders, daily to monthly, individual products to categories). The additive measures (quantity_sold, total_amount) can be meaningfully summed across any dimension combination, enabling flexible OLAP operations.

---

## Section 3: Sample Data Flow

### Source Transaction Example

**Operational System Data:**
```
Order #101
Customer: John Doe (C001)
Date: 2024-01-15
Product: Laptop (P007)
Quantity: 2
Unit Price: ₹50,000
Discount: ₹2,000
Total: ₹98,000
```

### Data Warehouse Transformation

**dim_date Record:**
```
date_key: 20240115
full_date: 2024-01-15
day_of_week: Monday
day_of_month: 15
month: 1
month_name: January
quarter: Q1
year: 2024
is_weekend: FALSE
```

**dim_product Record:**
```
product_key: 5
product_id: P007
product_name: HP Laptop
category: Electronics
subcategory: Laptops
unit_price: 52999.00
```

**dim_customer Record:**
```
customer_key: 12
customer_id: C001
customer_name: John Doe
city: Mumbai
state: Maharashtra
customer_segment: Premium
```

**fact_sales Record:**
```
sale_key: 1
date_key: 20240115
product_key: 5
customer_key: 12
quantity_sold: 2
unit_price: 50000.00
discount_amount: 2000.00
total_amount: 98000.00
```

### Data Flow Process

1. **Extract:** Transaction extracted from operational database (orders + order_items tables)
2. **Dimension Lookup:** 
   - Check if date 2024-01-15 exists in dim_date; if not, insert with date_key=20240115
   - Lookup product P007 in dim_product; retrieve product_key=5
   - Lookup customer C001 in dim_customer; retrieve customer_key=12
3. **Transform:** Calculate total_amount (quantity × unit_price - discount)
4. **Load:** Insert fact record with foreign keys (20240115, 5, 12) and measures
5. **Query:** Analyst queries "Electronics sales in January 2024" by joining fact_sales with dim_date (filter: month=1, year=2024) and dim_product (filter: category='Electronics')

### Benefits of This Design

- **Performance:** Single fact table query retrieves core metrics; dimension joins add descriptive attributes
- **Flexibility:** Same fact supports queries by time, product, customer, or any combination
- **Historical Tracking:** Fact table preserves unit_price at transaction time (even if current price changes)
- **Scalability:** Star schema optimizes for read-heavy analytical workloads
- **Business Alignment:** Structure mirrors how business users think about sales analysis

---

## Section 4: Schema Diagram (Text Representation)

```
┌─────────────────────────────────────────┐
│          DIM_DATE                       │
│─────────────────────────────────────────│
│ PK  date_key        INT                 │
│     full_date       DATE                │
│     day_of_week     VARCHAR(10)         │
│     day_of_month    INT                 │
│     month           INT                 │
│     month_name      VARCHAR(10)         │
│     quarter         VARCHAR(2)          │
│     year            INT                 │
│     is_weekend      BOOLEAN             │
└─────────────┬───────────────────────────┘
              │
              │ 1
              │
              │
              │ M
┌─────────────▼───────────────────────────┐
│          FACT_SALES                     │
│─────────────────────────────────────────│
│ PK  sale_key        INT (AUTO)          │
│ FK  date_key        INT        ─────────┤
│ FK  product_key     INT        ─────────┤
│ FK  customer_key    INT        ─────────┤
│     quantity_sold   INT                 │
│     unit_price      DECIMAL(10,2)       │
│     discount_amount DECIMAL(10,2)       │
│     total_amount    DECIMAL(10,2)       │
└─────────────┬───────┬───────────────────┘
              │       │
          M   │       │   M
              │       │
          1   │       │   1
              │       │
┌─────────────▼───────┴─────────────────┐ ┌─────────────────────────────────┐
│          DIM_PRODUCT                  │ │      DIM_CUSTOMER               │
│───────────────────────────────────────│ │─────────────────────────────────│
│ PK  product_key    INT (AUTO)         │ │ PK  customer_key  INT (AUTO)    │
│     product_id     VARCHAR(20)        │ │     customer_id   VARCHAR(20)   │
│     product_name   VARCHAR(100)       │ │     customer_name VARCHAR(100)  │
│     category       VARCHAR(50)        │ │     city          VARCHAR(50)   │
│     subcategory    VARCHAR(50)        │ │     state         VARCHAR(50)   │
│     unit_price     DECIMAL(10,2)      │ │     customer_     VARCHAR(20)   │
│                                       │ │     segment                     │
└───────────────────────────────────────┘ └─────────────────────────────────┘
```

**Schema Type:** Star Schema

**Characteristics:**
- **One central fact table** (fact_sales) containing measures
- **Three dimension tables** radiating from the fact (dim_date, dim_product, dim_customer)
- **Denormalized dimensions** (no dimension hierarchies broken into separate tables)
- **Simplified joins** (fact table joins directly to each dimension, no chaining required)

**Cardinality:**
- One date can appear in many sales transactions (1:M)
- One product can appear in many sales transactions (1:M)
- One customer can appear in many sales transactions (1:M)
- Each sales fact references exactly one date, one product, one customer (M:1 to each dimension)

---

## Section 5: Analytical Capabilities

This star schema design supports:

### Slice and Dice Operations
- **Slice:** View sales for a specific time period (Q1 2024)
- **Dice:** View sales for Electronics in Mumbai during weekends
- **Pivot:** Rotate analysis from time-based to product-based view

### Drill-Down Analysis
- Year → Quarter → Month → Day (via dim_date)
- Category → Subcategory → Product (via dim_product)
- State → City → Customer (via dim_customer)

### Roll-Up Aggregations
- Daily sales → Monthly sales → Quarterly sales
- Product-level sales → Subcategory sales → Category sales
- Customer-level → City-level → State-level

### Common Business Questions Answered
1. "What are total sales by category per month?"
2. "Which customers in Mumbai purchased Electronics in Q1 2024?"
3. "What is the revenue trend for weekends vs. weekdays?"
4. "Which products had the highest discount amounts?"
5. "What is the average order value by customer segment?"

---

*This star schema design provides a robust foundation for FlexiMart's analytical reporting, balancing simplicity, performance, and analytical flexibility.*
