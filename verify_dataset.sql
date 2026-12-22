-- =====================================================
-- POS BAKERY - DATASET & INTEGRITY VERIFICATION
-- =====================================================

USE pos_bakery;

SELECT 'roles' AS table_name, COUNT(*) AS row_count FROM roles
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL SELECT 'transaction_details', COUNT(*) FROM transaction_details
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'payment_events', COUNT(*) FROM payment_events
UNION ALL SELECT 'stock_reservations', COUNT(*) FROM stock_reservations
UNION ALL SELECT 'stock_movements', COUNT(*) FROM stock_movements
UNION ALL SELECT 'expenses', COUNT(*) FROM expenses
UNION ALL SELECT 'outbox_events', COUNT(*) FROM outbox_events
UNION ALL SELECT 'audit_logs', COUNT(*) FROM audit_logs;

SELECT
    (SELECT COUNT(*) FROM roles) +
    (SELECT COUNT(*) FROM users) +
    (SELECT COUNT(*) FROM categories) +
    (SELECT COUNT(*) FROM products) +
    (SELECT COUNT(*) FROM transactions) +
    (SELECT COUNT(*) FROM transaction_details) +
    (SELECT COUNT(*) FROM payments) +
    (SELECT COUNT(*) FROM payment_events) +
    (SELECT COUNT(*) FROM stock_reservations) +
    (SELECT COUNT(*) FROM stock_movements) +
    (SELECT COUNT(*) FROM expenses) +
    (SELECT COUNT(*) FROM outbox_events) +
    (SELECT COUNT(*) FROM audit_logs) AS total_records;

-- Integrity checks: should all return 0
SELECT COUNT(*) AS transactions_without_details
FROM transactions t
LEFT JOIN transaction_details td ON td.transaction_id = t.id
WHERE td.id IS NULL;

SELECT COUNT(*) AS mismatched_payment_status
FROM transactions t
JOIN payments p ON p.transaction_id = t.id
WHERE (t.status = 'COMPLETED' AND p.status <> 'PAID')
   OR (t.status = 'PENDING' AND p.status <> 'PENDING');
