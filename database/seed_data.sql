-- Seed Data Dummy untuk POS Minimart
-- Aman dijalankan berulang kali (menggunakan INSERT IGNORE / lookup ID)
-- Tanggal transaksi dibuat dinamis relatif terhadap CURDATE() agar grafik 7 hari terakhir selalu tampil.

USE pos_minimart;

-- 1. Kategori Barang
INSERT IGNORE INTO kategori_barang (id, nama_kategori, deskripsi) VALUES
(101, 'Makanan Ringan', 'Snack, biskuit, dan makanan ringan'),
(102, 'Minuman', 'Air mineral, teh, kopi, dan susu'),
(103, 'Sembako & Bahan Pokok', 'Beras, minyak goreng, gula, dan mie instan'),
(104, 'Kebutuhan Rumah Tangga', 'Deterjen, pembersih, dan perlengkapan rumah'),
(105, 'Perawatan Diri', 'Sabun, sampo, dan perawatan tubuh');

-- 2. Vendor
INSERT IGNORE INTO vendor (id, nama_vendor, alamat, telepon, email) VALUES
(101, 'PT. Indofood Sukses Makmur', 'Jl. Jend. Sudirman Kav. 76-78, Jakarta', '021-57958822', 'sales@indofood.co.id'),
(102, 'PT. Wings Surya', 'Jl. Embong Malang No. 61-65, Surabaya', '031-5321988', 'order@wingscorp.com'),
(103, 'PT. Mayora Indah', 'Jl. Tomang Raya No. 21-23, Jakarta', '021-5655320', 'cs@mayora.co.id');

-- 3. Customer
INSERT IGNORE INTO customer (id, nama_customer, alamat, telepon, email) VALUES
(101, 'Pelanggan Umum', '-', '-', '-'),
(102, 'Budi Santoso', 'Jl. Melati No. 12', '081234567890', 'budi@example.com'),
(103, 'Siti Aminah', 'Jl. Kenanga No. 8', '081298765432', 'siti@example.com'),
(104, 'Andi Wijaya', 'Jl. Mawar No. 25', '081345678901', 'andi@example.com');

-- 4. Barang (12 Produk Minimart)
INSERT IGNORE INTO barang (kode_barang, nama_barang, kategori_id, satuan, harga_beli, harga_jual, diskon, stok, stok_minimum, tanggal_expired, deskripsi) VALUES
('BRG001', 'Indomie Goreng Original', 103, 'pcs', 2500.00, 3200.00, 0.00, 120, 20, DATE_ADD(CURDATE(), INTERVAL 180 DAY), 'Mie instan goreng rasa original 85g'),
('BRG002', 'Aqua Botol 600ml', 102, 'botol', 2500.00, 3500.00, 0.00, 95, 24, DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'Air mineral kemasan botol 600ml'),
('BRG003', 'Teh Pucuk Harum 350ml', 102, 'botol', 2800.00, 4000.00, 0.00, 80, 20, DATE_ADD(CURDATE(), INTERVAL 240 DAY), 'Minuman teh melati kemasan botol 350ml'),
('BRG004', 'Beras Premium 5kg', 103, 'karung', 62000.00, 72000.00, 0.00, 18, 5, DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'Beras pulen kualitas premium 5kg'),
('BRG005', 'Minyak Goreng Bimoli 2L', 103, 'pouch', 32000.00, 38000.00, 0.00, 25, 8, DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'Minyak goreng kelapa sawit 2 liter'),
('BRG006', 'Gula Pasir Gulaku 1kg', 103, 'pack', 14500.00, 17500.00, 0.00, 30, 10, DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'Gula pasir putih kemasan 1kg'),
('BRG007', 'Chitato Sapi Panggang 68g', 101, 'pcs', 8500.00, 11500.00, 0.00, 40, 10, DATE_ADD(CURDATE(), INTERVAL 150 DAY), 'Keripik kentang rasa sapi panggang'),
('BRG008', 'Kopi Kapal Api Special 165g', 102, 'pack', 12000.00, 15500.00, 0.00, 35, 10, DATE_ADD(CURDATE(), INTERVAL 300 DAY), 'Kopi bubuk hitam spesial 165g'),
('BRG009', 'Sabun Lifebuoy Cair 450ml', 105, 'pouch', 18000.00, 23000.00, 0.00, 6, 10, DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'Sabun mandi cair refill 450ml'),
('BRG010', 'Deterjen Rinso Anti Noda 770g', 104, 'pack', 21000.00, 26500.00, 0.00, 4, 8, DATE_ADD(CURDATE(), INTERVAL 365 DAY), 'Deterjen bubuk anti noda 770g'),
('BRG011', 'Susu Ultra Milk Coklat 250ml', 102, 'kotak', 5000.00, 7000.00, 0.00, 60, 15, DATE_ADD(CURDATE(), INTERVAL 120 DAY), 'Susu UHT rasa coklat 250ml'),
('BRG012', 'Roti Tawar Sari Roti', 101, 'pack', 12500.00, 16000.00, 0.00, 15, 5, DATE_ADD(CURDATE(), INTERVAL 7 DAY), 'Roti tawar lembut isi 10 lembar');

-- 5. Pembelian (Bulan Ini)
INSERT IGNORE INTO pembelian (no_faktur, vendor_id, user_id, total_harga, tanggal_pembelian, status) VALUES
('FAK-DEMO-001', 101, 1, 1650000.00, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 'completed'),
('FAK-DEMO-002', 102, 1, 980000.00, DATE_SUB(CURDATE(), INTERVAL 2 DAY), 'completed');

-- Detail Pembelian
INSERT INTO detail_pembelian (pembelian_id, barang_id, jumlah, harga_satuan, subtotal)
SELECT p.id, b.id, 100, 2500.00, 250000.00
FROM pembelian p, barang b
WHERE p.no_faktur = 'FAK-DEMO-001' AND b.kode_barang = 'BRG001'
AND NOT EXISTS (SELECT 1 FROM detail_pembelian dp WHERE dp.pembelian_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_pembelian (pembelian_id, barang_id, jumlah, harga_satuan, subtotal)
SELECT p.id, b.id, 20, 62000.00, 1240000.00
FROM pembelian p, barang b
WHERE p.no_faktur = 'FAK-DEMO-001' AND b.kode_barang = 'BRG004'
AND NOT EXISTS (SELECT 1 FROM detail_pembelian dp WHERE dp.pembelian_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_pembelian (pembelian_id, barang_id, jumlah, harga_satuan, subtotal)
SELECT p.id, b.id, 30, 32000.00, 960000.00
FROM pembelian p, barang b
WHERE p.no_faktur = 'FAK-DEMO-002' AND b.kode_barang = 'BRG005'
AND NOT EXISTS (SELECT 1 FROM detail_pembelian dp WHERE dp.pembelian_id = p.id AND dp.barang_id = b.id);

-- 6. Penjualan (Tersebar dalam 7 hari terakhir, termasuk hari ini)
INSERT IGNORE INTO penjualan (no_transaksi, user_id, customer_id, diskon, ppn, total_harga, total_bayar, kembalian, note, tanggal_penjualan) VALUES
('TRX-DEMO-001', 1, 101, 0.00, 10000.00, 110000.00, 150000.00, 40000.00, 'Transaksi demo H-6', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 6 DAY), '09:15:00')),
('TRX-DEMO-002', 1, 102, 0.00, 15000.00, 165000.00, 200000.00, 35000.00, 'Transaksi demo H-5', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 5 DAY), '11:30:00')),
('TRX-DEMO-003', 1, 103, 0.00, 12000.00, 132000.00, 150000.00, 18000.00, 'Transaksi demo H-4', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 4 DAY), '14:20:00')),
('TRX-DEMO-004', 1, 101, 0.00, 18000.00, 198000.00, 200000.00, 2000.00,  'Transaksi demo H-3', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 3 DAY), '16:45:00')),
('TRX-DEMO-005', 1, 104, 0.00, 22000.00, 242000.00, 250000.00, 8000.00,  'Transaksi demo H-2', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 2 DAY), '10:10:00')),
('TRX-DEMO-006', 1, 102, 0.00, 16000.00, 176000.00, 200000.00, 24000.00, 'Transaksi demo H-1', TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '15:05:00')),
('TRX-DEMO-007', 1, 101, 0.00, 14000.00, 154000.00, 200000.00, 46000.00, 'Transaksi demo hari ini 1', TIMESTAMP(CURDATE(), '09:40:00')),
('TRX-DEMO-008', 1, 103, 0.00, 11000.00, 121000.00, 150000.00, 29000.00, 'Transaksi demo hari ini 2', TIMESTAMP(CURDATE(), '13:25:00'));

-- Detail Penjualan (Variasi jumlah agar grafik pie & bar terlihat jelas)
-- TRX-DEMO-001 (H-6)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 12, 3200.00, 0.00, 38400.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-001' AND b.kode_barang = 'BRG001'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 10, 3500.00, 0.00, 35000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-001' AND b.kode_barang = 'BRG002'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 6, 4000.00, 0.00, 24000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-001' AND b.kode_barang = 'BRG003'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-002 (H-5)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 10, 3200.00, 0.00, 32000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-002' AND b.kode_barang = 'BRG001'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 8, 7000.00, 0.00, 56000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-002' AND b.kode_barang = 'BRG011'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 2, 38000.00, 0.00, 76000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-002' AND b.kode_barang = 'BRG005'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-003 (H-4)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 14, 3500.00, 0.00, 49000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-003' AND b.kode_barang = 'BRG002'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 7, 11500.00, 0.00, 80500.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-003' AND b.kode_barang = 'BRG007'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-004 (H-3)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 15, 4000.00, 0.00, 60000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-004' AND b.kode_barang = 'BRG003'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 6, 15500.00, 0.00, 93000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-004' AND b.kode_barang = 'BRG008'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 3, 16000.00, 0.00, 48000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-004' AND b.kode_barang = 'BRG012'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-005 (H-2)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 15, 3200.00, 0.00, 48000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-005' AND b.kode_barang = 'BRG001'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 2, 72000.00, 0.00, 144000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-005' AND b.kode_barang = 'BRG004'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 6, 7000.00, 0.00, 42000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-005' AND b.kode_barang = 'BRG011'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-006 (H-1)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 8, 3500.00, 0.00, 28000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-006' AND b.kode_barang = 'BRG002'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 5, 11500.00, 0.00, 57500.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-006' AND b.kode_barang = 'BRG007'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 4, 17500.00, 0.00, 70000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-006' AND b.kode_barang = 'BRG006'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-007 (Hari Ini 1)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 8, 3200.00, 0.00, 25600.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-007' AND b.kode_barang = 'BRG001'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 8, 4000.00, 0.00, 32000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-007' AND b.kode_barang = 'BRG003'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 8, 7000.00, 0.00, 56000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-007' AND b.kode_barang = 'BRG011'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 5, 16000.00, 0.00, 80000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-007' AND b.kode_barang = 'BRG012'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

-- TRX-DEMO-008 (Hari Ini 2)
INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 6, 3500.00, 0.00, 21000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-008' AND b.kode_barang = 'BRG002'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 6, 11500.00, 0.00, 69000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-008' AND b.kode_barang = 'BRG007'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);

INSERT INTO detail_penjualan (penjualan_id, barang_id, jumlah, harga_satuan, diskon, subtotal)
SELECT p.id, b.id, 2, 15500.00, 0.00, 31000.00 FROM penjualan p, barang b
WHERE p.no_transaksi = 'TRX-DEMO-008' AND b.kode_barang = 'BRG008'
AND NOT EXISTS (SELECT 1 FROM detail_penjualan dp WHERE dp.penjualan_id = p.id AND dp.barang_id = b.id);
