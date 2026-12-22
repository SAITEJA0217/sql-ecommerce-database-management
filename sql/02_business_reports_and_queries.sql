-- Business Reports and SQL Concepts
USE ecommerce_management;

-- 1. Customer order history (INNER JOIN).
SELECT
  c.customer_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  o.order_id, o.order_date, o.order_status,
  SUM(oi.quantity * oi.unit_price) AS order_total
FROM customers c
INNER JOIN orders o ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, customer_name, o.order_id, o.order_date, o.order_status
ORDER BY o.order_date DESC;

-- 2. Product-wise sales.
SELECT p.product_id, p.product_name,
       COALESCE(SUM(oi.quantity), 0) AS units_sold,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0.00) AS sales_value
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY sales_value DESC;

-- 3. Total successful payment revenue (clearly defined as successful payments).
SELECT COALESCE(SUM(amount), 0.00) AS successful_payment_revenue
FROM payments
WHERE payment_status = 'SUCCESS';

-- 4. Category-wise product sales.
SELECT c.category_name,
       COALESCE(SUM(oi.quantity), 0) AS units_sold,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0.00) AS sales_value
FROM categories c
LEFT JOIN products p ON p.category_id = c.category_id
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY c.category_id, c.category_name
ORDER BY sales_value DESC;

-- 5. Top-selling products (ties are retained).
SELECT p.product_name, SUM(oi.quantity) AS units_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(oi.quantity) = (
  SELECT MAX(product_units)
  FROM (
    SELECT SUM(quantity) AS product_units
    FROM order_items
    GROUP BY product_id
  ) AS product_totals
);

-- 6. Customers with no orders (LEFT JOIN / IS NULL).
SELECT c.customer_id, c.first_name, c.last_name, c.email
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- 7. Orders with payment details.
SELECT o.order_id, o.order_date, o.order_status,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       p.amount, p.payment_method, p.payment_status, p.transaction_reference
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
LEFT JOIN payments p ON p.order_id = o.order_id
ORDER BY o.order_id;

-- 8. GROUP BY and HAVING: customers whose total ordered value is above 2,000.
SELECT c.customer_id, c.first_name, c.last_name,
       SUM(oi.quantity * oi.unit_price) AS lifetime_order_value
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.unit_price) > 2000
ORDER BY lifetime_order_value DESC;

-- 9. Subquery: products priced above the overall average.
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- 10. Subquery: customers who have placed at least one order.
SELECT customer_id, first_name, last_name
FROM customers
WHERE customer_id IN (SELECT customer_id FROM orders);

-- 11. Pattern matching with LIKE.
SELECT product_name FROM products WHERE product_name LIKE '%SQL%';

-- 12. DISTINCT values.
SELECT DISTINCT city FROM customers ORDER BY city;

-- 13. INNER JOIN: line items with product names.
SELECT o.order_id, p.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM orders o
INNER JOIN order_items oi ON oi.order_id = o.order_id
INNER JOIN products p ON p.product_id = oi.product_id
ORDER BY o.order_id, p.product_name;

-- 14. Index inspection.
SHOW INDEX FROM orders;
EXPLAIN
SELECT order_id, order_date, order_status
FROM orders
WHERE customer_id = 1
ORDER BY order_date;

-- 15. UPDATE example (review before running in a live database).
-- UPDATE products SET unit_price = 649.00 WHERE sku = 'ELE-MOU-001';
