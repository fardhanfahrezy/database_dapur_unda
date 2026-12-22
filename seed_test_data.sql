-- =====================================================
-- POS BAKERY - TEST DATASET SEEDER (TOTAL 500.000 RECORD)
-- Jalankan setelah schema.sql dan seed_initial.sql
--
-- Catatan:
-- Total keseluruhan record lintas tabel (termasuk 4 record awal
-- dari seed_initial.sql: 2 roles + 2 users) = 500.000 record:
--   roles               :       2 (dari seed_initial.sql)
--   users               :      50 (2 awal + 48 uji)
--   categories          :      20
--   products            :     500
--   transactions        : 100.000
--   transaction_details : 200.000
--   payments            : 100.000
--   payment_events      :  20.000
--   stock_reservations  :   6.000
--   stock_movements     :  50.000
--   expenses            :   1.428
--   outbox_events       :  12.000
--   audit_logs          :  10.000
--   ---------------------------------
--   TOTAL               : 500.000
-- =====================================================

USE pos_bakery;

SET SESSION cte_max_recursion_depth = 200005;

START TRANSACTION;

-- 1. Helper temporary sequence table (1..200000) for fast set-based inserts
DROP TEMPORARY TABLE IF EXISTS tmp_seq;
CREATE TEMPORARY TABLE tmp_seq (
    n INT UNSIGNED NOT NULL PRIMARY KEY
) ENGINE=InnoDB;

INSERT INTO tmp_seq (n)
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 200000
)
SELECT n FROM seq;

-- 2. Categories (20)
INSERT INTO categories (name, description)
SELECT
    CONCAT('Kategori Bakery ', LPAD(n, 2, '0')),
    CONCAT('Deskripsi kategori produk bakery ke-', n)
FROM tmp_seq
WHERE n <= 20;

-- 3. Users (48 tambahan -> total 50)
INSERT INTO users (role_id, name, username, password_hash, is_active)
SELECT
    CASE WHEN n <= 3 THEN (SELECT id FROM roles WHERE name = 'ADMIN')
         ELSE (SELECT id FROM roles WHERE name = 'CASHIER') END,
    CONCAT('Pengguna Uji ', LPAD(n, 2, '0')),
    CONCAT('user_test_', LPAD(n, 2, '0')),
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    TRUE
FROM tmp_seq
WHERE n <= 48;

-- 4. Products (500)
INSERT INTO products (category_id, sku, name, selling_price, cost_price, stock_on_hand, minimum_stock, is_active)
SELECT
    ((n - 1) % 20) + 1,
    CONCAT('SKU-BKR-', LPAD(n, 5, '0')),
    CONCAT('Produk Roti ', LPAD(n, 3, '0')),
    15000.00 + ((n % 25) * 1000.00),
    8000.00 + ((n % 25) * 500.00),
    100 + (n % 200),
    10,
    TRUE
FROM tmp_seq
WHERE n <= 500;

-- 5. Transactions (100.000)
-- 1..95000: COMPLETED | 95001..98000: PENDING | 98001..100000: CANCELLED
INSERT INTO transactions (invoice_number, cashier_id, transaction_date, subtotal, discount_amount, total_amount, status, notes)
SELECT
    CONCAT('INV-2026-', LPAD(n, 6, '0')),
    ((n - 1) % 50) + 1,
    DATE_SUB('2026-12-12 18:00:00', INTERVAL (100000 - n) MINUTE),
    40000.00,
    0.00,
    40000.00,
    CASE
        WHEN n <= 95000 THEN 'COMPLETED'
        WHEN n <= 98000 THEN 'PENDING'
        ELSE 'CANCELLED'
    END,
    NULL
FROM tmp_seq
WHERE n <= 100000;

-- 6. Transaction Details (200.000 -> 2 item per transaksi)
INSERT INTO transaction_details (transaction_id, product_id, quantity, selling_price_snapshot, cost_price_snapshot, subtotal)
SELECT
    ((n - 1) DIV 2) + 1,
    ((n - 1) % 500) + 1,
    1,
    20000.00,
    10000.00,
    20000.00
FROM tmp_seq
WHERE n <= 200000;

-- 7. Payments (100.000 -> 1 pembayaran per transaksi, status konsisten)
INSERT INTO payments (transaction_id, payment_method, payment_provider, provider_order_id, provider_transaction_id, snap_token, redirect_url, amount, status, paid_at, expires_at, last_status_check_at)
SELECT
    n,
    CASE WHEN n <= 70000 THEN 'CASH' ELSE 'QRIS' END,
    CASE WHEN n <= 70000 THEN NULL ELSE 'MIDTRANS' END,
    CASE WHEN n <= 70000 THEN NULL ELSE CONCAT('ORD-2026-', LPAD(n, 6, '0')) END,
    CASE WHEN n <= 70000 OR n > 95000 THEN NULL ELSE CONCAT('MID-TX-', LPAD(n, 6, '0')) END,
    CASE WHEN n <= 70000 THEN NULL ELSE CONCAT('snap-', LPAD(n, 6, '0')) END,
    CASE WHEN n <= 70000 THEN NULL ELSE CONCAT('https://app.sandbox.midtrans.com/snap/v2/vtweb/', LPAD(n, 6, '0')) END,
    40000.00,
    CASE
        WHEN n <= 95000 THEN 'PAID'
        WHEN n <= 98000 THEN 'PENDING'
        ELSE 'EXPIRED'
    END,
    CASE WHEN n <= 95000 THEN DATE_SUB('2026-12-12 18:00:00', INTERVAL (100000 - n) MINUTE) ELSE NULL END,
    CASE WHEN n <= 70000 THEN NULL
         WHEN n <= 95000 THEN DATE_SUB('2026-12-12 18:15:00', INTERVAL (100000 - n) MINUTE)
         WHEN n <= 98000 THEN DATE_ADD(NOW(), INTERVAL (n - 95000) MINUTE)
         ELSE DATE_SUB('2026-12-12 18:15:00', INTERVAL (100000 - n) MINUTE) END,
    CASE WHEN n <= 70000 THEN NULL ELSE DATE_SUB('2026-12-12 18:01:00', INTERVAL (100000 - n) MINUTE) END
FROM tmp_seq
WHERE n <= 100000;

-- 8. Payment Events (20.000 -> untuk transaksi QRIS #70001..90000)
INSERT INTO payment_events (payment_id, event_type, provider_status, idempotency_key, event_data)
SELECT
    70000 + n,
    'POLLING_STATUS_CHECK',
    'settlement',
    CONCAT('idem-poll-', LPAD(70000 + n, 6, '0')),
    JSON_OBJECT('order_id', CONCAT('ORD-2026-', LPAD(70000 + n, 6, '0')), 'transaction_status', 'settlement')
FROM tmp_seq
WHERE n <= 20000;

-- 9. Stock Reservations (6.000 -> untuk detail transaksi PENDING #95001..98000, detail id 190001..196000)
INSERT INTO stock_reservations (transaction_detail_id, reserved_quantity, status, expires_at, released_at)
SELECT
    190000 + n,
    1,
    'ACTIVE',
    DATE_ADD('2026-12-12 18:15:00', INTERVAL n MINUTE),
    NULL
FROM tmp_seq
WHERE n <= 6000;

-- 10. Stock Movements (50.000 -> mengacu products, users, dan transaction_details valid)
INSERT INTO stock_movements (product_id, performed_by, transaction_detail_id, movement_type, quantity_delta, reference_type, reference_id, notes)
SELECT
    ((n - 1) % 500) + 1,
    ((n - 1) % 50) + 1,
    n,
    'SALE',
    -1,
    'TRANSACTION_DETAIL',
    CAST(n AS CHAR),
    'Pengurangan stok transaksi penjualan uji'
FROM tmp_seq
WHERE n <= 50000;

-- 11. Expenses (1.428)
INSERT INTO expenses (created_by, expense_category, description, amount, expense_date)
SELECT
    1,
    CASE (n % 4)
        WHEN 0 THEN 'Listrik'
        WHEN 1 THEN 'Gas'
        WHEN 2 THEN 'Air'
        ELSE 'Operasional Lainnya'
    END,
    CONCAT('Pengeluaran operasional uji ke-', n),
    50000.00 + ((n % 10) * 10000.00),
    DATE_SUB('2026-12-12', INTERVAL (n % 365) DAY)
FROM tmp_seq
WHERE n <= 1428;

-- 12. Outbox Events (12.000)
INSERT INTO outbox_events (event_type, aggregate_type, aggregate_id, payload, status, retry_count, published_at)
SELECT
    CASE (n % 3)
        WHEN 0 THEN 'SALE_CREATED'
        WHEN 1 THEN 'STOCK_UPDATED'
        ELSE 'TRANSACTION_COMPLETED'
    END,
    'TRANSACTION',
    n,
    JSON_OBJECT('transaction_id', n, 'total_amount', 40000.00),
    'PUBLISHED',
    0,
    NOW()
FROM tmp_seq
WHERE n <= 12000;

-- 13. Audit Logs (10.000)
INSERT INTO audit_logs (user_id, action, entity_type, entity_id, details)
SELECT
    ((n - 1) % 50) + 1,
    CASE (n % 3)
        WHEN 0 THEN 'LOGIN_SUCCESS'
        WHEN 1 THEN 'TRANSACTION_COMPLETED'
        ELSE 'PRODUCT_UPDATED'
    END,
    'TRANSACTION',
    n,
    JSON_OBJECT('source', 'seed_test_data')
FROM tmp_seq
WHERE n <= 10000;

DROP TEMPORARY TABLE IF EXISTS tmp_seq;

COMMIT;
