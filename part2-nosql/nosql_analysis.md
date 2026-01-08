# NoSQL Database Analysis for FlexiMart Product Catalog

## Section A: Limitations of RDBMS (150 words)

The current relational database faces significant challenges when handling FlexiMart's expanding product catalog. First, **schema rigidity** creates problems when products have varying attributes—laptops require specifications like RAM and processor, while shoes need size and color. Adding new attributes requires ALTER TABLE operations and leaves NULL values for irrelevant products, wasting storage. Second, **frequent schema changes** become operational bottlenecks; introducing new product categories demands database migrations, downtime, and careful version control. Third, **nested data storage** is problematic for customer reviews. Storing reviews in a relational model requires a separate reviews table with foreign keys, leading to complex JOIN operations that degrade performance. Retrieving a product with its reviews requires multiple queries or expensive joins. Additionally, product specifications stored as separate rows in an EAV (Entity-Attribute-Value) pattern create query complexity and poor performance. These limitations make RDBMS inflexible for rapidly evolving e-commerce catalogs where product diversity and agile development are critical business requirements.

---

## Section B: NoSQL Benefits (150 words)

MongoDB addresses these relational limitations through three key capabilities. First, **flexible schema** using document structure allows each product to have unique attributes without predefined columns. A laptop document contains `{ram: "16GB", processor: "M2"}` while a shoe document has `{size: [7,8,9], color: ["black","white"]}`. New product types are added instantly without schema modifications or migrations. Second, **embedded documents** enable storing reviews directly within product documents as nested arrays: `reviews: [{user: "U001", rating: 5, comment: "Great!"}]`. This eliminates JOIN operations, as a single query retrieves both product and review data, dramatically improving read performance. Third, **horizontal scalability** through sharding distributes data across multiple servers, handling massive product catalogs efficiently. MongoDB's document model mirrors JSON structures used in modern applications, reducing impedance mismatch. The schema-less nature accelerates development cycles, allowing developers to iterate quickly on product features without coordinating database changes across teams.

---

## Section C: Trade-offs (100 words)

Despite its advantages, MongoDB has notable disadvantages for product catalogs. First, **lack of ACID transactions across documents** (in older versions) means complex operations involving multiple products and inventory updates may face consistency issues, requiring application-level transaction management. While modern MongoDB supports multi-document transactions, they incur performance overhead. Second, **data redundancy and inconsistency** can occur with embedded documents. If a customer's username changes, all reviews containing that username must be updated across multiple product documents, unlike a relational model where one user table update suffices. This denormalization trades storage efficiency and update complexity for read performance, requiring careful design decisions.

---

## Conclusion

For FlexiMart's evolving product catalog with diverse attributes and nested review data, MongoDB's flexible schema and embedded documents provide significant advantages over traditional RDBMS. However, careful consideration of transaction requirements and update patterns is essential for optimal implementation.
