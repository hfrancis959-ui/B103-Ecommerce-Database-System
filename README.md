# B103 – E-Commerce Database Management System

## 1. Project Overview

This project focuses on the design and implementation of a relational database management system for an e-commerce platform using MySQL. The database supports customer management, product management, inventory control, order processing, payments, shipments and customer reviews.

The project demonstrates relational database design, normalisation, data integrity, CRUD operations, advanced SQL queries, triggers, views, transaction management, indexing and systematic database testing.

## 2. Academic Information

- **University:** Gisma University of Applied Sciences
- **School:** School of Computer Science
- **Module:** B103 – Databases & Big Data
- **Assessment:** Individual Project
- **Student Name:** Herold Brahmakulam Francis
- **Student ID:** GH1055404

## 3. Project Objectives

- Design and implement a normalised relational database.
- Establish appropriate relationships between database entities.
- Implement primary keys, foreign keys and integrity constraints.
- Demonstrate Create, Read, Update and Delete (CRUD) operations.
- Develop advanced SQL queries for business analysis.
- Implement triggers, views and transaction management.
- Apply indexing and query optimisation techniques.
- Evaluate database functionality and integrity through systematic testing.

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| MySQL Server 8.4.13 | Database management |
| MySQL Workbench | SQL development and execution |
| DBeaver | Database modelling and visualisation |
| SQL | Database implementation and querying |
| InnoDB | Database storage engine |
| GitHub | Project repository and version control |
| Windows | Development environment |

## 5. Database Architecture

**Database Name:** ecommerce_db

The database schema consists of nine interconnected relational tables.

| Table | Description |
|---|---|
| customers | Stores customer information |
| categories | Manages product categories |
| suppliers | Stores supplier information |
| products | Manages products, pricing and inventory |
| orders | Records customer orders |
| order_items | Stores individual products associated with orders |
| payments | Manages payment transactions |
| shipments | Tracks shipping and delivery information |
| reviews | Stores customer ratings and feedback |

## 6. Entity Relationship Diagram

The Entity Relationship Diagram represents the database entities, attributes, primary keys, foreign keys and cardinalities.

The database design incorporates First Normal Form (1NF), Second Normal Form (2NF) and Third Normal Form (3NF) principles.

**ER Diagram:** Available in the diagrams directory of this repository.

## 7. Key Database Features

- Nine relational database tables
- 70 database attributes
- Nine foreign key relationships
- Primary key and foreign key constraints
- UNIQUE, CHECK and NOT NULL constraints
- Eight database triggers
- CRUD operations
- Advanced joins and aggregate functions
- Database views
- Transaction management
- Indexing and query execution plan analysis
- Database integrity and functionality testing

## 8. SQL Implementation Files

| SQL File | Description |
|---|---|
| 02_table_creation.sql | Database schema, table creation and integrity constraints |
| 02b_triggers.sql | Triggers and business rule enforcement |
| 03_sample_data.sql | Sample data insertion |
| 04_crud_operations.sql | Create, Read, Update and Delete operations |
| 05_advanced_queries.sql | Advanced SQL queries and business analysis |
| 06_views_and_transactions.sql | Database views and transaction management |
| 07_indexing_optimization.sql | Database indexing and query optimisation |
| 08_database_testing.sql | Database functionality and integrity testing |
| 09_inspection_only.sql | Read-only database structure and constraint verification |

## 9. Installation and Execution

### Prerequisites

- MySQL Server 8.4 or compatible version
- MySQL Workbench
- Access to a local MySQL server

### Execution Instructions

1. Download or clone this repository.
2. Open MySQL Workbench.
3. Establish a connection to the local MySQL server.
4. Open the SQL scripts from the e-commerce SQL directory.
5. Execute the scripts in the following sequence:

   - 02_table_creation.sql
   - 02b_triggers.sql
   - 03_sample_data.sql
   - 04_crud_operations.sql
   - 05_advanced_queries.sql
   - 06_views_and_transactions.sql
   - 07_indexing_optimization.sql
   - 08_database_testing.sql
   - 09_inspection_only.sql

6. Verify the database tables, relationships and query outputs.
7. Review the testing results and database documentation.

Use a clean development database. Review scripts before execution against an existing database.

## 10. Database Testing and Validation

The testing procedure covers:

- Primary key integrity
- Foreign key integrity
- Duplicate record prevention
- Invalid product price rejection
- Inventory quantity validation
- Payment consistency
- Shipment date validation
- Customer review validation
- Transaction rollback
- Trigger functionality
- SQL query accuracy

The database testing script contains 28 planned test cases.

Actual testing outcomes and execution evidence are recorded in the testing documentation and screenshots directory.

## 11. Supplementary Library Management Practical

The practice_library directory contains a separate library lending database exercise undertaken to develop foundational SQL skills.

| File | Description |
|---|---|
| 01_run_practice.sql | Library database creation and practical operations |
| 02_read_only_queries.sql | Data retrieval and analytical queries |
| 03_manual_constraint_tests.sql | Manual integrity constraint testing |

The library database operates independently under the b103_learning_library schema. It is supplementary learning material and does not form part of the main e-commerce database implementation.

## 12. Project Documentation

The repository contains the following supporting materials:

- SQL implementation scripts
- Entity Relationship Diagram
- Database design documentation
- Sample data
- MySQL execution screenshots
- Database testing documentation
- Supplementary SQL practice files

## 13. Video Demonstration

The project demonstration provides an overview of the database architecture, SQL implementation, query execution, business rules and testing procedures.

**Video Demonstration URL:** https://www.youtube.com/watch?v=k6QO6mv-3LE

## 14. Future Improvements

Potential future developments include:

- Web-based user interface integration
- Real-time payment gateway integration
- Role-based access control
- Automated database backups
- Advanced inventory management
- Business intelligence dashboard integration
- Large-scale database performance evaluation

## 15. Project Conclusion

The project demonstrates the application of relational database concepts to an e-commerce business scenario. Database normalisation, integrity constraints, triggers, transactions and indexing support structured data management and reliable database operations.

The implementation provides a foundation for further development into a comprehensive e-commerce application.

---

**Module:** B103 – Databases & Big Data

**Institution:** Gisma University of Applied Sciences

**Project Type:** Individual Academic Project
