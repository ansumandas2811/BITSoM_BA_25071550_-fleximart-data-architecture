#!/bin/bash

# ============================================================================
# FlexiMart Data Architecture - Quick Setup Script
# ============================================================================
# This script automates the setup process for all three parts of the project
# Run this after installing prerequisites (Python, MySQL, MongoDB)
# ============================================================================

set -e  # Exit on any error

echo "============================================================================"
echo "FlexiMart Data Architecture - Automated Setup"
echo "============================================================================"
echo ""

# Color codes for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# ============================================================================
# Prerequisites Check
# ============================================================================
echo "${YELLOW}Checking prerequisites...${NC}"

# Check MySQL
if ! command -v mysql &> /dev/null; then
    echo "${RED}✗ MySQL not found. Please install MySQL 8.0+${NC}"
    exit 1
else
    echo "${GREEN}✓ MySQL found${NC}"
fi

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "${RED}✗ Python3 not found. Please install Python 3.8+${NC}"
    exit 1
else
    echo "${GREEN}✓ Python3 found${NC}"
fi

# Check MongoDB (optional)
if ! command -v mongosh &> /dev/null; then
    echo "${YELLOW}⚠ MongoDB not found. Part 2 will be skipped${NC}"
    MONGO_AVAILABLE=false
else
    echo "${GREEN}✓ MongoDB found${NC}"
    MONGO_AVAILABLE=true
fi

echo ""

# ============================================================================
# Configuration
# ============================================================================
echo "${YELLOW}MySQL Configuration${NC}"
read -p "Enter MySQL username [root]: " MYSQL_USER
MYSQL_USER=${MYSQL_USER:-root}

read -sp "Enter MySQL password: " MYSQL_PASSWORD
echo ""
echo ""

# ============================================================================
# Part 1: Database & ETL Pipeline
# ============================================================================
echo "============================================================================"
echo "Part 1: Setting up Database & ETL Pipeline"
echo "============================================================================"
echo ""

# Create database
echo "${YELLOW}Creating fleximart database...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "DROP DATABASE IF EXISTS fleximart;" 2>/dev/null || true
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "CREATE DATABASE fleximart;"
echo "${GREEN}✓ Database created${NC}"

# Run schema
echo "${YELLOW}Creating database schema...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" fleximart < part1-database-etl/schema_creation.sql
echo "${GREEN}✓ Schema created${NC}"

# Install Python dependencies
echo "${YELLOW}Installing Python dependencies...${NC}"
cd part1-database-etl
pip3 install -r requirements.txt --quiet
echo "${GREEN}✓ Dependencies installed${NC}"

# Update database config in Python script
echo "${YELLOW}Configuring ETL pipeline...${NC}"
sed -i.bak "s/'password': 'your_password'/'password': '$MYSQL_PASSWORD'/" etl_pipeline.py
echo "${GREEN}✓ Configuration updated${NC}"

# Run ETL pipeline
echo "${YELLOW}Running ETL pipeline...${NC}"
python3 etl_pipeline.py
echo "${GREEN}✓ ETL pipeline completed${NC}"

# Run business queries
echo "${YELLOW}Running business queries...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" fleximart < business_queries.sql > ../output_part1_queries.txt
echo "${GREEN}✓ Business queries executed${NC}"
echo "${GREEN}  Results saved to: output_part1_queries.txt${NC}"

cd ..
echo ""

# ============================================================================
# Part 2: NoSQL (MongoDB)
# ============================================================================
if [ "$MONGO_AVAILABLE" = true ]; then
    echo "============================================================================"
    echo "Part 2: Setting up NoSQL Database"
    echo "============================================================================"
    echo ""

    # Drop existing database
    echo "${YELLOW}Setting up MongoDB database...${NC}"
    mongosh --quiet --eval "db.getSiblingDB('fleximart_catalog').dropDatabase()" 2>/dev/null || true

    # Import products
    echo "${YELLOW}Importing product catalog...${NC}"
    cd part2-nosql
    mongoimport --db fleximart_catalog --collection products \
                --file products_catalog.json --jsonArray --quiet
    echo "${GREEN}✓ Product catalog imported${NC}"

    # Run MongoDB operations
    echo "${YELLOW}Running MongoDB operations...${NC}"
    mongosh fleximart_catalog < mongodb_operations.js > ../output_part2_mongodb.txt
    echo "${GREEN}✓ MongoDB operations completed${NC}"
    echo "${GREEN}  Results saved to: output_part2_mongodb.txt${NC}"

    cd ..
    echo ""
else
    echo "${YELLOW}Skipping Part 2 (MongoDB not available)${NC}"
    echo ""
fi

# ============================================================================
# Part 3: Data Warehouse
# ============================================================================
echo "============================================================================"
echo "Part 3: Setting up Data Warehouse"
echo "============================================================================"
echo ""

# Create data warehouse database
echo "${YELLOW}Creating fleximart_dw database...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "DROP DATABASE IF EXISTS fleximart_dw;" 2>/dev/null || true
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "CREATE DATABASE fleximart_dw;"
echo "${GREEN}✓ Data warehouse database created${NC}"

# Run warehouse schema
echo "${YELLOW}Creating warehouse schema...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" fleximart_dw < part3-datawarehouse/warehouse_schema.sql
echo "${GREEN}✓ Warehouse schema created${NC}"

# Load sample data
echo "${YELLOW}Loading sample data...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" fleximart_dw < part3-datawarehouse/warehouse_data.sql
echo "${GREEN}✓ Sample data loaded${NC}"

# Run analytics queries
echo "${YELLOW}Running analytics queries...${NC}"
mysql -u "$MYSQL_USER" -p"$MYSQL_PASSWORD" fleximart_dw < part3-datawarehouse/analytics_queries.sql > output_part3_analytics.txt
echo "${GREEN}✓ Analytics queries executed${NC}"
echo "${GREEN}  Results saved to: output_part3_analytics.txt${NC}"

echo ""

# ============================================================================
# Summary
# ============================================================================
echo "============================================================================"
echo "${GREEN}Setup Complete!${NC}"
echo "============================================================================"
echo ""
echo "Generated Files:"
echo "  - part1-database-etl/data_quality_report.txt"
echo "  - part1-database-etl/etl_pipeline.log"
echo "  - output_part1_queries.txt"
if [ "$MONGO_AVAILABLE" = true ]; then
    echo "  - output_part2_mongodb.txt"
fi
echo "  - output_part3_analytics.txt"
echo ""
echo "Databases Created:"
echo "  - fleximart (operational database)"
if [ "$MONGO_AVAILABLE" = true ]; then
    echo "  - fleximart_catalog (MongoDB)"
fi
echo "  - fleximart_dw (data warehouse)"
echo ""
echo "Next Steps:"
echo "  1. Review data quality report: cat part1-database-etl/data_quality_report.txt"
echo "  2. Check ETL logs: cat part1-database-etl/etl_pipeline.log"
echo "  3. View query results: cat output_part*.txt"
echo "  4. Access databases:"
echo "     mysql -u $MYSQL_USER -p fleximart"
echo "     mysql -u $MYSQL_USER -p fleximart_dw"
if [ "$MONGO_AVAILABLE" = true ]; then
    echo "     mongosh fleximart_catalog"
fi
echo ""
echo "${GREEN}Project is ready for demonstration!${NC}"
echo "============================================================================"
