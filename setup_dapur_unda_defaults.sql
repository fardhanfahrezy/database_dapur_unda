-- ============================================================================
-- Incremental Setup Defaults for Existing db_dapur_unda
-- 1. Seed default admin & kasir users (password: 'password' / bcrypt demo)
-- 2. Set PAJAK_RESTORAN (id=6) & BIAYA_LAYANAN (id=5) to 0.0000 per confirmed policy
-- 3. Restrict active payment_methods to Tunai (1) and QRIS (2)
-- ============================================================================

USE `db_dapur_unda`;

INSERT IGNORE INTO `users` (`id_user`, `id_role`, `username`, `password_hash`, `nama`, `is_aktif`) VALUES
(1, 1, 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin Dapur Unda', 1),
(2, 2, 'kasir', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Kasir Dapur Unda', 1);

UPDATE `service_pricing_rules`
SET `nilai` = 0.0000
WHERE `id_kategori_perhitungan` IN (5, 6);

UPDATE `payment_methods`
SET `is_aktif` = CASE WHEN `id_metode_pembayaran` IN (1, 2) THEN 1 ELSE 0 END;
