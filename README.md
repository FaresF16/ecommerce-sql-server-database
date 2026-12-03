# Smart E-commerce Management System

A SQL Server database for an e-commerce business: schema design, data population, and analytical queries.

## Database Design
8 tables: Categories, Suppliers, Products, Customers, Orders, OrderDetails, Payments, Shipments.
- Primary and foreign keys, UNIQUE, NOT NULL, DEFAULT and CHECK constraints
- IDENTITY keys
- ERD in Chen notation

## Data
Realistic data inserted with an INSERT script, built from an Excel dataset (one sheet per table).

## Contents
- DDL script: creates the database and tables
- INSERT script: populates all tables
- 25_SQL_Queries.sql: analytical queries (top products, sales by category, monthly sales, top customers, supplier sales)

## How to Run
1. Open SQL Server Management Studio (SSMS).
2. Run the DDL script.
3. Run the INSERT script.
4. Run the queries file.

## Tools
SQL Server, SSMS
