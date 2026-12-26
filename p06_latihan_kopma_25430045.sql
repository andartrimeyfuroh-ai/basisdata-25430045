-- p06_latihan_kopma_25430045.sql
-- Modul 6, Latihan E.1 dan E.2 (Kopma). Jalankan sebagai mhs_045.
-- Skrip ini mengubah data. Untuk mengulang dari awal, jalankan lagi
-- p05_ddl_kopma_25430045.sql lalu p06_data_kopma_25430045.sql.
USE kopma_045;

-- ===== E.1 Arsipkan anggota nonaktif yang mendaftar sebelum 2025 =====
-- Syarat tambahan: anggota yang masih punya penjualan TIDAK ikut dipindah.

DROP TABLE IF EXISTS anggota_arsip;
CREATE TABLE anggota_arsip LIKE anggota;

INSERT INTO anggota_arsip
SELECT a.*
FROM anggota a
WHERE a.status_anggota = 'nonaktif'
  AND a.tgl_daftar_anggota < '2025-01-01'
  AND NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_anggota = a.id_anggota);

-- Hanya A-0003 yang terpindah; A-0004 tertahan karena punya nota PJ-2410-0007.
SELECT no_anggota, nama_anggota FROM anggota_arsip;

-- Hapus dari tabel asal dengan mode aman menyala. Server menolak DELETE yang
-- hanya memakai subkueri IN (ERROR 1175), sehingga ditambah syarat
-- "id_anggota > 0" pada kolom kunci primer.
SET sql_safe_updates = 1;
DELETE FROM anggota
WHERE id_anggota > 0
  AND id_anggota IN (SELECT id_anggota FROM anggota_arsip);
SET sql_safe_updates = 0;

SELECT no_anggota, nama_anggota, status_anggota FROM anggota ORDER BY no_anggota;

-- ===== E.2 Naikkan harga makanan 5%, bulatkan ke ratusan terdekat =====
-- "AND id_barang > 0" memenuhi syarat kolom kunci pada mode aman.

SELECT kode_barang, harga_jual_barang AS harga_lama FROM barang
WHERE kategori_barang = 'makanan' ORDER BY kode_barang;

SET sql_safe_updates = 1;
UPDATE barang
SET harga_jual_barang = ROUND(harga_jual_barang * 1.05, -2)
WHERE kategori_barang = 'makanan' AND id_barang > 0;
SET sql_safe_updates = 0;

SELECT kode_barang, harga_jual_barang AS harga_baru FROM barang
WHERE kategori_barang = 'makanan' ORDER BY kode_barang;

-- Bukti AB-04: harga di nota lama tidak ikut naik.
SELECT b.kode_barang,
       d.harga_satuan_detail_penjualan AS harga_di_nota_0143,
       b.harga_jual_barang             AS harga_jual_sekarang
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b    ON b.id_barang    = d.id_barang
WHERE p.no_nota_penjualan = 'PJ-2609-0143' AND b.kode_barang = 'MKN-004';
