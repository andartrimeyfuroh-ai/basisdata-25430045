-- p06_uji_25430045.sql
-- Milestone Proyek 6: skenario uji perpustakaan (perpus_045), UJ-01 .. UJ-14.
-- Dijalankan SETELAH p05_ddl_25430045.sql dan p06_data_25430045.sql.
-- Jalankan satu per satu di klien mysql (dev_045) agar hasil dan galat tiap
-- skenario dapat ditangkap layar. Seluruh skenario diterima (UJ-01..UJ-03, UJ-13,
-- UJ-14) berada di dalam transaksi yang di-ROLLBACK di akhir, sehingga data
-- dasar tidak berubah.
USE perpus_045;

START TRANSACTION;

-- UJ-01 (positif) Slip baru, anggota aktif, 1 eksemplar tersedia -> diterima (AB-01, AB-06)
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0011', '2026-10-20 09:00:00', '2026-10-27', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-01' WHERE a.no_anggota = 'M-0003';
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, 1000
FROM peminjaman pm JOIN eksemplar e ON e.no_induk_eksemplar = 'EKS-00009'
WHERE pm.no_slip_peminjaman = 'PM-2610-0011';
SELECT pm.no_slip_peminjaman, COUNT(*) AS jumlah_eksemplar
FROM peminjaman pm JOIN detail_peminjaman d ON d.id_peminjaman = pm.id_peminjaman
WHERE pm.no_slip_peminjaman = 'PM-2610-0011' GROUP BY pm.no_slip_peminjaman;

-- UJ-02 (positif) Pengembalian: isi tanggal kembali -> diterima (AB-06)
UPDATE detail_peminjaman d
JOIN peminjaman pm ON pm.id_peminjaman = d.id_peminjaman
JOIN eksemplar e   ON e.id_eksemplar   = d.id_eksemplar
SET d.tgl_kembali_detail = '2026-10-22'
WHERE pm.no_slip_peminjaman = 'PM-2610-0010' AND e.no_induk_eksemplar = 'EKS-00014';
SELECT tgl_kembali_detail FROM detail_peminjaman d
JOIN peminjaman pm ON pm.id_peminjaman = d.id_peminjaman
WHERE pm.no_slip_peminjaman = 'PM-2610-0010';

-- UJ-03 (positif) Tiga eksemplar dalam satu slip (batas AB-02, P + 2 = 3) -> diterima
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0012', '2026-10-20 10:00:00', '2026-10-27', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-02' WHERE a.no_anggota = 'M-0005';
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, 1000
FROM peminjaman pm JOIN eksemplar e ON e.no_induk_eksemplar IN ('EKS-00002','EKS-00004','EKS-00010')
WHERE pm.no_slip_peminjaman = 'PM-2610-0012';
SELECT COUNT(*) AS jumlah_eksemplar_slip_0012 FROM detail_peminjaman d
JOIN peminjaman pm ON pm.id_peminjaman = d.id_peminjaman WHERE pm.no_slip_peminjaman = 'PM-2610-0012';

-- UJ-04 (negatif) No slip yang sudah ada -> ditolak, ERROR 1062 uq_peminjaman_slip (AB-01)
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0001', '2026-10-20 11:00:00', '2026-10-27', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-01' WHERE a.no_anggota = 'M-0002';

-- UJ-05 (negatif) Format NIM salah (7 digit) -> ditolak, ERROR 4025 ck_anggota_nim (AB-08)
INSERT INTO anggota (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('M-0008', '2543004', 'Uji Format', 'Ilmu Komputer', '2026-10-20');

-- UJ-06 (negatif) NIM ganda -> ditolak, ERROR 1062 uq_anggota_nim (AB-08)
INSERT INTO anggota (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('M-0008', '25430011', 'NIM Kembar', 'Ilmu Komputer', '2026-10-20');

-- UJ-07 (negatif) Jatuh tempo sama dengan tanggal pinjam -> ditolak, ERROR 4025 ck_peminjaman_tempo (AB-06)
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0013', '2026-10-20 12:00:00', '2026-10-20', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-01' WHERE a.no_anggota = 'M-0002';

-- UJ-08 (negatif) Tarif denda negatif -> ditolak, ERROR 4025 ck_detail_tarif (AB-04)
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, -1000
FROM peminjaman pm JOIN eksemplar e ON e.no_induk_eksemplar = 'EKS-00009'
WHERE pm.no_slip_peminjaman = 'PM-2610-0003';

-- UJ-09 (negatif) Eksemplar yang sama dua kali dalam satu slip -> ditolak, ERROR 1062 PRIMARY (AB-01, AB-05)
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, 1000
FROM peminjaman pm JOIN eksemplar e ON e.no_induk_eksemplar = 'EKS-00001'
WHERE pm.no_slip_peminjaman = 'PM-2610-0001';

-- UJ-10 (negatif) Hapus judul yang masih punya eksemplar -> ditolak, ERROR 1451 fk_eksemplar_judul (AB-09)
DELETE FROM judul WHERE kode_judul = 'J-0001';

-- UJ-11 (negatif) Denda lunas tanpa tanggal bayar -> ditolak, ERROR 4025 ck_denda_bayar (AB-07)
UPDATE denda SET status_bayar_denda = 'lunas', tgl_bayar_denda = NULL WHERE no_denda = 'DN-2610-0002';

-- UJ-12 (negatif) UPDATE tanpa WHERE di mode aman -> ditolak, ERROR 1175 (kebijakan lab)
SET sql_safe_updates = 1;
UPDATE detail_peminjaman SET tarif_denda_detail = 2000;
SET sql_safe_updates = 0;

-- UJ-13 (GAGAL, utang desain) Empat eksemplar dalam satu slip.
--   Harapan  : ditolak (AB-02, maksimal 3 eksemplar per slip).
--   Kenyataan: DITERIMA, karena CHECK hanya melihat satu baris dan tidak dapat
--              menghitung baris lain pada slip yang sama. -> diselesaikan di Modul 14.
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0014', '2026-10-20 13:00:00', '2026-10-27', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-01' WHERE a.no_anggota = 'M-0002';
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
SELECT pm.id_peminjaman, e.id_eksemplar, 1000
FROM peminjaman pm JOIN eksemplar e ON e.no_induk_eksemplar IN ('EKS-00002','EKS-00004','EKS-00010','EKS-00012')
WHERE pm.no_slip_peminjaman = 'PM-2610-0014';
SELECT COUNT(*) AS jumlah_eksemplar_slip_0014 FROM detail_peminjaman d
JOIN peminjaman pm ON pm.id_peminjaman = d.id_peminjaman WHERE pm.no_slip_peminjaman = 'PM-2610-0014';

-- UJ-14 (GAGAL, utang desain) Anggota dengan denda belum lunas meminjam lagi.
--   Harapan  : ditolak (AB-07). Kenyataan: DITERIMA (aturan lintas tabel) -> Modul 14.
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
SELECT 'PM-2610-0015', '2026-10-20 14:00:00', '2026-10-27', a.id_anggota, p.id_petugas
FROM anggota a JOIN petugas p ON p.kode_petugas = 'PT-01' WHERE a.no_anggota = 'M-0004';
SELECT no_slip_peminjaman FROM peminjaman WHERE no_slip_peminjaman = 'PM-2610-0015';

ROLLBACK;

-- Data dasar kembali seperti semula: 10 slip dan 17 baris detail.
SELECT (SELECT COUNT(*) FROM peminjaman) AS slip, (SELECT COUNT(*) FROM detail_peminjaman) AS detail;
