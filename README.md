# SQL-Based E-Commerce Database Management System

**Course:** SQL Programming Essentials – Professional Certification  
**Database:** `ecommerce_management`  
**DBMS:** MySQL 8.0+  
**Project type:** Educational database project using fictional sample data

## Overview

A relational e-commerce database that manages customers, categories, products, orders, order items and payments. It demonstrates database design, constraints, CRUD operations, joins, aggregate reports, subqueries, indexes, query-plan inspection and transaction handling.

## Repository structure

```text
sql-ecommerce-database-management/
├── README.md
├── sql/
│   ├── 01_schema_and_sample_data.sql
│   ├── 02_business_reports_and_queries.sql
│   └── 03_transactions_demo.sql
├── docs/
│   ├── DESIGN_AND_TEST_NOTES.md
│   └── SUBMISSION_EXPLANATION.txt
└── screenshots/
    ├── 01-initial-database-and-row-counts.webp
    ├── 02-business-reports-and-query-execution.webp
    ├── 03-commit-and-rollback.webp
    └── 04-final-payment-verification.webp
```

## How to run

1. Install MySQL 8.0+ and open MySQL Workbench or a MySQL command-line client.
2. Run `sql/01_schema_and_sample_data.sql` first.
3. Run `sql/02_business_reports_and_queries.sql` second.
4. Run `sql/03_transactions_demo.sql` third.
5. Review the result grids and verification notes in `docs/DESIGN_AND_TEST_NOTES.md`.

**Important:** The first script contains `DROP DATABASE IF EXISTS ecommerce_management` and recreates that database. Do not run it where an existing database with that name contains data you need. The transaction demonstration inserts `TXN-COMMIT-DEMO`; run that script once on the initial dataset, because a second run will hit its unique transaction-reference constraint unless the demo row is removed first.

## Initial sample-data verification

After running the first script, expected row counts are:

| Table | Rows |
|---|---:|
| customers | 6 |
| categories | 4 |
| products | 7 |
| orders | 6 |
| order_items | 11 |
| payments | 6 |

The initial successful-payment revenue is ₹9,687.00. After the transaction demonstration commits one additional pending demo payment, the `payments` table contains 7 rows. The supplied verification screenshot shows the final payment summary: 4 successful payments totalling ₹9,687.00 and 3 pending payments totalling ₹4,706.00.

## Screenshots and evidence

The `screenshots/` directory contains the four MySQL Workbench screenshots shared during project execution: initial table-count verification, business-query execution, COMMIT/ROLLBACK execution, and final payment verification. These are supporting execution evidence, not a substitute for reviewing the SQL files.

## Design notes and limitations

See `docs/DESIGN_AND_TEST_NOTES.md` for table relationships, constraints, query topics, verification checks, and project limitations. The sample data is fictional. This is an educational database model, not a production e-commerce application or payment integration. It does not implement production inventory reservation, taxes, shipping calculations, refunds, authentication, or payment reconciliation. No performance improvement is claimed without benchmarking against realistic data.
