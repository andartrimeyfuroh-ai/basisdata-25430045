-- p05_ddl_kopma_25430045.sql
-- Modul 5: DDL dan constraint, kasus Kopma (praktik terpandu).
-- Dapat dijalankan ulang dari basis data kosong.
-- Acuan: Lampiran C buku praktikum / kopma_skema_kanonik.sql dari dosen.
-- Bandingkan dengan berkas dosen; bagian pembelian dan detail_pembelian
-- disusun dari uraian Tabel 5.3 dan 5.4 dan perlu dicocokkan.

CREATE DATABASE IF NOT EXISTS kopma_045
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kopma_045;

-- Hapus dari anak ke induk agar skrip dapat diulang (langkah D.9).
DROP TABLE IF EXISTS detail_pembelian;
DROP TABLE IF EXISTS pembelian;
DROP TABLE IF EXISTS detail_penjualan;
DROP TABLE IF EXISTS penjualan;
DROP TABLE IF EXISTS pemasok;
DROP TABLE IF EXISTS barang;
DROP TABLE IF EXISTS anggota;
DROP TABLE IF EXISTS petugas;

-- ===== Tabel master =====

CREATE TABLE petugas (
  id_petugas    SMALLINT NOT NULL AUTO_INCREMENT,
  kode_petugas  CHAR(3) NOT NULL,                              -- mis. K03
  nama_petugas  VARCHAR(100) NOT NULL,
  peran_petugas ENUM('kasir','gudang','ketua') NOT NULL,
  PRIMARY KEY (id_petugas),
  UNIQUE KEY uq_petugas_kode (kode_petugas)
) ENGINE=InnoDB;

CREATE TABLE anggota (
  id_anggota          INT NOT NULL AUTO_INCREMENT,
  no_anggota          CHAR(6) NOT NULL,                        -- mis. A-0457
  nim_anggota         CHAR(10) NOT NULL,
  nama_anggota        VARCHAR(100) NOT NULL,
  prodi_anggota       VARCHAR(60) NOT NULL,
  no_hp_anggota       VARCHAR(15) NULL,                        -- data pribadi (UU PDP)
  status_anggota      ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',  -- AB-02
  tgl_daftar_anggota  DATE NOT NULL,
  PRIMARY KEY (id_anggota),
  UNIQUE KEY uq_anggota_no  (no_anggota),
  UNIQUE KEY uq_anggota_nim (nim_anggota)                      -- AB-05
) ENGINE=InnoDB;

CREATE TABLE barang (
  id_barang          INT NOT NULL AUTO_INCREMENT,
  kode_barang        VARCHAR(10) NOT NULL,                     -- mis. ATK-001
  nama_barang        VARCHAR(100) NOT NULL,
  kategori_barang    ENUM('ATK','makanan','minuman') NOT NULL,
  harga_jual_barang  DECIMAL(12,2) NOT NULL,
  stok_barang        INT NOT NULL DEFAULT 0,
  stok_min_barang    INT NOT NULL DEFAULT 5,                   -- AB-06
  PRIMARY KEY (id_barang),
  UNIQUE KEY uq_barang_kode (kode_barang),
  CONSTRAINT ck_barang_stok  CHECK (stok_barang >= 0),         -- AB-03
  CONSTRAINT ck_barang_harga CHECK (harga_jual_barang >= 0)
) ENGINE=InnoDB;

CREATE TABLE pemasok (
  id_pemasok       INT NOT NULL AUTO_INCREMENT,
  nama_pemasok     VARCHAR(100) NOT NULL,
  telepon_pemasok  VARCHAR(15) NULL,
  alamat_pemasok   VARCHAR(200) NULL,
  PRIMARY KEY (id_pemasok)
) ENGINE=InnoDB;

-- ===== Transaksi penjualan =====

CREATE TABLE penjualan (
  id_penjualan       INT NOT NULL AUTO_INCREMENT,
  no_nota_penjualan  CHAR(12) NOT NULL,                        -- PJ-2609-0142, AB-01
  tgl_penjualan      DATETIME NOT NULL,
  id_petugas         SMALLINT NOT NULL,
  id_anggota         INT NULL,                                 -- NULL = pembeli umum, AB-02
  bayar_penjualan    DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id_penjualan),
  UNIQUE KEY uq_penjualan_nota (no_nota_penjualan),
  CONSTRAINT fk_penjualan_petugas FOREIGN KEY (id_petugas) REFERENCES petugas (id_petugas),
  CONSTRAINT fk_penjualan_anggota FOREIGN KEY (id_anggota) REFERENCES anggota (id_anggota)
) ENGINE=InnoDB;

CREATE TABLE detail_penjualan (
  id_penjualan                   INT NOT NULL,
  id_barang                      INT NOT NULL,
  qty_detail_penjualan           SMALLINT NOT NULL,
  harga_satuan_detail_penjualan  DECIMAL(12,2) NOT NULL,       -- harga saat transaksi, AB-04
  PRIMARY KEY (id_penjualan, id_barang),
  CONSTRAINT fk_detail_penjualan FOREIGN KEY (id_penjualan) REFERENCES penjualan (id_penjualan) ON DELETE CASCADE,
  CONSTRAINT fk_detail_barang    FOREIGN KEY (id_barang)    REFERENCES barang (id_barang),
  CONSTRAINT ck_detail_qty       CHECK (qty_detail_penjualan > 0)
) ENGINE=InnoDB;

-- ===== Transaksi pembelian =====
-- Disusun dari uraian Tabel 5.3 dan 5.4; cocokkan dengan berkas dosen.

CREATE TABLE pembelian (
  id_pembelian         INT NOT NULL AUTO_INCREMENT,
  no_faktur_pembelian  VARCHAR(20) NOT NULL,                   -- dari pemasok, tidak unik
  tgl_pembelian        DATE NOT NULL,
  id_pemasok           INT NOT NULL,
  id_petugas           SMALLINT NOT NULL,
  status_pembelian     ENUM('dipesan','diterima') NOT NULL DEFAULT 'dipesan',  -- AB-06
  PRIMARY KEY (id_pembelian),
  CONSTRAINT fk_pembelian_pemasok FOREIGN KEY (id_pemasok) REFERENCES pemasok (id_pemasok),
  CONSTRAINT fk_pembelian_petugas FOREIGN KEY (id_petugas) REFERENCES petugas (id_petugas)
) ENGINE=InnoDB;

CREATE TABLE detail_pembelian (
  id_pembelian                  INT NOT NULL,
  id_barang                     INT NOT NULL,
  qty_detail_pembelian          SMALLINT NOT NULL,
  harga_beli_detail_pembelian   DECIMAL(12,2) NOT NULL,        -- harga modal per unit
  PRIMARY KEY (id_pembelian, id_barang),
  CONSTRAINT fk_detail_pembelian        FOREIGN KEY (id_pembelian) REFERENCES pembelian (id_pembelian) ON DELETE CASCADE,
  CONSTRAINT fk_detail_pembelian_barang FOREIGN KEY (id_barang)    REFERENCES barang (id_barang),
  CONSTRAINT ck_detail_pembelian_qty    CHECK (qty_detail_pembelian > 0),
  CONSTRAINT ck_detail_pembelian_harga  CHECK (harga_beli_detail_pembelian >= 0)
) ENGINE=InnoDB;

-- ===== Langkah D.6: mengubah struktur tanpa membuat ulang tabel =====
-- Letakkan di bawah CREATE TABLE barang agar skrip tetap dapat diulang
-- (DROP TABLE di atas selalu mengosongkan struktur sebelumnya).
ALTER TABLE barang
  ADD COLUMN tgl_kedaluwarsa_barang DATE NULL AFTER stok_min_barang;
