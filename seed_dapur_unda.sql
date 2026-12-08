-- ============================================================================
-- Seeder Awal: db_dapur_unda
-- Roles, Users, 6 Kategori, 53 Varian Produk, Tarif (0%), Payment, Units, Bahan
-- ============================================================================

USE `db_dapur_unda`;

-- 1. Roles
INSERT IGNORE INTO `roles` (`id`, `nama_role`, `deskripsi`) VALUES
(1, 'admin', 'Pemilik / pengelola utama Dapur Unda'),
(2, 'kasir', 'Staf operasional kasir');

-- 2. Default Users (password: 'admin123' & 'kasir123' - bcrypt cost 10)
INSERT IGNORE INTO `users` (`id`, `role_id`, `username`, `password_hash`, `nama_lengkap`, `is_aktif`) VALUES
(1, 1, 'admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin Dapur Unda', 1),
(2, 2, 'kasir', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Kasir Dapur Unda', 1);

-- 3. Payment Methods (hanya Tunai & QRIS yang aktif untuk Dapur Unda)
INSERT IGNORE INTO `payment_methods` (`id`, `kode`, `nama`, `persen_mdr`, `is_aktif`) VALUES
(1, 'TUNAI', 'Tunai', 0.00, 1),
(2, 'QRIS', 'QRIS', 0.70, 1),
(3, 'DEBIT', 'Kartu Debit', 0.00, 0),
(4, 'EWALLET', 'E-Wallet', 0.00, 0);

-- 4. Service Pricing Rules (Pajak 0%, Biaya Layanan 0% sesuai konfirmasi)
INSERT IGNORE INTO `service_pricing_rules` (`id`, `jenis_penyajian`, `persen_pajak`, `persen_layanan`, `persen_komisi`, `berlaku_mulai`, `is_aktif`) VALUES
(1, 'Take Away', 0.00, 0.00, 0.00, '2026-01-01', 1),
(2, 'Online Order', 0.00, 0.00, 20.00, '2026-01-01', 1);

-- 5. Categories (6 Kategori Utama)
INSERT IGNORE INTO `categories` (`id`, `nama_kategori`, `urutan`, `is_aktif`) VALUES
(1, 'Roti Bluder', 1, 1),
(2, 'Roti Manis', 2, 1),
(3, 'Cake / Bolu', 3, 1),
(4, 'Roti Varian Lain', 4, 1),
(5, 'Kopi Oentoeng', 5, 1),
(6, 'Fudgy Brownies', 6, 1);

-- 6. Dishes (Total 53 Varian Produk)
INSERT IGNORE INTO `dishes` (`id`, `category_id`, `kode_menu`, `nama_menu`, `harga_jual`, `hpp_default`, `is_aktif`) VALUES
-- Kategori 1: Roti Bluder (10 varian)
(1,  1, 'BLU-01', 'Bluder Original', 12000.00, 5500.00, 1),
(2,  1, 'BLU-02', 'Bluder Cokelat', 14000.00, 6500.00, 1),
(3,  1, 'BLU-03', 'Bluder Keju', 14000.00, 6500.00, 1),
(4,  1, 'BLU-04', 'Bluder Cokelat Keju', 15000.00, 7200.00, 1),
(5,  1, 'BLU-05', 'Bluder Kismis', 14000.00, 6400.00, 1),
(6,  1, 'BLU-06', 'Bluder Abon Sapi', 16000.00, 7800.00, 1),
(7,  1, 'BLU-07', 'Bluder Smoked Beef Cheese', 17000.00, 8200.00, 1),
(8,  1, 'BLU-08', 'Bluder Pandan Kaya', 14000.00, 6300.00, 1),
(9,  1, 'BLU-09', 'Bluder Nutella', 17000.00, 8500.00, 1),
(10, 1, 'BLU-10', 'Bluder Tiramisu', 16000.00, 7500.00, 1),

-- Kategori 2: Roti Manis (12 varian)
(11, 2, 'RMN-01', 'Roti Manis Cokelat Lumer', 8000.00, 3500.00, 1),
(12, 2, 'RMN-02', 'Roti Manis Keju Susu', 8500.00, 3800.00, 1),
(13, 2, 'RMN-03', 'Roti Manis Pisang Cokelat', 9000.00, 4000.00, 1),
(14, 2, 'RMN-04', 'Roti Manis Pisang Keju', 9000.00, 4100.00, 1),
(15, 2, 'RMN-05', 'Roti Manis Srikaya Pandan', 8000.00, 3400.00, 1),
(16, 2, 'RMN-06', 'Roti Manis Kelapa', 8000.00, 3400.00, 1),
(17, 2, 'RMN-07', 'Roti Manis Kacang Merah', 8500.00, 3700.00, 1),
(18, 2, 'RMN-08', 'Roti Manis Mocca Messes', 8500.00, 3700.00, 1),
(19, 2, 'RMN-09', 'Roti Manis Strawberry Cream', 8500.00, 3700.00, 1),
(20, 2, 'RMN-10', 'Roti Manis Blueberry', 8500.00, 3700.00, 1),
(21, 2, 'RMN-11', 'Roti Manis Butter Sugar', 7500.00, 3100.00, 1),
(22, 2, 'RMN-12', 'Roti Manis Vanilla Custard', 9000.00, 4000.00, 1),

-- Kategori 3: Cake / Bolu (10 varian)
(23, 3, 'CAK-01', 'Bolu Jadul Messes Keju', 45000.00, 21000.00, 1),
(24, 3, 'CAK-02', 'Bolu Gulung Pandan Keju', 55000.00, 25000.00, 1),
(25, 3, 'CAK-03', 'Bolu Gulung Cokelat', 55000.00, 25000.00, 1),
(26, 3, 'CAK-04', 'Bolu Marmer Classic', 60000.00, 28000.00, 1),
(27, 3, 'CAK-05', 'Bolu Tape Keju', 55000.00, 25500.00, 1),
(28, 3, 'CAK-06', 'Bolu Pisang Panggang', 50000.00, 23000.00, 1),
(29, 3, 'CAK-07', 'Chiffon Cake Pandan', 58000.00, 26000.00, 1),
(30, 3, 'CAK-08', 'Chiffon Cake Keju', 62000.00, 28500.00, 1),
(31, 3, 'CAK-09', 'Lapis Surabaya Slice', 18000.00, 8500.00, 1),
(32, 3, 'CAK-10', 'Bolu Kukus Mekar (Pack 4)', 20000.00, 9000.00, 1),

-- Kategori 4: Roti Varian Lain (8 varian)
(33, 4, 'RVL-01', 'Roti Sobek Cokelat Keju', 28000.00, 13000.00, 1),
(34, 4, 'RVL-02', 'Roti Tawar Kupas', 18000.00, 8000.00, 1),
(35, 4, 'RVL-03', 'Roti Tawar Gandum', 22000.00, 10000.00, 1),
(36, 4, 'RVL-04', 'Roti Sosis Panggang', 11000.00, 5200.00, 1),
(37, 4, 'RVL-05', 'Roti Pizza Mini', 12000.00, 5600.00, 1),
(38, 4, 'RVL-06', 'Cinnamon Roll Glaze', 14000.00, 6200.00, 1),
(39, 4, 'RVL-07', 'Garlic Cheese Bread', 16000.00, 7400.00, 1),
(40, 4, 'RVL-08', 'Croissant Butter', 18000.00, 8500.00, 1),

-- Kategori 5: Kopi Oentoeng (7 varian)
(41, 5, 'KOP-01', 'Kopi Oentoeng Susu Gula Aren', 15000.00, 6000.00, 1),
(42, 5, 'KOP-02', 'Kopi Oentoeng Hitam Tubruk', 10000.00, 3500.00, 1),
(43, 5, 'KOP-03', 'Kopi Oentoeng Caramel Latte', 18000.00, 7500.00, 1),
(44, 5, 'KOP-04', 'Kopi Oentoeng Hazelnut', 18000.00, 7500.00, 1),
(45, 5, 'KOP-05', 'Kopi Oentoeng Pandan Latte', 17000.00, 7000.00, 1),
(46, 5, 'KOP-06', 'Es Cokelat Oentoeng', 15000.00, 6200.00, 1),
(47, 5, 'KOP-07', 'Matcha Latte Oentoeng', 18000.00, 7800.00, 1),

-- Kategori 6: Fudgy Brownies (6 varian)
(48, 6, 'BRW-01', 'Fudgy Brownies Original Almond', 45000.00, 21000.00, 1),
(49, 6, 'BRW-02', 'Fudgy Brownies Chocochips', 45000.00, 21000.00, 1),
(50, 6, 'BRW-03', 'Fudgy Brownies Keju Panggang', 48000.00, 22500.00, 1),
(51, 6, 'BRW-04', 'Fudgy Brownies Lotus Biscoff', 55000.00, 26000.00, 1),
(52, 6, 'BRW-05', 'Fudgy Brownies Mix 4 Topping', 52000.00, 24500.00, 1),
(53, 6, 'BRW-06', 'Fudgy Brownies Slice', 14000.00, 6500.00, 1);

-- 7. Units, Suppliers & Sample Ingredients
INSERT IGNORE INTO `units` (`id`, `kode`, `nama_satuan`) VALUES
(1, 'gr', 'Gram'),
(2, 'ml', 'Mililiter'),
(3, 'butir', 'Butir'),
(4, 'pcs', 'Pieces');

INSERT IGNORE INTO `suppliers` (`id`, `nama_supplier`, `kontak`, `alamat`, `is_aktif`) VALUES
(1, 'Toko Bahan Kue Sumber Rezeki', '0812-0000-1111', 'Jl. Pasar Besar No. 12', 1),
(2, 'Distributor Kopi & Susu Nusantara', '0813-0000-2222', 'Jl. Merdeka No. 45', 1);

INSERT IGNORE INTO `ingredients` (`id`, `unit_id`, `kode_bahan`, `nama_bahan`, `stok_awal`, `stok_minimum`, `harga_rata_rata`, `is_aktif`) VALUES
(1, 1, 'BHN-01', 'Tepung Terigu Protein Tinggi', 10000.0000, 2000.0000, 14.00, 1),
(2, 1, 'BHN-02', 'Gula Pasir Halus', 5000.0000, 1000.0000, 17.00, 1),
(3, 1, 'BHN-03', 'Butter / Mentega', 3000.0000, 500.0000, 95.00, 1),
(4, 3, 'BHN-04', 'Telur Ayam Negeri', 120.0000, 30.0000, 2000.00, 1),
(5, 1, 'BHN-05', 'Dark Chocolate Compound', 2500.0000, 500.0000, 75.00, 1),
(6, 1, 'BHN-06', 'Keju Cheddar Blok', 2000.0000, 400.0000, 85.00, 1),
(7, 2, 'BHN-07', 'Susu UHT Full Cream', 5000.0000, 1000.0000, 20.00, 1),
(8, 1, 'BHN-08', 'Biji Kopi Espresso Blend', 1000.0000, 250.0000, 180.00, 1);

-- 8. Sample Recipe untuk Bluder Original (dish_id = 1, 10 porsi/batch)
INSERT IGNORE INTO `recipes` (`id`, `dish_id`, `versi`, `hasil_porsi`, `is_aktif`, `catatan`) VALUES
(1, 1, 'v1', 10, 1, 'Resep standar 10 pcs Bluder Original');

INSERT IGNORE INTO `recipe_items` (`id`, `recipe_id`, `ingredient_id`, `jumlah_per_batch`) VALUES
(1, 1, 1, 500.0000),
(2, 1, 2, 120.0000),
(3, 1, 3, 150.0000),
(4, 1, 4, 4.0000),
(5, 1, 7, 200.0000);
