# Design, Relationships, Verification and Limitations

## Database design

The database contains six normalized tables:

| Table | Purpose | Primary key | Important relationships |
|---|---|---|---|
| `customers` | Customer profile | `customer_id` | One customer can place many orders |
| `categories` | Product classification | `category_id` | One category can contain many products |
| `products` | Product catalogue and current stock | `product_id` | Each product belongs to one category |
| `orders` | Order header and shipping/status details | `order_id` | Each order belongs to one customer |
| `order_items` | Products and quantities in an order | `order_item_id` | Connects orders and products |
| `payments` | Payment attempts/details | `payment_id` | Each payment belongs to one order |

## Relationship model

- `customers (1) -> (many) orders`
- `categories (1) -> (many) products`
- `orders (1) -> (many) order_items`
- `products (1) -> (many) order_items`
- `orders (1) -> (many) payments`

`order_items` resolves the many-to-many relationship between orders and products. The unique constraint on `(order_id, product_id)` prevents duplicate product lines within one order in this simplified model.

## Data integrity and design choices

- Primary keys uniquely identify rows.
- Foreign keys prevent orphaned order, product, category, and payment references.
- `UNIQUE` constraints protect customer emails, SKUs, category names, transaction references, and order/product pairs.
- `NOT NULL` is used for required fields.
- `CHECK` constraints reject negative prices/amounts and non-positive order quantities.
- `DECIMAL(10,2)` is used for currency values to avoid floating-point rounding behavior.
- `order_items.unit_price` stores the historical selling price at order time.
- InnoDB supports foreign keys and transactional COMMIT/ROLLBACK behavior.

## SQL topics demonstrated

- DDL: `CREATE DATABASE`, `CREATE TABLE`, `ALTER` is discussed in the course; indexes are created using `CREATE INDEX`.
- DML: `INSERT`, `UPDATE`, and a safe commented `DELETE` example.
- Querying: `SELECT`, `WHERE`, `LIKE`, `BETWEEN`, `DISTINCT`, `ORDER BY`, `LIMIT`.
- Aggregates: `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`.
- Grouping: `GROUP BY` and `HAVING`.
- Joins: `INNER JOIN` and `LEFT JOIN`.
- Subqueries: scalar average-price subquery, `IN` subquery, and a derived-table maximum-sales subquery.
- Performance: indexes and `EXPLAIN`.
- Transactions: `START TRANSACTION`, `COMMIT`, and `ROLLBACK`.

## Verification checklist

Run the following after the schema-and-data script:

```sql
USE ecommerce_management;

SELECT COUNT(*) AS customers FROM customers;
SELECT COUNT(*) AS categories FROM categories;
SELECT COUNT(*) AS products FROM products;
SELECT COUNT(*) AS orders FROM orders;
SELECT COUNT(*) AS order_items FROM order_items;
SELECT COUNT(*) AS payments FROM payments;

-- Check for orphan order items (expected: 0).
SELECT COUNT(*) AS orphan_order_items
FROM order_items oi
LEFT JOIN orders o ON o.order_id = oi.order_id
LEFT JOIN products p ON p.product_id = oi.product_id
WHERE o.order_id IS NULL OR p.product_id IS NULL;

-- Check for customers without orders (expected: Ananya Das).
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
```

Expected row counts: customers 6; categories 4; products 7; orders 6; order_items 11; payments 6. The orphan count should be zero.

The successful payment revenue from the sample payment rows is ₹9,687.00. This is the sum of the four rows marked `SUCCESS`, not the sum of all order totals.

## Screenshot evidence to capture yourself

1. MySQL Workbench showing `CREATE DATABASE` and successful script execution.
2. Schema navigator showing all six tables.
3. Table structure/columns for `orders` and `order_items`, including primary and foreign keys.
4. Sample rows from `customers`, `products`, `orders`, and `order_items`.
5. Business report output for customer order history and product-wise sales.
6. Successful-payment revenue and category-wise sales outputs.
7. Customers-with-no-orders output.
8. Transaction demonstration: show the committed demo payment row, and show stock quantity before/after rollback.

Do not fabricate screenshots. Capture them from your own successful MySQL run.

## Limitations and assumptions

- This is a small educational dataset, not a production workload or performance benchmark.
- The sample payment rows are simplified: one payment row per order, with a few pending payments.
- The model permits multiple payment records per order, supporting payment attempts, but does not implement refunds or partial-payment allocation.
- Inventory is not automatically decremented when order items are inserted. A production implementation should use validated transactional application logic or stored procedures.
- Taxes, discounts, shipping fees, currencies, returns, and customer authentication are outside scope.
- Index usefulness depends on query plans and data volume. `EXPLAIN` is included for inspection; no performance improvement claim is made without benchmarking.
- Execute on MySQL 8.0+ because the script uses MySQL-specific syntax.
