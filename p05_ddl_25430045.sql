-- p05_ddl_25430045.sql
-- Milestone Proyek 5: DDL Perpustakaan Kampus Pustaka Sejahtera (fiktif)
-- NIM 25430045 | basis data perpus_045 | P = 1
-- Dasar: p02 (AB-01..AB-10), p03 (ERD), p04 (skema 3NF, bagian 9).
-- Dapat dijalankan ulang dari basis data kosong (DROP anak -> induk di awal).
--
-- Aturan bisnis yang TIDAK dapat dijaga struktur tabel (melibatkan banyak
-- baris atau tabel lain) ditandai "-> Modul 14" dan diselesaikan dengan transaksi:
--   AB-02  maksimal 3 eksemplar per slip (jumlah baris per transaksi)
--   AB-03  hanya anggota aktif boleh meminjam (lintas tabel, saat INSERT peminjaman)
--   AB-05  eksemplar hanya boleh dipinjam bila status 'tersedia' dan tidak ada
--          baris detail lain yang belum kembali (lintas baris)
--   AB-06  jatuh tempo = tanggal pinjam + 7 hari (nilai disimpan; lama pinjam
--          dapat berubah, sehingga CHECK hanya memastikan jatuh tempo setelah pinjam)
--   AB-07  anggota dengan denda belum lunas tidak boleh meminjam (lintas tabel)

CREATE DATABASE IF NOT EXISTS perpus_045
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE perpus_045;

-- Urutan hapus: anak ke induk
DROP TABLE IF EXISTS denda;
DROP TABLE IF EXISTS detail_peminjaman;
DROP TABLE IF EXISTS peminjaman;
DROP TABLE IF EXISTS eksemplar;
DROP TABLE IF EXISTS judul;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS anggota;

-- ===== Tabel master =====

CREATE TABLE anggota (
  id_anggota             INT NOT NULL AUTO_INCREMENT,
  no_anggota             CHAR(6) NOT NULL,                          -- M-0123
  nim_nidn_anggota       VARCHAR(10) NOT NULL,                      -- 8-10 digit
  nama_anggota           VARCHAR(100) NOT NULL,
  prodi_anggota          VARCHAR(60) NOT NULL,
  no_hp_anggota          VARCHAR(15) NULL,                          -- data pribadi (UU PDP)
  tgl_daftar_anggota     DATE NOT NULL,
  status_aktif_anggota   ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',  -- AB-03
  PRIMARY KEY (id_anggota),
  UNIQUE KEY uq_anggota_no  (no_anggota),                           -- AB-08
  UNIQUE KEY uq_anggota_nim (nim_nidn_anggota),                     -- AB-08
  CONSTRAINT ck_anggota_no  CHECK (no_anggota REGEXP '^M-[0-9]{4}$'),
  CONSTRAINT ck_anggota_nim CHECK (nim_nidn_anggota REGEXP '^[0-9]{8,10}$'),
  CONSTRAINT ck_anggota_hp  CHECK (no_hp_anggota IS NULL
                                   OR no_hp_anggota REGEXP '^08[0-9]{8,11}$')  -- 10-13 digit
) ENGINE=InnoDB;

CREATE TABLE petugas (
  id_petugas     SMALLINT NOT NULL AUTO_INCREMENT,
  kode_petugas   CHAR(5) NOT NULL,                                  -- PT-02
  nama_petugas   VARCHAR(100) NOT NULL,
  peran_petugas  ENUM('pustakawan','koleksi','kepala') NOT NULL,
  PRIMARY KEY (id_petugas),
  UNIQUE KEY uq_petugas_kode (kode_petugas),
  CONSTRAINT ck_petugas_kode CHECK (kode_petugas REGEXP '^PT-[0-9]{2}$')
) ENGINE=InnoDB;

CREATE TABLE judul (
  id_judul            INT NOT NULL AUTO_INCREMENT,
  kode_judul          VARCHAR(10) NOT NULL,                         -- J-0045
  isbn_judul          CHAR(13) NULL,                                -- boleh kosong
  judul_buku          VARCHAR(200) NOT NULL,
  pengarang_judul     VARCHAR(100) NOT NULL,
  penerbit_judul      VARCHAR(100) NULL,
  tahun_terbit_judul  SMALLINT NOT NULL,
  kategori_judul      VARCHAR(50) NOT NULL,
  PRIMARY KEY (id_judul),
  UNIQUE KEY uq_judul_kode (kode_judul),
  UNIQUE KEY uq_judul_isbn (isbn_judul),                            -- mencegah judul ganda (isu kualitas 4); NULL boleh berulang
  CONSTRAINT ck_judul_isbn  CHECK (isbn_judul IS NULL OR isbn_judul REGEXP '^[0-9]{13}$'),
  CONSTRAINT ck_judul_tahun CHECK (tahun_terbit_judul BETWEEN 1900 AND 2100)
) ENGINE=InnoDB;

CREATE TABLE eksemplar (
  id_eksemplar         INT NOT NULL AUTO_INCREMENT,
  no_induk_eksemplar   CHAR(9) NOT NULL,                            -- EKS-00451
  id_judul             INT NOT NULL,                                -- AB-09: tepat satu judul
  kondisi_eksemplar    ENUM('baik','rusak ringan','rusak berat') NOT NULL DEFAULT 'baik',
  status_eksemplar     ENUM('tersedia','dipinjam','rusak','hilang') NOT NULL DEFAULT 'tersedia',  -- AB-05
  PRIMARY KEY (id_eksemplar),
  UNIQUE KEY uq_eksemplar_induk (no_induk_eksemplar),               -- AB-09
  CONSTRAINT ck_eksemplar_induk CHECK (no_induk_eksemplar REGEXP '^EKS-[0-9]{5}$'),
  CONSTRAINT fk_eksemplar_judul FOREIGN KEY (id_judul) REFERENCES judul (id_judul)
) ENGINE=InnoDB;

-- ===== Transaksi peminjaman =====

CREATE TABLE peminjaman (
  id_peminjaman        INT NOT NULL AUTO_INCREMENT,
  no_slip_peminjaman   CHAR(12) NOT NULL,                           -- PM-2610-0021, AB-01
  tgl_jam_peminjaman   DATETIME NOT NULL,                           -- tidak di masa depan -> Modul 14 (CHECK tidak boleh memakai NOW())
  tgl_jatuh_tempo      DATE NOT NULL,                               -- AB-06 (dipindah dari detail, temuan 2NF di p04)
  id_anggota           INT NOT NULL,                                -- AB-03 -> Modul 14
  id_petugas           SMALLINT NOT NULL,
  PRIMARY KEY (id_peminjaman),
  UNIQUE KEY uq_peminjaman_slip (no_slip_peminjaman),               -- AB-01
  CONSTRAINT ck_peminjaman_slip   CHECK (no_slip_peminjaman REGEXP '^PM-[0-9]{4}-[0-9]{4}$'),
  CONSTRAINT ck_peminjaman_tempo  CHECK (tgl_jatuh_tempo > DATE(tgl_jam_peminjaman)),  -- AB-06
  CONSTRAINT fk_peminjaman_anggota FOREIGN KEY (id_anggota) REFERENCES anggota (id_anggota),
  CONSTRAINT fk_peminjaman_petugas FOREIGN KEY (id_petugas) REFERENCES petugas (id_petugas)
) ENGINE=InnoDB;

CREATE TABLE detail_peminjaman (
  id_peminjaman       INT NOT NULL,
  id_eksemplar        INT NOT NULL,
  tarif_denda_detail  DECIMAL(12,2) NOT NULL,                       -- tarif saat transaksi, AB-04
  tgl_kembali_detail  DATE NULL,                                    -- NULL = belum kembali
  PRIMARY KEY (id_peminjaman, id_eksemplar),                        -- satu eksemplar satu kali per slip (AB-01, AB-05)
  CONSTRAINT ck_detail_tarif CHECK (tarif_denda_detail >= 0),       -- AB-04
  CONSTRAINT fk_detail_peminjaman FOREIGN KEY (id_peminjaman) REFERENCES peminjaman (id_peminjaman) ON DELETE CASCADE,
  CONSTRAINT fk_detail_eksemplar  FOREIGN KEY (id_eksemplar)  REFERENCES eksemplar (id_eksemplar)
) ENGINE=InnoDB;
-- AB-02 (maks. 3 baris per id_peminjaman) dan AB-05 (satu eksemplar tidak dipinjam
-- dua kali bersamaan) tidak dapat dijaga CHECK -> Modul 14.

-- ===== Denda =====

CREATE TABLE denda (
  id_denda               INT NOT NULL AUTO_INCREMENT,
  no_denda               CHAR(12) NOT NULL,                         -- DN-2610-0007
  id_peminjaman          INT NOT NULL,
  id_eksemplar           INT NOT NULL,
  jenis_denda            ENUM('terlambat','hilang','rusak berat') NOT NULL,  -- AB-10
  hari_terlambat_denda   SMALLINT NOT NULL DEFAULT 0,
  jumlah_denda           DECIMAL(12,2) NOT NULL,
  status_bayar_denda     ENUM('belum lunas','lunas') NOT NULL DEFAULT 'belum lunas',  -- AB-07
  tgl_bayar_denda        DATE NULL,
  PRIMARY KEY (id_denda),
  UNIQUE KEY uq_denda_no (no_denda),
  CONSTRAINT ck_denda_no     CHECK (no_denda REGEXP '^DN-[0-9]{4}-[0-9]{4}$'),
  CONSTRAINT ck_denda_hari   CHECK (hari_terlambat_denda >= 0),
  CONSTRAINT ck_denda_jumlah CHECK (jumlah_denda >= 0),             -- AB-04, AB-10
  CONSTRAINT ck_denda_terlambat CHECK (jenis_denda <> 'terlambat' OR hari_terlambat_denda > 0),
  CONSTRAINT ck_denda_bayar  CHECK (                                -- isu kualitas 7: status dan tanggal bayar harus sejalan
        (status_bayar_denda = 'lunas'       AND tgl_bayar_denda IS NOT NULL)
     OR (status_bayar_denda = 'belum lunas' AND tgl_bayar_denda IS NULL)),
  CONSTRAINT fk_denda_detail FOREIGN KEY (id_peminjaman, id_eksemplar)
        REFERENCES detail_peminjaman (id_peminjaman, id_eksemplar)
) ENGINE=InnoDB;
