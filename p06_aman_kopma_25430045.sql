-- p06_aman_kopma_25430045.sql
-- Modul 6, langkah D.5-D.6: mode aman, CASCADE, dan penghapusan petugas.
-- Jalankan SATU PER SATU di klien mysql (login sebagai mhs_045) agar setiap
-- hasil dan galat dapat ditangkap layar. Jangan lewat "mysql < berkas".
USE kopma_045;

-- ===== D.5 Mode aman =====
SET sql_safe_updates = 1;
SELECT @@sql_safe_updates;

-- (a) Tanpa WHERE: HARUS ditolak -> ERROR 1175
UPDATE barang SET harga_jual_barang = harga_jual_barang * 1.05;

-- (b) Dengan syarat kolom kunci: diterima. Lalu kembalikan.
UPDATE barang SET harga_jual_barang = harga_jual_barang + 500 WHERE kode_barang = 'ATK-001';
SELECT kode_barang, harga_jual_barang FROM barang WHERE kode_barang = 'ATK-001';
UPDATE barang SET harga_jual_barang = harga_jual_barang - 500 WHERE kode_barang = 'ATK-001';

-- ===== D.6 CASCADE dan penghapusan petugas =====

-- Buat nota uji kedua beserta dua baris detail.
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0199', '2026-09-26 08:00:00', p.id_petugas, NULL, 10000
FROM petugas p WHERE p.kode_petugas = 'K03';

INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang
FROM barang b JOIN penjualan pj ON pj.no_nota_penjualan = 'PJ-2609-0199'
WHERE b.kode_barang IN ('ATK-001', 'MKN-001');

-- Sebelum: 2 baris detail.
SELECT COUNT(*) AS detail_sebelum FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0199';

-- Hapus nota (no_nota_penjualan berindeks UNIQUE, jadi lolos mode aman).
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2609-0199';

-- Sesudah: detail ikut terhapus (ON DELETE CASCADE). Sisa detail milik nota lain.
SELECT COUNT(*) AS nota_uji_tersisa  FROM penjualan WHERE no_nota_penjualan = 'PJ-2609-0199';
SELECT COUNT(*) AS detail_total_sisa FROM detail_penjualan;

-- Hapus petugas yang pernah melayani penjualan -> ERROR 1451
DELETE FROM petugas WHERE kode_petugas = 'K03';
