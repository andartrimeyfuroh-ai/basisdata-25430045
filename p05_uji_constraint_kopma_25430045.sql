-- p05_uji_constraint_kopma_25430045.sql
-- Langkah D.5: data induk secukupnya, lalu perintah yang HARUS ditolak.
-- Jalankan satu per satu di klien mysql agar galat tiap perintah terlihat
-- (jangan lewat "mysql < berkas": eksekusi berhenti di galat pertama).
USE kopma_045;

-- Data induk secukupnya
INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas)
VALUES ('K01','Sari Wulandari','kasir'), ('G01','Budi Santoso','gudang');

INSERT INTO barang (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang)
VALUES ('ATK-001','Pulpen hitam','ATK',4000,35), ('MKN-001','Roti cokelat','makanan',6500,20);

INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('A-0001','2301010123','Rina Putri','Ilmu Komputer','2026-09-01');

-- 1. Kunci tamu tak dikenal -> ERROR 1452 (fk_penjualan_petugas)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, bayar_penjualan)
VALUES ('PJ-2609-0001', NOW(), 99, 10000);

-- 2. Stok negatif -> ERROR 4025 (ck_barang_stok), AB-03
UPDATE barang SET stok_barang = -1 WHERE kode_barang = 'ATK-001';

-- 3. NIM ganda -> ERROR 1062 (uq_anggota_nim), AB-05
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('A-0002','2301010123','Orang Lain','Ilmu Komputer','2026-09-02');

-- 4. Qty nol di detail -> ERROR 4025 (ck_detail_qty)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, bayar_penjualan)
VALUES ('PJ-2609-0002', NOW(), 1, 10000);
INSERT INTO detail_penjualan VALUES (LAST_INSERT_ID(), 1, 0, 4000);

-- 5. Menghapus induk yang masih dirujuk -> ERROR 1451
DELETE FROM petugas WHERE id_petugas = 1;
