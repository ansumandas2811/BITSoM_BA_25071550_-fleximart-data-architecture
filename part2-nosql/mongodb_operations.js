// ============================================================================
// FlexiMart MongoDB Operations
// Part 2.2: MongoDB Implementation (Practical)
// ============================================================================

// Use or create the fleximart_catalog database
use fleximart_catalog;

// ============================================================================
// Operation 1: Load Data (1 mark)
// ============================================================================
// Import the provided JSON file into collection 'products'
// Run this command in terminal (not in mongosh):
// mongoimport --db fleximart_catalog --collection products --file products_catalog.json --jsonArray

// Alternative: Insert documents programmatically
// Load the JSON data (if running in mongosh with the JSON already loaded)

// Clear existing data (optional, for clean start)
db.products.drop();

// Insert sample products - in practice, use mongoimport for the full dataset
// This shows the structure for manual insertion
db.products.insertMany([
  {
    "product_id": "ELEC001",
    "name": "Samsung Galaxy S21 Ultra",
    "category": "Electronics",
    "subcategory": "Smartphones",
    "price": 79999.00,
    "stock": 150,
    "specifications": {
      "brand": "Samsung",
      "ram": "12GB",
      "storage": "256GB"
    },
    "reviews": [
      {"user_id": "U001", "username": "TechGuru", "rating": 5, "comment": "Excellent phone!", "date": "2024-01-15"}
    ],
    "tags": ["flagship", "5G", "android"]
  }
  // ... additional products would be loaded via mongoimport
]);

print("✓ Data loading complete. Use mongoimport for full dataset.");
print("  Command: mongoimport --db fleximart_catalog --collection products --file products_catalog.json --jsonArray");


// ============================================================================
// Operation 2: Basic Query (2 marks)
// ============================================================================
// Find all products in "Electronics" category with price less than 50000
// Return only: name, price, stock

print("\n============================================================================");
print("Operation 2: Electronics products under ₹50,000");
print("============================================================================\n");

db.products.find(
  {
    category: "Electronics",
    price: { $lt: 50000 }
  },
  {
    _id: 0,
    name: 1,
    price: 1,
    stock: 1
  }
).pretty();

// Alternative with better formatting
db.products.aggregate([
  {
    $match: {
      category: "Electronics",
      price: { $lt: 50000 }
    }
  },
  {
    $project: {
      _id: 0,
      name: 1,
      price: 1,
      stock: 1
    }
  },
  {
    $sort: { price: 1 }
  }
]);


// ============================================================================
// Operation 3: Review Analysis (2 marks)
// ============================================================================
// Find all products that have average rating >= 4.0
// Use aggregation to calculate average from reviews array

print("\n============================================================================");
print("Operation 3: Products with average rating >= 4.0");
print("============================================================================\n");

db.products.aggregate([
  {
    // Unwind the reviews array to process each review
    $unwind: "$reviews"
  },
  {
    // Group by product and calculate average rating
    $group: {
      _id: "$product_id",
      product_name: { $first: "$name" },
      category: { $first: "$category" },
      price: { $first: "$price" },
      avg_rating: { $avg: "$reviews.rating" },
      review_count: { $sum: 1 }
    }
  },
  {
    // Filter products with average rating >= 4.0
    $match: {
      avg_rating: { $gte: 4.0 }
    }
  },
  {
    // Format output
    $project: {
      _id: 0,
      product_id: "$_id",
      product_name: 1,
      category: 1,
      price: 1,
      avg_rating: { $round: ["$avg_rating", 2] },
      review_count: 1
    }
  },
  {
    // Sort by average rating descending
    $sort: { avg_rating: -1 }
  }
]);


// ============================================================================
// Operation 4: Update Operation (2 marks)
// ============================================================================
// Add a new review to product "ELEC001"
// Review: {user_id: "U999", username: "NewUser", rating: 4, 
//          comment: "Good value", date: ISODate()}

print("\n============================================================================");
print("Operation 4: Adding new review to ELEC001");
print("============================================================================\n");

db.products.updateOne(
  { product_id: "ELEC001" },
  {
    $push: {
      reviews: {
        user_id: "U999",
        username: "NewUser",
        rating: 4,
        comment: "Good value",
        date: new Date()
      }
    }
  }
);

// Verify the update
print("✓ Review added. Verifying update:");
db.products.find(
  { product_id: "ELEC001" },
  { name: 1, reviews: 1 }
).pretty();


// ============================================================================
// Operation 5: Complex Aggregation (3 marks)
// ============================================================================
// Calculate average price by category
// Return: category, avg_price, product_count
// Sort by avg_price descending

print("\n============================================================================");
print("Operation 5: Average price and product count by category");
print("============================================================================\n");

db.products.aggregate([
  {
    // Group by category
    $group: {
      _id: "$category",
      avg_price: { $avg: "$price" },
      product_count: { $sum: 1 },
      total_stock: { $sum: "$stock" },
      min_price: { $min: "$price" },
      max_price: { $max: "$price" }
    }
  },
  {
    // Format output
    $project: {
      _id: 0,
      category: "$_id",
      avg_price: { $round: ["$avg_price", 2] },
      product_count: 1,
      total_stock: 1,
      price_range: {
        $concat: [
          "₹", { $toString: "$min_price" },
          " - ₹", { $toString: "$max_price" }
        ]
      }
    }
  },
  {
    // Sort by average price descending
    $sort: { avg_price: -1 }
  }
]);


// ============================================================================
// BONUS OPERATIONS: Additional MongoDB Capabilities
// ============================================================================

print("\n============================================================================");
print("BONUS: Additional MongoDB Operations");
print("============================================================================\n");

// Bonus 1: Products with specific tags
print("--- Bonus 1: Find products with 'flagship' tag ---");
db.products.find(
  { tags: "flagship" },
  { name: 1, price: 1, tags: 1 }
).pretty();


// Bonus 2: Full-text search on product names
print("\n--- Bonus 2: Text search for 'Samsung' ---");
// First create text index
db.products.createIndex({ name: "text", "specifications.brand": "text" });

db.products.find(
  { $text: { $search: "Samsung" } },
  { name: 1, price: 1, score: { $meta: "textScore" } }
).sort({ score: { $meta: "textScore" } });


// Bonus 3: Products by price range
print("\n--- Bonus 3: Products in ₹10,000 - ₹50,000 range ---");
db.products.aggregate([
  {
    $match: {
      price: { $gte: 10000, $lte: 50000 }
    }
  },
  {
    $project: {
      _id: 0,
      name: 1,
      category: 1,
      price: 1
    }
  },
  {
    $sort: { price: 1 }
  }
]);


// Bonus 4: Products with low stock (inventory alert)
print("\n--- Bonus 4: Low stock products (< 50 units) ---");
db.products.find(
  { stock: { $lt: 50 } },
  { name: 1, stock: 1, category: 1 }
).sort({ stock: 1 });


// Bonus 5: Most reviewed products
print("\n--- Bonus 5: Products with most reviews ---");
db.products.aggregate([
  {
    $project: {
      name: 1,
      category: 1,
      review_count: { $size: "$reviews" }
    }
  },
  {
    $sort: { review_count: -1 }
  },
  {
    $limit: 5
  }
]);


// Bonus 6: Products by subcategory with stats
print("\n--- Bonus 6: Subcategory statistics ---");
db.products.aggregate([
  {
    $group: {
      _id: {
        category: "$category",
        subcategory: "$subcategory"
      },
      product_count: { $sum: 1 },
      avg_price: { $avg: "$price" },
      total_stock: { $sum: "$stock" }
    }
  },
  {
    $project: {
      _id: 0,
      category: "$_id.category",
      subcategory: "$_id.subcategory",
      product_count: 1,
      avg_price: { $round: ["$avg_price", 2] },
      total_stock: 1
    }
  },
  {
    $sort: { category: 1, subcategory: 1 }
  }
]);


// ============================================================================
// Create Indexes for Performance
// ============================================================================

print("\n============================================================================");
print("Creating indexes for better query performance");
print("============================================================================\n");

// Index on category for faster category queries
db.products.createIndex({ category: 1 });

// Index on price for range queries
db.products.createIndex({ price: 1 });

// Compound index for category and price
db.products.createIndex({ category: 1, price: 1 });

// Index on product_id for faster lookups
db.products.createIndex({ product_id: 1 }, { unique: true });

// Index on tags for array queries
db.products.createIndex({ tags: 1 });

print("✓ Indexes created successfully");

// Display all indexes
print("\n--- Current indexes on products collection ---");
db.products.getIndexes();


// ============================================================================
// Summary Statistics
// ============================================================================

print("\n============================================================================");
print("Database Summary Statistics");
print("============================================================================\n");

// Total products
print("Total products: " + db.products.countDocuments());

// Products by category
print("\n--- Products by category ---");
db.products.aggregate([
  { $group: { _id: "$category", count: { $sum: 1 } } },
  { $sort: { count: -1 } }
]).forEach(printjson);

// Overall statistics
print("\n--- Overall statistics ---");
db.products.aggregate([
  {
    $group: {
      _id: null,
      total_products: { $sum: 1 },
      avg_price: { $avg: "$price" },
      total_stock_value: { $sum: { $multiply: ["$price", "$stock"] } },
      total_inventory: { $sum: "$stock" }
    }
  },
  {
    $project: {
      _id: 0,
      total_products: 1,
      avg_price: { $round: ["$avg_price", 2] },
      total_stock_value: { $round: ["$total_stock_value", 2] },
      total_inventory: 1
    }
  }
]).forEach(printjson);

print("\n============================================================================");
print("✓ All MongoDB operations completed successfully!");
print("============================================================================\n");
