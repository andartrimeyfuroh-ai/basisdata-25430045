-- p05_uji_constraint_25430045.sql
-- Bukti constraint proyek perpustakaan (perpus_045), Milestone 5.
-- Jalankan di klien mysql, perintah per perintah, agar tiap galat terlihat.
USE perpus_045;

-- ===== Data induk (harus berhasil) =====
INSERT INTO anggota (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota, status_aktif_anggota)
VALUES ('M-0123','25430011','Budi Santoso','Ilmu Komputer','081234567890','2026-09-01','aktif'),
       ('M-0124','25430012','Citra Lestari','Ilmu Komputer',NULL,'2026-09-02','nonaktif');

INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas)
VALUES ('PT-01','Rahmat','kepala'), ('PT-02','Sari','pustakawan');

INSERT INTO judul (kode_judul, isbn_judul, judul_buku, pengarang_judul, penerbit_judul, tahun_terbit_judul, kategori_judul)
VALUES ('J-0045','9786020000011','Basis Data Dasar','A. Rahman','Penerbit Kampus',2022,'Komputer'),
       ('J-0046',NULL,'Pemrograman Python','B. Wijaya','Penerbit Kampus',2023,'Komputer');

INSERT INTO eksemplar (no_induk_eksemplar, id_judul)
VALUES ('EKS-00451',1), ('EKS-00452',1), ('EKS-00812',2), ('EKS-00813',2);

INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
VALUES ('PM-2610-0021','2026-10-07 13:20:00','2026-10-14',1,2);

INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail)
VALUES (1,1,1000), (1,3,1000);

-- ===== Perintah yang HARUS ditolak =====

-- 1. Petugas tidak ada -> ERROR 1452 (fk_peminjaman_petugas)
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
VALUES ('PM-2610-0022','2026-10-08 09:00:00','2026-10-15',1,99);

-- 2. NIM ganda -> ERROR 1062 (uq_anggota_nim), AB-08
INSERT INTO anggota (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('M-0125','25430011','Orang Lain','Ilmu Komputer','2026-09-03');

-- 3. Format NIM salah -> ERROR 4025 (ck_anggota_nim), AB-08
INSERT INTO anggota (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, tgl_daftar_anggota)
VALUES ('M-0126','ABC123','Format Salah','Ilmu Komputer','2026-09-03');

-- 4. No induk eksemplar ganda -> ERROR 1062 (uq_eksemplar_induk), AB-09
INSERT INTO eksemplar (no_induk_eksemplar, id_judul) VALUES ('EKS-00451',2);

-- 5. Eksemplar tanpa judul yang ada -> ERROR 1452 (fk_eksemplar_judul), AB-09
INSERT INTO eksemplar (no_induk_eksemplar, id_judul) VALUES ('EKS-00900',99);

-- 6. Tarif denda negatif -> ERROR 4025 (ck_detail_tarif), AB-04
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail) VALUES (1,2,-500);

-- 7. Eksemplar yang sama dua kali pada satu slip -> ERROR 1062 (PRIMARY), AB-01/AB-05
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail) VALUES (1,1,1000);

-- 8. Jatuh tempo sebelum tanggal pinjam -> ERROR 4025 (ck_peminjaman_tempo), AB-06
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
VALUES ('PM-2610-0023','2026-10-08 09:00:00','2026-10-01',1,2);

-- 9. Status anggota di luar pilihan ENUM -> ERROR 1265 (mode ketat)
UPDATE anggota SET status_aktif_anggota = 'cuti' WHERE id_anggota = 1;

-- 10. Denda berstatus lunas tanpa tanggal bayar -> ERROR 4025 (ck_denda_bayar)
INSERT INTO denda (no_denda, id_peminjaman, id_eksemplar, jenis_denda, hari_terlambat_denda, jumlah_denda, status_bayar_denda)
VALUES ('DN-2610-0007',1,1,'terlambat',2,2000,'lunas');

-- 11. Menghapus judul yang masih punya eksemplar -> ERROR 1451 (fk_eksemplar_judul)
DELETE FROM judul WHERE id_judul = 1;

-- ===== Bukti bahwa aturan lintas baris/tabel BELUM terjaga struktur (-> Modul 14) =====
-- Perintah di bawah ini BERHASIL, padahal melanggar AB-02 dan AB-03.
-- Tambahkan eksemplar ke-3 dan ke-4 pada slip yang sama: slip memuat 4 eksemplar (batas 3).
INSERT INTO detail_peminjaman (id_peminjaman, id_eksemplar, tarif_denda_detail) VALUES (1,2,1000), (1,4,1000);
-- Peminjaman atas nama anggota nonaktif (id 2) diterima server.
INSERT INTO peminjaman (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo, id_anggota, id_petugas)
VALUES ('PM-2610-0024','2026-10-09 10:00:00','2026-10-16',2,2);
SELECT id_peminjaman, COUNT(*) AS jumlah_eksemplar FROM detail_peminjaman GROUP BY id_peminjaman;
