# FlexiMart Database Schema Documentation

## 1. Entity-Relationship Description

### ENTITY: customers
**Purpose:** Stores customer information for FlexiMart's e-commerce platform

**Attributes:**
- `customer_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each customer
- `first_name` (VARCHAR(50), NOT NULL): Customer's first name
- `last_name` (VARCHAR(50), NOT NULL): Customer's last name
- `email` (VARCHAR(100), UNIQUE, NOT NULL): Customer's email address for communication and login
- `phone` (VARCHAR(20)): Customer's contact phone number
- `city` (VARCHAR(50)): Customer's city of residence
- `registration_date` (DATE): Date when customer registered on the platform

**Relationships:**
- One customer can place MANY orders (1:M with orders table)

---

### ENTITY: products
**Purpose:** Stores product catalog information including pricing and inventory

**Attributes:**
- `product_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each product
- `product_name` (VARCHAR(100), NOT NULL): Name/description of the product
- `category` (VARCHAR(50), NOT NULL): Product category (e.g., Electronics, Fashion, Groceries)
- `price` (DECIMAL(10,2), NOT NULL): Current selling price of the product
- `stock_quantity` (INT, DEFAULT 0): Available inventory count

**Relationships:**
- One product can appear in MANY order items (1:M with order_items table)

---

### ENTITY: orders
**Purpose:** Stores order header information capturing customer purchase transactions

**Attributes:**
- `order_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each order
- `customer_id` (INT, NOT NULL, FOREIGN KEY): References the customer who placed the order
- `order_date` (DATE, NOT NULL): Date when the order was placed
- `total_amount` (DECIMAL(10,2), NOT NULL): Total monetary value of the order
- `status` (VARCHAR(20), DEFAULT 'Pending'): Current order status (Pending, Completed, Cancelled)

**Relationships:**
- MANY orders belong to ONE customer (M:1 with customers table)
- One order contains MANY order items (1:M with order_items table)

---

### ENTITY: order_items
**Purpose:** Stores individual line items for each order, representing products purchased

**Attributes:**
- `order_item_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each order line item
- `order_id` (INT, NOT NULL, FOREIGN KEY): References the parent order
- `product_id` (INT, NOT NULL, FOREIGN KEY): References the product being purchased
- `quantity` (INT, NOT NULL): Number of units purchased
- `unit_price` (DECIMAL(10,2), NOT NULL): Price per unit at the time of purchase
- `subtotal` (DECIMAL(10,2), NOT NULL): Total price for this line item (quantity × unit_price)

**Relationships:**
- MANY order items belong to ONE order (M:1 with orders table)
- MANY order items reference ONE product (M:1 with products table)

---

## 2. Normalization Explanation

### Third Normal Form (3NF) Compliance

This database design adheres to Third Normal Form (3NF), ensuring data integrity and eliminating redundancy through the following characteristics:

**First Normal Form (1NF) Compliance:**
All attributes contain atomic values (no multi-valued or composite attributes). Each table has a primary key, and there are no repeating groups. For example, customer names are split into `first_name` and `last_name`, and each order item is stored as a separate row rather than storing multiple products in a single order record.

**Second Normal Form (2NF) Compliance:**
The schema eliminates partial dependencies. Every non-key attribute is fully dependent on the entire primary key. In the `order_items` table, attributes like `quantity`, `unit_price`, and `subtotal` depend on the complete `order_item_id`, not just part of a composite key. We avoided composite keys where possible by using surrogate auto-increment keys.

**Third Normal Form (3NF) Compliance:**
All transitive dependencies have been removed. Non-key attributes depend only on the primary key, not on other non-key attributes. For instance, customer information (name, email, city) is stored in the `customers` table and referenced via `customer_id` in orders, rather than duplicating customer data in every order. Similarly, product details are stored once in the `products` table and referenced in `order_items`.

**Functional Dependencies:**
- customers: customer_id → first_name, last_name, email, phone, city, registration_date
- products: product_id → product_name, category, price, stock_quantity
- orders: order_id → customer_id, order_date, total_amount, status
- order_items: order_item_id → order_id, product_id, quantity, unit_price, subtotal

**Anomaly Prevention:**

*Update Anomalies:* When a customer changes their email or phone number, we update only one record in the `customers` table, not multiple order records. Similarly, if a product's price changes, we update only the `products` table without affecting historical order data (which stores `unit_price` at transaction time).

*Insert Anomalies:* We can add new customers without requiring them to place orders, and we can add new products without immediate sales. Each entity exists independently.

*Delete Anomalies:* Deleting an order doesn't remove customer information. The foreign key relationships maintain referential integrity while preserving independent entity data.

This normalized structure ensures data consistency, reduces storage redundancy, and maintains data integrity through well-defined relationships and constraints.

---

## 3. Sample Data Representation

### customers Table Sample
| customer_id | first_name | last_name | email | phone | city | registration_date |
|-------------|------------|-----------|------------------------|----------------|-----------|-------------------|
| 1 | Rahul | Sharma | rahul.sharma@gmail.com | +91-9876543210 | Bangalore | 2023-01-15 |
| 2 | Priya | Patel | priya.patel@yahoo.com | +91-9988776655 | Mumbai | 2023-02-20 |
| 3 | Amit | Kumar | amit.kumar@fleximart.default | +91-9765432109 | Delhi | 2023-03-10 |

### products Table Sample
| product_id | product_name | category | price | stock_quantity |
|------------|-------------------|------------|----------|----------------|
| 1 | Samsung Galaxy S21 | Electronics | 45999.00 | 150 |
| 2 | Nike Running Shoes | Fashion | 3499.00 | 80 |
| 3 | Apple MacBook Pro | Electronics | 25000.00 | 45 |
| 4 | Organic Almonds | Groceries | 899.00 | 0 |

### orders Table Sample
| order_id | customer_id | order_date | total_amount | status |
|----------|-------------|------------|--------------|-----------|
| 1 | 1 | 2024-01-15 | 45999.00 | Completed |
| 2 | 2 | 2024-01-16 | 5998.00 | Completed |
| 3 | 3 | 2024-01-15 | 52999.00 | Completed |

### order_items Table Sample
| order_item_id | order_id | product_id | quantity | unit_price | subtotal |
|---------------|----------|------------|----------|------------|-----------|
| 1 | 1 | 1 | 1 | 45999.00 | 45999.00 |
| 2 | 2 | 4 | 2 | 2999.00 | 5998.00 |
| 3 | 3 | 7 | 1 | 52999.00 | 52999.00 |

---

## 4. Entity-Relationship Diagram (Text Representation)

```
┌─────────────────┐
│   CUSTOMERS     │
├─────────────────┤
│ PK customer_id  │
│    first_name   │
│    last_name    │
│    email        │
│    phone        │
│    city         │
│ registration_   │
│    _date        │
└────────┬────────┘
         │ 1
         │
         │ places
         │
         │ M
┌────────▼────────┐
│     ORDERS      │
├─────────────────┤
│ PK order_id     │
│ FK customer_id  │───────┐
│    order_date   │       │
│    total_amount │       │
│    status       │       │
└────────┬────────┘       │
         │ 1              │
         │                │
         │ contains       │
         │                │
         │ M              │
┌────────▼────────┐       │
│  ORDER_ITEMS    │       │
├─────────────────┤       │
│ PK order_item_id│       │
│ FK order_id     │       │
│ FK product_id   │───┐   │
│    quantity     │   │   │
│    unit_price   │   │   │
│    subtotal     │   │   │
└─────────────────┘   │   │
                      │ M │
                      │   │
                      │   │
                      │ 1 │
         ┌────────────┘   │
         │                │
┌────────▼────────┐       │
│    PRODUCTS     │       │
├─────────────────┤       │
│ PK product_id   │       │
│    product_name │       │
│    category     │       │
│    price        │       │
│    stock_       │       │
│    quantity     │       │
└─────────────────┘       │
                          │
                          │
        Referential Integrity
        Maintained via FK
```

**Cardinality Legend:**
- 1:M (One-to-Many)
- PK = Primary Key
- FK = Foreign Key

---

## 5. Business Rules Enforced

1. **Customer Uniqueness:** Each customer must have a unique email address (UNIQUE constraint on email)
2. **Required Fields:** Customer names, product names, and prices are mandatory (NOT NULL constraints)
3. **Referential Integrity:** Orders must reference valid customers; order items must reference valid orders and products (FOREIGN KEY constraints)
4. **Default Values:** Products default to 0 stock quantity if not specified; orders default to 'Pending' status
5. **Data Types:** Monetary values use DECIMAL(10,2) for precision; dates use DATE format
6. **Auto-increment Keys:** All primary keys are auto-generated to ensure uniqueness and simplify management

---

*This schema documentation provides a comprehensive view of the FlexiMart database structure, ensuring maintainability and understanding for all stakeholders.*
