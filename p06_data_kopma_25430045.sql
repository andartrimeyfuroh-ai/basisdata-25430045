-- p06_data_kopma_25430045.sql
-- Modul 6, langkah D.1-D.4: data sampel Kopma (basis data kopma_045).
-- Jalankan SETELAH p05_ddl_kopma_25430045.sql (DDL itu mengosongkan semua tabel).
-- Urutan: induk dahulu (petugas, anggota, barang, pemasok), lalu transaksi.
-- Kunci tamu diisi lewat kode alami (kode_petugas, no_anggota, kode_barang)
-- dengan INSERT ... SELECT, bukan dengan menebak nilai AUTO_INCREMENT.
--
-- Nota PJ-2609-0142 mengikuti Gambar 2.5 di buku: tanggal 24-09-2026 10:15,
-- kasir Rina (K03), anggota A-0457 / Budi S., tiga barang, jumlah 29.000,
-- diskon 5% 1.450, total 27.550, bayar 30.000, kembali 2.450.

USE kopma_045;

-- ===== Data induk (INSERT banyak baris) =====

INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('K03', 'Rina Aprilia',   'kasir'),
  ('G01', 'Agus Salim',     'gudang'),
  ('T01', 'Hendra Wijaya',  'ketua');

-- Lima anggota: tiga aktif, dua nonaktif (A-0003 tanpa penjualan,
-- A-0004 masih punya nota lama; keduanya dipakai pada Latihan E.1).
INSERT INTO anggota
  (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, status_anggota, tgl_daftar_anggota)
VALUES
  ('A-0457', '2301010123', 'Budi Setiawan', 'Ilmu Komputer', '081234560001', 'aktif',    '2026-09-01'),
  ('A-0002', '2301010245', 'Dimas Pratama', 'Manajemen',      NULL,           'aktif',    '2026-09-03'),
  ('A-0003', '2201020311', 'Sinta Maharani','Akuntansi',      '081234560003', 'nonaktif', '2024-08-15'),
  ('A-0004', '2201020422', 'Fajar Nugroho', 'Hukum',          '081234560004', 'nonaktif', '2024-09-10'),
  ('A-0005', '2401030517', 'Putri Ayu',     'Ilmu Komputer', '081234560005', 'aktif',    '2026-09-05');

INSERT INTO barang
  (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang, stok_min_barang)
VALUES
  ('ATK-001', 'Pulpen gel 0.5',       'ATK',     4000, 35, 10),
  ('ATK-002', 'Buku tulis 58 lembar', 'ATK',     6500, 40, 10),
  ('MKN-001', 'Roti cokelat',         'makanan', 6500, 20, 10),
  ('MKN-002', 'Keripik singkong',     'makanan', 8000, 25,  8),
  ('MKN-003', 'Biskuit kelapa',       'makanan', 5000, 30,  8),
  ('MKN-004', 'Wafer cokelat',        'makanan', 3500, 30,  8),
  ('MNM-001', 'Air mineral 600 ml',   'minuman', 4000, 48, 12),
  ('MNM-002', 'Teh kotak',            'minuman', 4500, 24, 10);

INSERT INTO pemasok (nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
  ('CV Sumber Makmur',  '0721555101', 'Jl. Ki Hajar Dewantara 12, Metro'),
  ('PT Nusantara Snack','0721555202', 'Jl. Jenderal Sudirman 45, Bandar Lampung'),
  ('UD Tulis Jaya',     NULL,         'Jl. Pahlawan 7, Metro');

-- ===== Nota contoh PJ-2609-0142 (Modul 2, Gambar 2.5) =====
-- Anggota aktif A-0457, diskon 5% (AB-02).
-- Jumlah 29.000 - diskon 1.450 = total 27.550; bayar 30.000; kembali 2.450.

INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0142', '2026-09-24 10:15:00', p.id_petugas, a.id_anggota, 30000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0457'
WHERE p.kode_petugas = 'K03';

-- Harga satuan disalin dari harga jual saat ini (AB-04).
INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, v.qty, b.harga_jual_barang
FROM (SELECT 'ATK-001' AS kode, 3 AS qty      -- Pulpen gel 0.5
      UNION ALL SELECT 'ATK-002', 2           -- Buku tulis 58
      UNION ALL SELECT 'MNM-001', 1) v        -- Air mineral 600
JOIN barang b     ON b.kode_barang = v.kode
JOIN penjualan pj ON pj.no_nota_penjualan = 'PJ-2609-0142';

-- Stok dikurangi sesuai qty (langkah D.4).
UPDATE barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
JOIN penjualan p        ON p.id_penjualan = d.id_penjualan
SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0142';

-- ===== Nota lain =====

-- Pembeli umum (id_anggota NULL, tanpa diskon): jumlah 11.500, bayar 12.000.
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0143', '2026-09-24 11:02:00', p.id_petugas, NULL, 12000
FROM petugas p WHERE p.kode_petugas = 'K03';

INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, v.qty, b.harga_jual_barang
FROM (SELECT 'MKN-004' AS kode, 2 AS qty
      UNION ALL SELECT 'MNM-002', 1) v
JOIN barang b     ON b.kode_barang = v.kode
JOIN penjualan pj ON pj.no_nota_penjualan = 'PJ-2609-0143';

UPDATE barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
JOIN penjualan p        ON p.id_penjualan = d.id_penjualan
SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0143';

-- Anggota aktif A-0002: jumlah 29.500 - diskon 1.475 = 28.025; bayar 30.000.
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2609-0144', '2026-09-25 09:40:00', p.id_petugas, a.id_anggota, 30000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0002'
WHERE p.kode_petugas = 'K03';

INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, v.qty, b.harga_jual_barang
FROM (SELECT 'ATK-002' AS kode, 3 AS qty
      UNION ALL SELECT 'MKN-003', 2) v
JOIN barang b     ON b.kode_barang = v.kode
JOIN penjualan pj ON pj.no_nota_penjualan = 'PJ-2609-0144';

UPDATE barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
JOIN penjualan p        ON p.id_penjualan = d.id_penjualan
SET b.stok_barang = b.stok_barang - d.qty_detail_penjualan
WHERE p.no_nota_penjualan = 'PJ-2609-0144';

-- Nota lama (2024) milik A-0004, kini nonaktif. Harga saat itu Rp3.000 per botol,
-- sedangkan harga jual sekarang Rp4.000: bukti AB-04 (harga satuan disimpan per nota).
-- Stok tidak diubah: nota ini tercatat sebelum angka stok awal di atas berlaku.
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2410-0007', '2024-10-02 13:15:00', p.id_petugas, a.id_anggota, 6000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0004'
WHERE p.kode_petugas = 'K03';

INSERT INTO detail_penjualan
  (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, 3000
FROM barang b JOIN penjualan pj ON pj.no_nota_penjualan = 'PJ-2410-0007'
WHERE b.kode_barang = 'MNM-001';

-- ===== Satu pembelian dari pemasok (melengkapi tabel pembelian) =====

INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, id_pemasok, id_petugas, status_pembelian)
SELECT 'FK-8841', '2026-09-10', s.id_pemasok, p.id_petugas, 'diterima'
FROM pemasok s JOIN petugas p ON p.kode_petugas = 'G01'
WHERE s.nama_pemasok = 'PT Nusantara Snack';

INSERT INTO detail_pembelian
  (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
SELECT pb.id_pembelian, b.id_barang, v.qty, v.harga
FROM (SELECT 'MKN-004' AS kode, 30 AS qty, 2500 AS harga
      UNION ALL SELECT 'MNM-002', 24, 3200) v
JOIN barang b      ON b.kode_barang = v.kode
JOIN pembelian pb  ON pb.no_faktur_pembelian = 'FK-8841';

-- ===== Jumlah baris per tabel (bukti untuk laporan) =====
SELECT 'petugas' AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota',          COUNT(*) FROM anggota
UNION ALL SELECT 'barang',           COUNT(*) FROM barang
UNION ALL SELECT 'pemasok',          COUNT(*) FROM pemasok
UNION ALL SELECT 'penjualan',        COUNT(*) FROM penjualan
UNION ALL SELECT 'detail_penjualan', COUNT(*) FROM detail_penjualan
UNION ALL SELECT 'pembelian',        COUNT(*) FROM pembelian
UNION ALL SELECT 'detail_pembelian', COUNT(*) FROM detail_pembelian;

-- Rincian nota contoh PJ-2609-0142 (bandingkan dengan nota di Modul 2).
SELECT b.kode_barang, b.nama_barang, d.qty_detail_penjualan AS qty,
       d.harga_satuan_detail_penjualan AS harga,
       d.qty_detail_penjualan * d.harga_satuan_detail_penjualan AS subtotal
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b    ON b.id_barang    = d.id_barang
WHERE p.no_nota_penjualan = 'PJ-2609-0142';
