"""
FlexiMart ETL Pipeline
Author: Data Engineering Team
Date: January 2026

This script performs Extract, Transform, and Load operations for FlexiMart's
customer, product, and sales data from CSV files to a MySQL database.
"""

import pandas as pd
import mysql.connector
from mysql.connector import Error
import re
from datetime import datetime
import logging

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler('etl_pipeline.log'),
        logging.StreamHandler()
    ]
)

# Database configuration
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'your_password',  # Update with your MySQL password
    'database': 'fleximart'
}


class ETLPipeline:
    """ETL Pipeline for FlexiMart data processing"""
    
    def __init__(self):
        self.connection = None
        self.cursor = None
        self.quality_report = {
            'customers': {'processed': 0, 'duplicates': 0, 'missing': 0, 'loaded': 0},
            'products': {'processed': 0, 'duplicates': 0, 'missing': 0, 'loaded': 0},
            'sales': {'processed': 0, 'duplicates': 0, 'missing': 0, 'loaded': 0}
        }
    
    def connect_db(self):
        """Establish database connection"""
        try:
            self.connection = mysql.connector.connect(**DB_CONFIG)
            self.cursor = self.connection.cursor()
            logging.info("✓ Database connection established successfully")
            return True
        except Error as e:
            logging.error(f"✗ Database connection failed: {e}")
            return False
    
    def close_db(self):
        """Close database connection"""
        if self.cursor:
            self.cursor.close()
        if self.connection:
            self.connection.close()
        logging.info("✓ Database connection closed")
    
    # ==================== EXTRACT ====================
    
    def extract_customers(self, filepath):
        """Extract customer data from CSV"""
        logging.info(f"Extracting customers from {filepath}")
        df = pd.read_csv(filepath)
        self.quality_report['customers']['processed'] = len(df)
        logging.info(f"✓ Extracted {len(df)} customer records")
        return df
    
    def extract_products(self, filepath):
        """Extract product data from CSV"""
        logging.info(f"Extracting products from {filepath}")
        df = pd.read_csv(filepath)
        self.quality_report['products']['processed'] = len(df)
        logging.info(f"✓ Extracted {len(df)} product records")
        return df
    
    def extract_sales(self, filepath):
        """Extract sales data from CSV"""
        logging.info(f"Extracting sales from {filepath}")
        df = pd.read_csv(filepath)
        self.quality_report['sales']['processed'] = len(df)
        logging.info(f"✓ Extracted {len(df)} sales records")
        return df
    
    # ==================== TRANSFORM ====================
    
    def standardize_phone(self, phone):
        """Standardize phone format to +91-XXXXXXXXXX"""
        if pd.isna(phone):
            return None
        
        # Remove all non-digit characters
        phone_str = str(phone)
        digits = re.sub(r'\D', '', phone_str)
        
        # Remove leading 0 if present
        if digits.startswith('0'):
            digits = digits[1:]
        
        # Remove country code if present
        if digits.startswith('91') and len(digits) > 10:
            digits = digits[2:]
        
        # Format as +91-XXXXXXXXXX
        if len(digits) == 10:
            return f"+91-{digits}"
        return None
    
    def standardize_date(self, date_str):
        """Convert various date formats to YYYY-MM-DD"""
        if pd.isna(date_str):
            return None
        
        date_formats = [
            '%Y-%m-%d',      # 2024-01-15
            '%d/%m/%Y',      # 15/01/2024
            '%m-%d-%Y',      # 01-15-2024
            '%d-%m-%Y',      # 15-01-2024
            '%m/%d/%Y',      # 01/15/2024
        ]
        
        for fmt in date_formats:
            try:
                dt = datetime.strptime(str(date_str), fmt)
                return dt.strftime('%Y-%m-%d')
            except ValueError:
                continue
        
        logging.warning(f"Could not parse date: {date_str}")
        return None
    
    def standardize_category(self, category):
        """Standardize category names to Title Case"""
        if pd.isna(category):
            return None
        return str(category).strip().title()
    
    def transform_customers(self, df):
        """Transform customer data"""
        logging.info("Transforming customer data...")
        
        # Remove duplicates
        initial_count = len(df)
        df = df.drop_duplicates(subset=['customer_id'], keep='first')
        duplicates = initial_count - len(df)
        self.quality_report['customers']['duplicates'] = duplicates
        logging.info(f"✓ Removed {duplicates} duplicate customer records")
        
        # Handle missing emails - generate default email
        missing_emails = df['email'].isna().sum()
        self.quality_report['customers']['missing'] += missing_emails
        df.loc[df['email'].isna(), 'email'] = df.apply(
            lambda x: f"{x['first_name'].lower()}.{x['last_name'].lower()}@fleximart.default" 
            if pd.isna(x['email']) else x['email'], axis=1
        )
        logging.info(f"✓ Handled {missing_emails} missing emails")
        
        # Standardize phone numbers
        df['phone'] = df['phone'].apply(self.standardize_phone)
        
        # Standardize dates
        df['registration_date'] = df['registration_date'].apply(self.standardize_date)
        
        # Clean text fields (remove extra spaces)
        df['first_name'] = df['first_name'].str.strip()
        df['last_name'] = df['last_name'].str.strip()
        df['city'] = df['city'].str.strip().str.title()
        
        logging.info(f"✓ Customer data transformation complete: {len(df)} records")
        return df
    
    def transform_products(self, df):
        """Transform product data"""
        logging.info("Transforming product data...")
        
        # Remove duplicates
        initial_count = len(df)
        df = df.drop_duplicates(subset=['product_id'], keep='first')
        duplicates = initial_count - len(df)
        self.quality_report['products']['duplicates'] = duplicates
        logging.info(f"✓ Removed {duplicates} duplicate product records")
        
        # Handle missing prices - use category average or default
        missing_prices = df['price'].isna().sum()
        self.quality_report['products']['missing'] += missing_prices
        
        # Set default prices based on category
        price_defaults = {
            'Electronics': 25000.00,
            'Fashion': 2000.00,
            'Groceries': 500.00
        }
        
        for category, default_price in price_defaults.items():
            mask = (df['price'].isna()) & (df['category'].str.lower() == category.lower())
            df.loc[mask, 'price'] = default_price
        
        logging.info(f"✓ Handled {missing_prices} missing prices")
        
        # Handle missing stock - default to 0
        missing_stock = df['stock_quantity'].isna().sum()
        self.quality_report['products']['missing'] += missing_stock
        df['stock_quantity'] = df['stock_quantity'].fillna(0).astype(int)
        logging.info(f"✓ Handled {missing_stock} missing stock values")
        
        # Standardize category names
        df['category'] = df['category'].apply(self.standardize_category)
        
        # Clean product names (remove extra spaces)
        df['product_name'] = df['product_name'].str.strip()
        
        logging.info(f"✓ Product data transformation complete: {len(df)} records")
        return df
    
    def transform_sales(self, df):
        """Transform sales data"""
        logging.info("Transforming sales data...")
        
        # Remove duplicate transactions
        initial_count = len(df)
        df = df.drop_duplicates(subset=['transaction_id'], keep='first')
        duplicates = initial_count - len(df)
        self.quality_report['sales']['duplicates'] = duplicates
        logging.info(f"✓ Removed {duplicates} duplicate sales records")
        
        # Remove records with missing customer_id or product_id
        missing_customer = df['customer_id'].isna().sum()
        missing_product = df['product_id'].isna().sum()
        self.quality_report['sales']['missing'] = missing_customer + missing_product
        
        df = df.dropna(subset=['customer_id', 'product_id'])
        logging.info(f"✓ Removed {missing_customer} records with missing customer_id")
        logging.info(f"✓ Removed {missing_product} records with missing product_id")
        
        # Standardize dates
        df['transaction_date'] = df['transaction_date'].apply(self.standardize_date)
        
        # Remove any remaining records with invalid dates
        df = df.dropna(subset=['transaction_date'])
        
        logging.info(f"✓ Sales data transformation complete: {len(df)} records")
        return df
    
    # ==================== LOAD ====================
    
    def load_customers(self, df):
        """Load customer data into database"""
        logging.info("Loading customer data into database...")
        loaded = 0
        
        # Map customer_id to auto-increment by creating a mapping
        customer_mapping = {}
        
        for idx, row in df.iterrows():
            try:
                query = """
                    INSERT INTO customers (first_name, last_name, email, phone, city, registration_date)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """
                values = (
                    row['first_name'],
                    row['last_name'],
                    row['email'],
                    row['phone'],
                    row['city'],
                    row['registration_date']
                )
                self.cursor.execute(query, values)
                customer_mapping[row['customer_id']] = self.cursor.lastrowid
                loaded += 1
            except Error as e:
                logging.error(f"Error loading customer {row['customer_id']}: {e}")
        
        self.connection.commit()
        self.quality_report['customers']['loaded'] = loaded
        logging.info(f"✓ Loaded {loaded} customer records")
        return customer_mapping
    
    def load_products(self, df):
        """Load product data into database"""
        logging.info("Loading product data into database...")
        loaded = 0
        
        # Map product_id to auto-increment
        product_mapping = {}
        
        for idx, row in df.iterrows():
            try:
                query = """
                    INSERT INTO products (product_name, category, price, stock_quantity)
                    VALUES (%s, %s, %s, %s)
                """
                values = (
                    row['product_name'],
                    row['category'],
                    float(row['price']),
                    int(row['stock_quantity'])
                )
                self.cursor.execute(query, values)
                product_mapping[row['product_id']] = self.cursor.lastrowid
                loaded += 1
            except Error as e:
                logging.error(f"Error loading product {row['product_id']}: {e}")
        
        self.connection.commit()
        self.quality_report['products']['loaded'] = loaded
        logging.info(f"✓ Loaded {loaded} product records")
        return product_mapping
    
    def load_sales(self, df, customer_mapping, product_mapping):
        """Load sales data into database as orders and order_items"""
        logging.info("Loading sales data into database...")
        loaded = 0
        
        for idx, row in df.iterrows():
            try:
                # Get mapped IDs
                customer_db_id = customer_mapping.get(row['customer_id'])
                product_db_id = product_mapping.get(row['product_id'])
                
                if not customer_db_id or not product_db_id:
                    continue
                
                # Calculate total amount
                total_amount = float(row['quantity']) * float(row['unit_price'])
                
                # Insert into orders table
                order_query = """
                    INSERT INTO orders (customer_id, order_date, total_amount, status)
                    VALUES (%s, %s, %s, %s)
                """
                order_values = (
                    customer_db_id,
                    row['transaction_date'],
                    total_amount,
                    row['status']
                )
                self.cursor.execute(order_query, order_values)
                order_id = self.cursor.lastrowid
                
                # Insert into order_items table
                item_query = """
                    INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
                    VALUES (%s, %s, %s, %s, %s)
                """
                item_values = (
                    order_id,
                    product_db_id,
                    int(row['quantity']),
                    float(row['unit_price']),
                    total_amount
                )
                self.cursor.execute(item_query, item_values)
                loaded += 1
                
            except Error as e:
                logging.error(f"Error loading sale {row['transaction_id']}: {e}")
        
        self.connection.commit()
        self.quality_report['sales']['loaded'] = loaded
        logging.info(f"✓ Loaded {loaded} sales records")
    
    def generate_quality_report(self):
        """Generate data quality report"""
        report_file = 'data_quality_report.txt'
        
        with open(report_file, 'w') as f:
            f.write("="*60 + "\n")
            f.write("FLEXIMART ETL PIPELINE - DATA QUALITY REPORT\n")
            f.write("="*60 + "\n")
            f.write(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n")
            f.write("="*60 + "\n\n")
            
            # Customers
            f.write("CUSTOMERS DATA:\n")
            f.write("-" * 60 + "\n")
            f.write(f"Records Processed: {self.quality_report['customers']['processed']}\n")
            f.write(f"Duplicate Records Removed: {self.quality_report['customers']['duplicates']}\n")
            f.write(f"Missing Values Handled: {self.quality_report['customers']['missing']}\n")
            f.write(f"Records Successfully Loaded: {self.quality_report['customers']['loaded']}\n\n")
            
            # Products
            f.write("PRODUCTS DATA:\n")
            f.write("-" * 60 + "\n")
            f.write(f"Records Processed: {self.quality_report['products']['processed']}\n")
            f.write(f"Duplicate Records Removed: {self.quality_report['products']['duplicates']}\n")
            f.write(f"Missing Values Handled: {self.quality_report['products']['missing']}\n")
            f.write(f"Records Successfully Loaded: {self.quality_report['products']['loaded']}\n\n")
            
            # Sales
            f.write("SALES DATA:\n")
            f.write("-" * 60 + "\n")
            f.write(f"Records Processed: {self.quality_report['sales']['processed']}\n")
            f.write(f"Duplicate Records Removed: {self.quality_report['sales']['duplicates']}\n")
            f.write(f"Records with Missing IDs Removed: {self.quality_report['sales']['missing']}\n")
            f.write(f"Records Successfully Loaded: {self.quality_report['sales']['loaded']}\n\n")
            
            # Summary
            f.write("="*60 + "\n")
            f.write("SUMMARY:\n")
            f.write("="*60 + "\n")
            total_processed = sum(r['processed'] for r in self.quality_report.values())
            total_loaded = sum(r['loaded'] for r in self.quality_report.values())
            f.write(f"Total Records Processed: {total_processed}\n")
            f.write(f"Total Records Loaded: {total_loaded}\n")
            f.write(f"Success Rate: {(total_loaded/total_processed*100):.2f}%\n")
            f.write("="*60 + "\n")
        
        logging.info(f"✓ Data quality report generated: {report_file}")
    
    def run_pipeline(self):
        """Execute the complete ETL pipeline"""
        logging.info("Starting ETL Pipeline...")
        
        try:
            # Connect to database
            if not self.connect_db():
                return False
            
            # EXTRACT
            logging.info("\n" + "="*60)
            logging.info("EXTRACT PHASE")
            logging.info("="*60)
            customers_df = self.extract_customers('../data/customers_raw.csv')
            products_df = self.extract_products('../data/products_raw.csv')
            sales_df = self.extract_sales('../data/sales_raw.csv')
            
            # TRANSFORM
            logging.info("\n" + "="*60)
            logging.info("TRANSFORM PHASE")
            logging.info("="*60)
            customers_df = self.transform_customers(customers_df)
            products_df = self.transform_products(products_df)
            sales_df = self.transform_sales(sales_df)
            
            # LOAD
            logging.info("\n" + "="*60)
            logging.info("LOAD PHASE")
            logging.info("="*60)
            customer_mapping = self.load_customers(customers_df)
            product_mapping = self.load_products(products_df)
            self.load_sales(sales_df, customer_mapping, product_mapping)
            
            # REPORT
            logging.info("\n" + "="*60)
            logging.info("GENERATING REPORT")
            logging.info("="*60)
            self.generate_quality_report()
            
            logging.info("\n" + "="*60)
            logging.info("✓ ETL PIPELINE COMPLETED SUCCESSFULLY")
            logging.info("="*60 + "\n")
            
            return True
            
        except Exception as e:
            logging.error(f"✗ ETL Pipeline failed: {e}")
            return False
        
        finally:
            self.close_db()


if __name__ == "__main__":
    # Create database schema first (run the SQL script separately)
    print("\n⚠️  IMPORTANT: Make sure you have created the 'fleximart' database")
    print("   and run the schema creation SQL script before running this ETL pipeline.\n")
    
    input("Press Enter to continue with ETL pipeline...")
    
    # Run ETL Pipeline
    pipeline = ETLPipeline()
    success = pipeline.run_pipeline()
    
    if success:
        print("\n✓ ETL Pipeline completed successfully!")
        print("  Check 'data_quality_report.txt' for details")
        print("  Check 'etl_pipeline.log' for execution logs")
    else:
        print("\n✗ ETL Pipeline failed. Check 'etl_pipeline.log' for errors")
