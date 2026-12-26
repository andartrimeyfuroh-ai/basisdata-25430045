-- p06_uji_kopma_25430045.sql
-- Modul 6, langkah D.7: delapan skenario uji Kopma (UJ-01 .. UJ-08).
-- Tiap skenario ditandai dengan komentar kode UJ. Perintah yang HARUS ditolak
-- menghasilkan galat; jalankan satu per satu di klien mysql (mhs_045) dan
-- tangkap layar tiap hasil. Skenario diterima (UJ-01, UJ-02) memakai nomor
-- nota baru PJ-2609-0150 dan PJ-2609-0151, lalu dibersihkan di akhir sehingga
-- data dasar dari p06_data_kopma tetap sama.
USE kopma_045;

-- UJ-01 Nota baru dengan anggota aktif -> diterima (AB-02)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0150', '2026-09-26 10:00:00', p.id_petugas, a.id_anggota, 10000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0005'
WHERE p.kode_petugas = 'K03';
SELECT no_nota_penjualan, id_anggota FROM penjualan WHERE no_nota_penjualan = 'PJ-2609-0150';

-- UJ-02 Nota tanpa anggota (umum) -> diterima, id_anggota NULL (AB-02)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0151', '2026-09-26 10:05:00', p.id_petugas, NULL, 5000
FROM petugas p WHERE p.kode_petugas = 'K03';
SELECT no_nota_penjualan, id_anggota FROM penjualan WHERE no_nota_penjualan = 'PJ-2609-0151';

-- UJ-03 Stok diubah menjadi -5 -> ditolak, ERROR 4025 (AB-03)
UPDATE barang SET stok_barang = -5 WHERE kode_barang = 'ATK-001';

-- UJ-04 Nota dengan nomor yang sudah ada -> ditolak, ERROR 1062 (AB-01)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0142', '2026-09-26 10:10:00', p.id_petugas, NULL, 5000
FROM petugas p WHERE p.kode_petugas = 'K03';

-- UJ-05 Detail dengan qty 0 -> ditolak, ERROR 4025 (ck_detail_qty)
INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 0, b.harga_jual_barang
FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-001'
WHERE pj.no_nota_penjualan = 'PJ-2609-0150';

-- UJ-06 Anggota dengan NIM kembar -> ditolak, ERROR 1062 (AB-05)
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('A-0006', '2301010123', 'Orang Lain', 'Ilmu Komputer', '2026-09-26');

-- UJ-07 Penjualan oleh petugas tidak dikenal -> ditolak, ERROR 1452 (fk_penjualan_petugas)
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2609-0152', '2026-09-26 10:15:00', 99, NULL, 5000);

-- UJ-08 UPDATE tanpa WHERE di mode aman -> ditolak, ERROR 1175 (kebijakan lab)
SET sql_safe_updates = 1;
UPDATE barang SET harga_jual_barang = harga_jual_barang * 1.05;
SET sql_safe_updates = 0;

-- Pembersihan: hapus nota uji supaya data kembali seperti semula.
DELETE FROM penjualan WHERE no_nota_penjualan IN ('PJ-2609-0150', 'PJ-2609-0151');
SELECT COUNT(*) AS jumlah_nota_kembali_normal FROM penjualan;
