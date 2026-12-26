-- p06_data_25430045.sql
-- Milestone Proyek 6: data sampel Perpustakaan Kampus Pustaka Sejahtera (fiktif).
-- NIM 25430045 | basis data perpus_045 | P = 1  (P = (45 mod 9) + 1)
--
-- Ketentuan buku: setiap tabel induk >= 5 baris; tabel transaksi utama
-- >= 10 x P baris pada >= 3 tanggal berbeda.
--   induk     : anggota 7, petugas 5, judul 8, eksemplar 15
--   transaksi : peminjaman 10 (lima tanggal: 5, 7, 12, 14, 19 Oktober 2026),
--               detail_peminjaman 17, denda 3
-- Dijalankan SETELAH p05_ddl_25430045.sql (DDL itu mengosongkan semua tabel),
-- sehingga seluruh paket dapat dibangun ulang dari basis data kosong.
--
-- Data sengaja konsisten dengan aturan bisnis:
--   AB-02  tidak ada slip dengan lebih dari 3 eksemplar
--   AB-03  semua peminjam berstatus aktif saat meminjam
--   AB-04  tarif denda Rp1.000 per hari disimpan di tiap baris detail
--   AB-05  eksemplar yang belum kembali berstatus 'dipinjam'; yang hilang 'hilang'
--   AB-06  jatuh tempo = tanggal pinjam + 7 hari
--   AB-07  anggota dengan denda belum lunas tidak punya slip baru sesudahnya
--   AB-10  denda hilang = harga pengganti buku, dicatat terpisah

USE perpus_045;

-- ===== Tabel induk =====

INSERT INTO anggota
  (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota, status_aktif_anggota)
VALUES
  ('M-0001', '25430011',   'Aulia Rahma',     'Ilmu Komputer',  '081234567801', '2026-08-20', 'aktif'),
  ('M-0002', '25430012',   'Bima Prakoso',    'Ilmu Komputer',  '081234567802', '2026-08-20', 'aktif'),
  ('M-0003', '25430023',   'Citra Lestari',   'Manajemen',      NULL,           '2026-08-22', 'aktif'),
  ('M-0004', '25430031',   'Dewi Anggraini',  'Akuntansi',      '081234567804', '2026-08-25', 'aktif'),
  ('M-0005', '25430038',   'Eko Saputra',     'Pendidikan Matematika', '081234567805', '2026-08-25', 'aktif'),
  ('M-0006', '25430041',   'Farhan Maulana',  'Hukum',          '081234567806', '2025-02-10', 'nonaktif'),
  ('M-0007', '0012058801', 'Hendra Kusuma',   'Ilmu Komputer',  '081234567807', '2026-08-18', 'aktif');  -- NIDN 10 digit

INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('PT-01', 'Sari Wulandari', 'pustakawan'),
  ('PT-02', 'Budi Santoso',   'pustakawan'),
  ('PT-03', 'Lina Marlina',   'koleksi'),
  ('PT-04', 'Rudi Hartono',   'koleksi'),
  ('PT-05', 'Dedi Kurniawan', 'kepala');

INSERT INTO judul
  (kode_judul, isbn_judul, judul_buku, pengarang_judul, penerbit_judul, tahun_terbit_judul, kategori_judul)
VALUES
  ('J-0001', '9786020000011', 'Sistem Basis Data',             'Dedi Irawan',      'Pustaka Kampus', 2024, 'Komputer'),
  ('J-0002', '9786020000028', 'Algoritma dan Pemrograman',     'Rina Marlina',     'Informatika',    2022, 'Komputer'),
  ('J-0003', '9786020000035', 'Akuntansi Dasar',               'Yusuf Hidayat',    'Mitra Ilmu',     2021, 'Ekonomi'),
  ('J-0004', '9786020000042', 'Pengantar Manajemen',           'Maya Sari',        'Mitra Ilmu',     2020, 'Ekonomi'),
  ('J-0005', NULL,            'Kalkulus Jilid 1',              'Purcell',          NULL,             2015, 'Matematika'),
  ('J-0006', '9786020000066', 'Pengantar Ilmu Hukum',          'Satjipto Wibowo',  'Nusantara',      2019, 'Hukum'),
  ('J-0007', '9786020000073', 'Jaringan Komputer',             'Andi Setiawan',    'Informatika',    2023, 'Komputer'),
  ('J-0008', '9786020000080', 'Metodologi Penelitian',         'Sugiyono',         'Alfabeta',       2018, 'Umum');

-- Kunci tamu id_judul diisi lewat kode_judul (kode alami), bukan tebakan id.
INSERT INTO eksemplar (no_induk_eksemplar, id_judul, kondisi_eksemplar, status_eksemplar)
SELECT v.no_induk, j.id_judul, v.kondisi, v.status
FROM (
        SELECT 'EKS-00001' AS no_induk, 'J-0001' AS kj, 'baik' AS kondisi, 'tersedia' AS status
  UNION ALL SELECT 'EKS-00002', 'J-0001', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00003', 'J-0002', 'baik',         'dipinjam'   -- slip 0009
  UNION ALL SELECT 'EKS-00004', 'J-0002', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00005', 'J-0003', 'baik',         'dipinjam'   -- slip 0009
  UNION ALL SELECT 'EKS-00006', 'J-0004', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00007', 'J-0004', 'rusak ringan', 'tersedia'
  UNION ALL SELECT 'EKS-00008', 'J-0005', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00009', 'J-0006', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00010', 'J-0006', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00011', 'J-0007', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00012', 'J-0007', 'baik',         'tersedia'
  UNION ALL SELECT 'EKS-00013', 'J-0008', 'rusak berat',  'hilang'     -- hilang pada slip 0006
  UNION ALL SELECT 'EKS-00014', 'J-0008', 'baik',         'dipinjam'   -- slip 0010
  UNION ALL SELECT 'EKS-00015', 'J-0008', 'rusak berat',  'rusak'
) v
JOIN judul j ON j.kode_judul = v.kj;

-- ===== Peminjaman (10 slip, 5 tanggal) =====
-- Jatuh tempo = tanggal pinjam + 7 hari (AB-06).

INSERT INTO peminjaman
  (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT v.slip, v.waktu, v.tempo, a.id_anggota, p.id_petugas
FROM (
        SELECT 'PM-2610-0001' AS slip, '2026-10-05 09:10:00' AS waktu, '2026-10-12' AS tempo, 'M-0001' AS ma, 'PT-01' AS kp
  UNION ALL SELECT 'PM-2610-0002', '2026-10-05 13:40:00', '2026-10-12', 'M-0002', 'PT-02'
  UNION ALL SELECT 'PM-2610-0003', '2026-10-07 10:05:00', '2026-10-14', 'M-0003', 'PT-01'
  UNION ALL SELECT 'PM-2610-0004', '2026-10-07 15:20:00', '2026-10-14', 'M-0004', 'PT-02'
  UNION ALL SELECT 'PM-2610-0005', '2026-10-12 08:50:00', '2026-10-19', 'M-0001', 'PT-01'
  UNION ALL SELECT 'PM-2610-0006', '2026-10-12 11:30:00', '2026-10-19', 'M-0005', 'PT-02'
  UNION ALL SELECT 'PM-2610-0007', '2026-10-14 09:30:00', '2026-10-21', 'M-0007', 'PT-01'
  UNION ALL SELECT 'PM-2610-0008', '2026-10-14 14:00:00', '2026-10-21', 'M-0002', 'PT-02'
  UNION ALL SELECT 'PM-2610-0009', '2026-10-19 10:15:00', '2026-10-26', 'M-0001', 'PT-01'
  UNION ALL SELECT 'PM-2610-0010', '2026-10-19 16:45:00', '2026-10-26', 'M-0007', 'PT-02'
) v
JOIN anggota a ON a.no_anggota   = v.ma
JOIN petugas p ON p.kode_petugas = v.kp;

-- ===== Detail peminjaman (17 baris, maksimal 3 per slip) =====
-- tarif_denda_detail = 1000 (Rp per hari, AB-04). tgl_kembali NULL = belum kembali.

INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail, tgl_kembali_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, 1000, v.kembali
FROM (
        SELECT 'PM-2610-0001' AS slip, 'EKS-00001' AS induk, '2026-10-11' AS kembali
  UNION ALL SELECT 'PM-2610-0001', 'EKS-00003', '2026-10-10'
  UNION ALL SELECT 'PM-2610-0002', 'EKS-00005', '2026-10-12'
  UNION ALL SELECT 'PM-2610-0002', 'EKS-00006', '2026-10-12'
  UNION ALL SELECT 'PM-2610-0002', 'EKS-00008', '2026-10-15'   -- terlambat 3 hari
  UNION ALL SELECT 'PM-2610-0003', 'EKS-00009', '2026-10-14'
  UNION ALL SELECT 'PM-2610-0004', 'EKS-00010', '2026-10-14'
  UNION ALL SELECT 'PM-2610-0004', 'EKS-00011', '2026-10-19'   -- terlambat 5 hari
  UNION ALL SELECT 'PM-2610-0005', 'EKS-00002', '2026-10-18'
  UNION ALL SELECT 'PM-2610-0006', 'EKS-00012', '2026-10-19'
  UNION ALL SELECT 'PM-2610-0006', 'EKS-00013', NULL           -- hilang
  UNION ALL SELECT 'PM-2610-0007', 'EKS-00004', '2026-10-20'
  UNION ALL SELECT 'PM-2610-0007', 'EKS-00007', '2026-10-20'
  UNION ALL SELECT 'PM-2610-0008', 'EKS-00001', '2026-10-21'
  UNION ALL SELECT 'PM-2610-0009', 'EKS-00003', NULL           -- masih dipinjam
  UNION ALL SELECT 'PM-2610-0009', 'EKS-00005', NULL           -- masih dipinjam
  UNION ALL SELECT 'PM-2610-0010', 'EKS-00014', NULL           -- masih dipinjam
) v
JOIN peminjaman pm ON pm.no_slip_peminjaman   = v.slip
JOIN eksemplar e   ON e.no_induk_eksemplar    = v.induk;

-- ===== Denda (3 baris) =====
-- 1) terlambat 3 hari x Rp1.000, sudah lunas
-- 2) terlambat 5 hari x Rp1.000, belum lunas (M-0004 tidak boleh meminjam lagi, AB-07)
-- 3) buku hilang: sebesar harga pengganti Rp85.000 (AB-10), belum lunas

INSERT INTO denda
  (no_denda, id_peminjaman, id_eksemplar, jenis_denda, hari_terlambat_denda,
   jumlah_denda, status_bayar_denda, tgl_bayar_denda)
SELECT v.no_denda, pm.id_peminjaman, e.id_eksemplar, v.jenis, v.hari,
       v.jumlah, v.status_bayar, v.tgl_bayar
FROM (
        SELECT 'DN-2610-0001' AS no_denda, 'PM-2610-0002' AS slip, 'EKS-00008' AS induk,
               'terlambat' AS jenis, 3 AS hari, 3000 AS jumlah, 'lunas' AS status_bayar, '2026-10-15' AS tgl_bayar
  UNION ALL SELECT 'DN-2610-0002', 'PM-2610-0004', 'EKS-00011',
               'terlambat', 5, 5000, 'belum lunas', NULL
  UNION ALL SELECT 'DN-2610-0003', 'PM-2610-0006', 'EKS-00013',
               'hilang', 0, 85000, 'belum lunas', NULL
) v
JOIN peminjaman pm ON pm.no_slip_peminjaman = v.slip
JOIN eksemplar e   ON e.no_induk_eksemplar  = v.induk;

-- ===== Jumlah baris per tabel (bukti untuk laporan) =====
SELECT 'anggota' AS tabel, COUNT(*) AS jumlah_baris FROM anggota
UNION ALL SELECT 'petugas',           COUNT(*) FROM petugas
UNION ALL SELECT 'judul',             COUNT(*) FROM judul
UNION ALL SELECT 'eksemplar',         COUNT(*) FROM eksemplar
UNION ALL SELECT 'peminjaman',        COUNT(*) FROM peminjaman
UNION ALL SELECT 'detail_peminjaman', COUNT(*) FROM detail_peminjaman
UNION ALL SELECT 'denda',             COUNT(*) FROM denda;

-- Jumlah tanggal peminjaman berbeda (harus >= 3)
SELECT COUNT(DISTINCT DATE(tgl_jam_peminjaman)) AS jumlah_tanggal_berbeda FROM peminjaman;
