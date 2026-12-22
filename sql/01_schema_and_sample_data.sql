-- SQL-Based E-Commerce Database Management System
-- Target: MySQL 8.0+
-- Run this file in MySQL Workbench or the MySQL command-line client.

DROP DATABASE IF EXISTS ecommerce_management;
CREATE DATABASE ecommerce_management
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE ecommerce_management;

-- 1. Customers
CREATE TABLE customers (
    customer_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(80),
    state VARCHAR(80),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. Categories
CREATE TABLE categories (
    category_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

-- 3. Products
CREATE TABLE products (
    product_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    sku VARCHAR(40) NOT NULL UNIQUE,
    description VARCHAR(255),
    unit_price DECIMAL(10,2) NOT NULL,
    stock_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_products_price CHECK (unit_price >= 0),
    CONSTRAINT fk_products_category
      FOREIGN KEY (category_id) REFERENCES categories(category_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. Orders
CREATE TABLE orders (
    order_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id INT UNSIGNED NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('PENDING','PROCESSING','SHIPPED','DELIVERED','CANCELLED')
      NOT NULL DEFAULT 'PENDING',
    shipping_address VARCHAR(255) NOT NULL,
    CONSTRAINT fk_orders_customer
      FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5. Order items: bridge table for the many-to-many order/product relationship.
CREATE TABLE order_items (
    order_item_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT uq_order_product UNIQUE (order_id, product_id),
    CONSTRAINT chk_order_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_item_price CHECK (unit_price >= 0),
    CONSTRAINT fk_order_items_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_order_items_product
      FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 6. Payments
CREATE TABLE payments (
    payment_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('UPI','CARD','NET_BANKING','COD','WALLET') NOT NULL,
    payment_status ENUM('PENDING','SUCCESS','FAILED','REFUNDED') NOT NULL DEFAULT 'PENDING',
    transaction_reference VARCHAR(100) UNIQUE,
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT fk_payments_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Indexes for common filtering, joining and reporting paths.
CREATE INDEX idx_customers_name ON customers(last_name, first_name);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_name ON products(product_name);
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_orders_status_date ON orders(order_status, order_date);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_payments_status_date ON payments(payment_status, payment_date);

-- Sample customers (one customer intentionally has no orders).
INSERT INTO customers
(first_name, last_name, email, phone, city, state)
VALUES
('Aarav','Sharma','aarav.sharma@example.com','9000000001','Hyderabad','Telangana'),
('Diya','Reddy','diya.reddy@example.com','9000000002','Warangal','Telangana'),
('Kabir','Patel','kabir.patel@example.com','9000000003','Bengaluru','Karnataka'),
('Meera','Iyer','meera.iyer@example.com','9000000004','Chennai','Tamil Nadu'),
('Ishaan','Kumar','ishaan.kumar@example.com','9000000005','Pune','Maharashtra'),
('Ananya','Das','ananya.das@example.com','9000000006','Hyderabad','Telangana');

INSERT INTO categories (category_name, description) VALUES
('Electronics','Electronic devices and accessories'),
('Books','Printed learning and reference books'),
('Home & Kitchen','Useful home and kitchen products'),
('Fashion','Clothing and accessories');

INSERT INTO products
(category_id, product_name, sku, description, unit_price, stock_quantity)
VALUES
(1,'Wireless Mouse','ELE-MOU-001','Ergonomic wireless mouse',599.00,80),
(1,'Mechanical Keyboard','ELE-KEY-002','Compact mechanical keyboard',2499.00,35),
(1,'USB-C Hub','ELE-HUB-003','Multiport USB-C hub',1799.00,45),
(2,'SQL Fundamentals','BOK-SQL-001','Introductory SQL textbook',499.00,100),
(2,'Database Design Guide','BOK-DB-002','Relational database design guide',699.00,60),
(3,'Insulated Water Bottle','HOM-BOT-001','Stainless steel bottle',399.00,120),
(4,'Cotton T-Shirt','FAS-TSH-001','Everyday cotton T-shirt',799.00,75);

INSERT INTO orders
(customer_id, order_date, order_status, shipping_address)
VALUES
(1,'2026-11-02 10:15:00','DELIVERED','Miyapur, Hyderabad, Telangana'),
(2,'2026-11-05 12:30:00','SHIPPED','Hanamkonda, Warangal, Telangana'),
(1,'2026-11-12 16:45:00','DELIVERED','Miyapur, Hyderabad, Telangana'),
(3,'2026-11-15 09:20:00','PROCESSING','Whitefield, Bengaluru, Karnataka'),
(4,'2026-11-18 14:10:00','DELIVERED','Adyar, Chennai, Tamil Nadu'),
(5,'2026-11-21 18:05:00','PENDING','Hinjawadi, Pune, Maharashtra');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,2,599.00),
(1,4,1,499.00),
(2,2,1,2499.00),
(2,6,2,399.00),
(3,3,1,1799.00),
(3,4,2,499.00),
(4,1,1,599.00),
(4,7,2,799.00),
(5,5,1,699.00),
(5,6,3,399.00),
(6,2,1,2499.00);

INSERT INTO payments
(order_id, payment_date, amount, payment_method, payment_status, transaction_reference)
VALUES
(1,'2026-11-02 10:20:00',1697.00,'UPI','SUCCESS','TXN-DEMO-1001'),
(2,'2026-11-05 12:40:00',3297.00,'CARD','SUCCESS','TXN-DEMO-1002'),
(3,'2026-11-12 16:50:00',2797.00,'UPI','SUCCESS','TXN-DEMO-1003'),
(4,'2026-11-15 09:25:00',2197.00,'NET_BANKING','PENDING','TXN-DEMO-1004'),
(5,'2026-11-18 14:15:00',1896.00,'WALLET','SUCCESS','TXN-DEMO-1005'),
(6,'2026-11-21 18:10:00',2499.00,'COD','PENDING','TXN-DEMO-1006');

-- Basic CRUD examples.
-- CREATE: demonstrated by CREATE DATABASE and CREATE TABLE above.
-- READ:
SELECT customer_id, first_name, last_name, email FROM customers;
-- UPDATE (safe demonstration; restores original value afterward):
UPDATE products SET stock_quantity = stock_quantity + 1 WHERE sku = 'ELE-MOU-001';
UPDATE products SET stock_quantity = stock_quantity - 1 WHERE sku = 'ELE-MOU-001';
-- DELETE demonstration is provided as a commented, non-destructive example:
-- DELETE FROM customers WHERE customer_id = 6; -- only if no related orders exist.

-- Filtering and sorting.
SELECT product_name, unit_price
FROM products
WHERE unit_price BETWEEN 500 AND 2000
ORDER BY unit_price DESC
LIMIT 5;

-- Aggregate functions.
SELECT
  COUNT(*) AS product_count,
  SUM(stock_quantity) AS total_units_in_stock,
  AVG(unit_price) AS average_product_price,
  MIN(unit_price) AS lowest_price,
  MAX(unit_price) AS highest_price
FROM products;
