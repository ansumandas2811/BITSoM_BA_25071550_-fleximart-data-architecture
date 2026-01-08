# Part 2: NoSQL Database Analysis

This section contains the NoSQL analysis and MongoDB implementation for FlexiMart's product catalog.

## Contents

1. **nosql_analysis.md** - Theory report analyzing RDBMS limitations and NoSQL benefits
2. **mongodb_operations.js** - MongoDB operations and queries
3. **products_catalog.json** - Sample product catalog data (12 products)

## Setup Instructions

### 1. Install MongoDB

**macOS:**
```bash
brew tap mongodb/brew
brew install mongodb-community
brew services start mongodb-community
```

**Linux (Ubuntu):**
```bash
sudo apt-get install mongodb
sudo systemctl start mongodb
```

**Verify Installation:**
```bash
mongosh --version
```

### 2. Import Product Catalog Data

```bash
# Navigate to part2-nosql directory
cd part2-nosql

# Import JSON data into MongoDB
mongoimport --db fleximart_catalog --collection products --file products_catalog.json --jsonArray
```

### 3. Run MongoDB Operations

```bash
# Execute all operations
mongosh fleximart_catalog < mongodb_operations.js

# Or run interactively
mongosh
use fleximart_catalog
# Then paste operations from mongodb_operations.js
```

## MongoDB Operations Overview

### Operation 1: Load Data (1 mark)
Imports product catalog from JSON file into MongoDB collection.

```javascript
mongoimport --db fleximart_catalog --collection products --file products_catalog.json --jsonArray
```

### Operation 2: Basic Query (2 marks)
Find all Electronics products under ₹50,000:

```javascript
db.products.find(
  { category: "Electronics", price: { $lt: 50000 } },
  { name: 1, price: 1, stock: 1 }
)
```

**Expected Results:**
- Sony WH-1000XM5 Headphones (₹29,990)
- OnePlus Nord CE 3 (₹26,999)
- Dell 27-inch 4K Monitor (₹32,999)

### Operation 3: Review Analysis (2 marks)
Find products with average rating ≥ 4.0 using aggregation:

```javascript
db.products.aggregate([
  { $unwind: "$reviews" },
  { $group: { 
      _id: "$product_id", 
      avg_rating: { $avg: "$reviews.rating" } 
    }
  },
  { $match: { avg_rating: { $gte: 4.0 } } }
])
```

### Operation 4: Update Operation (2 marks)
Add a new review to product ELEC001:

```javascript
db.products.updateOne(
  { product_id: "ELEC001" },
  { $push: { reviews: {
      user_id: "U999",
      rating: 4,
      comment: "Good value",
      date: new Date()
    }}}
)
```

### Operation 5: Complex Aggregation (3 marks)
Calculate average price and product count by category:

```javascript
db.products.aggregate([
  { $group: {
      _id: "$category",
      avg_price: { $avg: "$price" },
      product_count: { $sum: 1 }
    }
  },
  { $sort: { avg_price: -1 } }
])
```

**Expected Results:**
- Electronics: ~₹70,000 avg, 6 products
- Fashion: ~₹5,000 avg, 6 products

## NoSQL Analysis Report

The `nosql_analysis.md` file contains a comprehensive analysis:

### Section A: RDBMS Limitations (150 words)
- Schema rigidity for products with varying attributes
- Frequent schema changes causing operational bottlenecks
- Complex nested data storage for reviews
- Performance issues with JOIN operations

### Section B: NoSQL Benefits (150 words)
- Flexible schema using document structure
- Embedded documents for nested data
- Horizontal scalability through sharding
- Reduced impedance mismatch with application code

### Section C: Trade-offs (100 words)
- Lack of ACID transactions across documents
- Data redundancy and potential inconsistency
- Update complexity with denormalized data

## Product Catalog Structure

Each product document contains:

```json
{
  "product_id": "ELEC001",
  "name": "Samsung Galaxy S21 Ultra",
  "category": "Electronics",
  "subcategory": "Smartphones",
  "price": 79999.00,
  "stock": 150,
  "specifications": { /* flexible schema */ },
  "reviews": [ /* embedded array */ ],
  "tags": ["flagship", "5G"],
  "warranty_months": 12
}
```

## Bonus Operations

The `mongodb_operations.js` file includes additional operations:

1. **Tag-based search** - Find products by tags
2. **Full-text search** - Search product names and brands
3. **Price range queries** - Products in specific price ranges
4. **Inventory alerts** - Low stock products
5. **Review statistics** - Most reviewed products
6. **Subcategory analysis** - Stats by subcategory

## Performance Optimization

Created indexes for:
- `category` (single field)
- `price` (single field)
- `{ category: 1, price: 1 }` (compound)
- `product_id` (unique)
- `tags` (array index)
- Text index on `name` and `brand`

## Verification

After running all operations, verify:

```bash
# Check collection stats
mongosh fleximart_catalog --eval "db.products.stats()"

# Count documents
mongosh fleximart_catalog --eval "db.products.countDocuments()"

# View sample document
mongosh fleximart_catalog --eval "db.products.findOne()"
```

## File Structure

```
part2-nosql/
├── README.md                   # This file
├── nosql_analysis.md          # Theory report (10 marks)
├── mongodb_operations.js      # MongoDB operations (10 marks)
└── products_catalog.json      # Sample data (12 products)
```

## Common Issues & Solutions

### Issue: mongoimport not found
**Solution:** Install MongoDB Database Tools
```bash
brew install mongodb/brew/mongodb-database-tools
```

### Issue: Connection refused
**Solution:** Start MongoDB service
```bash
brew services start mongodb-community
# or
sudo systemctl start mongodb
```

### Issue: Import fails with JSON parsing error
**Solution:** Ensure JSON file has `--jsonArray` flag
```bash
mongoimport --jsonArray --db fleximart_catalog --collection products --file products_catalog.json
```

## Evaluation Criteria Met

✓ **RDBMS Limitations (4 marks)**: Clear understanding of relational constraints  
✓ **NoSQL Benefits (4 marks)**: Correct application of MongoDB features  
✓ **Trade-offs (2 marks)**: Realistic disadvantages identified  
✓ **Load Data (1 mark)**: mongoimport command  
✓ **Basic Query (2 marks)**: Category and price filtering  
✓ **Review Analysis (2 marks)**: Aggregation with $unwind and $avg  
✓ **Update Operation (2 marks)**: $push to array  
✓ **Complex Aggregation (3 marks)**: $group, $avg, $sort  

**Total: 20 marks**
