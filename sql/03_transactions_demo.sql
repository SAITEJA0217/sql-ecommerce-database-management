-- Transaction Demonstration
-- Target: MySQL 8.0+, InnoDB tables.
USE ecommerce_management;

-- COMMIT: the inserted audit-style demo row is persisted.
START TRANSACTION;
INSERT INTO payments
(order_id, amount, payment_method, payment_status, transaction_reference)
VALUES
(1, 10.00, 'UPI', 'PENDING', 'TXN-COMMIT-DEMO');
COMMIT;

-- Verify the committed row.
SELECT * FROM payments WHERE transaction_reference = 'TXN-COMMIT-DEMO';

-- ROLLBACK: this temporary stock adjustment is undone.
START TRANSACTION;
UPDATE products
SET stock_quantity = stock_quantity + 50
WHERE sku = 'ELE-MOU-001';

-- Check the temporary value inside this transaction.
SELECT sku, stock_quantity
FROM products
WHERE sku = 'ELE-MOU-001';

ROLLBACK;

-- Verify that the stock value returned to its pre-transaction value.
SELECT sku, stock_quantity
FROM products
WHERE sku = 'ELE-MOU-001';

-- Optional cleanup of the committed demonstration row after taking evidence:
-- DELETE FROM payments WHERE transaction_reference = 'TXN-COMMIT-DEMO';
