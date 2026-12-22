-- =====================================================
-- POS BAKERY - INITIAL OPERATIONAL SEED
-- Jalankan setelah database/schema.sql
-- =====================================================

USE pos_bakery;

START TRANSACTION;

INSERT INTO roles (name, description) VALUES
('ADMIN', 'Administrator sistem POS Bakery'),
('CASHIER', 'Kasir yang melakukan transaksi penjualan')
ON DUPLICATE KEY UPDATE description = VALUES(description);

-- Password default untuk kedua akun awal: 'password123' (bcrypt hash)
INSERT INTO users (role_id, name, username, password_hash, is_active) VALUES
((SELECT id FROM roles WHERE name = 'ADMIN'), 'Administrator Bakery', 'admin', '$2y$12$AZs6p2r8wzC.TxhvVWgZO.hQCgVSR9BH0lOjX4Mx2O7222OzAmqka', TRUE),
((SELECT id FROM roles WHERE name = 'CASHIER'), 'Kasir Utama', 'kasir1', '$2y$12$AZs6p2r8wzC.TxhvVWgZO.hQCgVSR9BH0lOjX4Mx2O7222OzAmqka', TRUE)
ON DUPLICATE KEY UPDATE name = VALUES(name);

COMMIT;
