# Normalisasi Kopma - Koperasi Mahasiswa Sejahtera

Nama: Andar Tri Mey Furoh · NIM: 25430045 · Praktikum Basis Data · Pertemuan 4 (studi kasus Kopma)

Dasar: `p02_kebutuhan_data_kopma_25430045.md` (aturan bisnis AB-01 sampai AB-06) dan `p03_erd_kopma_25430045.md`.

---

## 1. Dokumen sumber dan UNF

Titik awal adalah nota penjualan Kopma. Satu nota memuat grup berulang barang, sehingga relasinya belum berbentuk normal (UNF).

```
NOTA_UNF (no_nota_penjualan, tgl_penjualan, kode_petugas, nama_petugas,
          no_anggota, nama_anggota,
          { kode_barang, nama_barang, qty_detail_penjualan,
            harga_satuan_detail_penjualan, subtotal_detail_penjualan },
          jumlah_penjualan, diskon_penjualan, total_penjualan)
```

Tanda `{ ... }` adalah grup berulang: satu nota berisi banyak barang.

Isian **Bayar** pada nota (p02 bagian 3) disimpan sebagai `bayar_penjualan`. Atribut ini tidak ada di UNF buku, tetapi ditentukan oleh nomor nota (FD1') dan masuk ke relasi `penjualan` pada tahap 3NF.

## 2. Tahap 1NF

Grup berulang dihilangkan: satu baris untuk setiap barang pada setiap nota. Kunci primer menjadi komposit (`no_nota_penjualan`, `kode_barang`).

```
NOTA_1NF (no_nota_penjualan, kode_barang, tgl_penjualan, kode_petugas,
          nama_petugas, no_anggota, nama_anggota, nama_barang,
          qty_detail_penjualan, harga_satuan_detail_penjualan,
          subtotal_detail_penjualan, jumlah_penjualan, diskon_penjualan,
          total_penjualan)
```

Pemeriksaan 1NF: semua sel atomik dan tidak ada kolom berulang seperti `barang1`, `barang2`. Namun data nota (tanggal, petugas, anggota) kini tertulis berulang di setiap baris barang, dan inilah sumber anomali.

## 3. Dependensi fungsional

FD diturunkan dari aturan bisnis, bukan dari isi contoh data.

| FD | Dependensi | Dasar |
|---|---|---|
| FD1 | no_nota_penjualan → tgl_penjualan, kode_petugas, no_anggota | AB-01: nomor nota unik; satu nota punya satu tanggal, satu kasir, satu anggota (opsional) |
| FD1' | no_nota_penjualan → bayar_penjualan | Isian Bayar pada nota: satu nota satu pembayaran |
| FD2 | kode_petugas → nama_petugas | Kode petugas unik |
| FD3 | no_anggota → nama_anggota | AB-05: nomor anggota unik |
| FD4 | kode_barang → nama_barang | Kode barang unik |
| FD5 | (no_nota_penjualan, kode_barang) → qty_detail_penjualan, harga_satuan_detail_penjualan | AB-04: harga pada nota disimpan per baris |
| FD6 | qty_detail_penjualan, harga_satuan_detail_penjualan → subtotal_detail_penjualan | Turunan (qty x harga) |
| FD7 | no_nota_penjualan → jumlah_penjualan, diskon_penjualan, total_penjualan | Turunan per nota; diskon mengikuti AB-02 |

### Titik Analisis 1

**Pertanyaan:** Mengapa FD5 menempatkan `harga_satuan_detail_penjualan` pada kunci (`no_nota_penjualan`, `kode_barang`), bukan pada `kode_barang` saja? Apa yang terjadi pada laporan omzet tahun lalu jika harga itu dipindah ke tabel barang?

**Jawaban:** Menurut AB-04, harga yang dipakai pada nota dapat berbeda dari harga barang saat ini. Barang yang sama bisa terjual dengan harga berbeda pada nota yang berbeda, jadi harga tidak ditentukan oleh `kode_barang` saja. Harga baru jelas setelah mengetahui nota dan barangnya sekaligus. Seandainya harga dipindah ke tabel barang, tabel itu hanya punya satu harga per barang, yaitu harga terbaru. Setiap kali harga naik, harga lama tertimpa, dan omzet tahun lalu yang dihitung ulang akan memakai harga sekarang. Contoh: pulpen terjual 100 buah tahun lalu dengan harga Rp3.500 (omzet Rp350.000), sedangkan harga sekarang Rp4.000, sehingga laporan lama menampilkan Rp400.000. Laporan historis menjadi salah. Inilah keluhan ketua Kopma: bingung membaca nota lama setelah harga naik.

## 4. Tahap 2NF

Kunci komposit adalah (`no_nota_penjualan`, `kode_barang`). Atribut yang hanya bergantung pada sebagian kunci dipisahkan:

- Bergantung pada `no_nota_penjualan` saja (FD1, FD1', FD7, dan turunannya `nama_petugas`, `nama_anggota`) menjadi relasi **PENJUALAN**.
- Bergantung pada `kode_barang` saja (FD4) menjadi relasi **BARANG**. Atribut daftar barang (kategori, harga jual, stok, batas minimum stok) ikut ke sini karena bergantung pada `kode_barang`.
- Sisanya, yang bergantung pada kedua bagian kunci (FD5, FD6), menjadi **DETAIL_PENJUALAN**.

```
PENJUALAN_2NF (no_nota_penjualan, tgl_penjualan, kode_petugas, nama_petugas,
               no_anggota, nama_anggota, bayar_penjualan,
               jumlah_penjualan, diskon_penjualan, total_penjualan)
BARANG_2NF (kode_barang, nama_barang, kategori_barang, harga_jual_barang,
            stok_barang, stok_min_barang)
DETAIL_PENJUALAN_2NF (no_nota_penjualan*, kode_barang*, qty_detail_penjualan,
                      harga_satuan_detail_penjualan, subtotal_detail_penjualan)
```

## 5. Tahap 3NF

Pada `PENJUALAN_2NF` ada dua rantai dependensi transitif:

- `no_nota_penjualan → kode_petugas → nama_petugas` (FD1, FD2)
- `no_nota_penjualan → no_anggota → nama_anggota` (FD1, FD3)

Petugas dan anggota dipisahkan menjadi relasi sendiri. Nilai turunan (bagian 6) tidak disimpan.

```
PENJUALAN (no_nota_penjualan, tgl_penjualan, kode_petugas*, no_anggota*, bayar_penjualan)
DETAIL_PENJUALAN (no_nota_penjualan*, kode_barang*, qty_detail_penjualan,
                  harga_satuan_detail_penjualan)
BARANG (kode_barang, nama_barang, kategori_barang, harga_jual_barang,
        stok_barang, stok_min_barang)
PETUGAS (kode_petugas, nama_petugas, peran_petugas)
ANGGOTA (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota,
         status_aktif_anggota, tgl_daftar_anggota)
-- garis bawah (kunci primer) = atribut pertama/komposit; * = kunci tamu
```

Karena `no_anggota` boleh kosong pada penjualan (AB-02: pembeli umum), kunci tamunya boleh NULL.

## 6. Keputusan nilai turunan

| Nilai | Rumus | Keputusan | Alasan |
|---|---|---|---|
| subtotal_detail_penjualan | qty x harga satuan | Tidak disimpan | Selalu dapat dihitung dari kolom lain pada baris yang sama |
| jumlah_penjualan | jumlah semua subtotal nota | Tidak disimpan | Dapat dihitung dari detail; menyimpannya bisa tidak cocok dengan baris detail |
| diskon_penjualan | 5% x jumlah bila anggota aktif (AB-02) | Tidak disimpan | Bergantung pada status anggota dan detail; nilai tersimpan bisa tidak konsisten bila salah satu berubah |
| total_penjualan | jumlah - diskon | Tidak disimpan | Turunan dari dua nilai di atas |

Dengan tidak menyimpannya di tabel operasional, ketiga nilai tidak mungkin tidak konsisten dengan datanya.

### Titik Analisis 2

**Pertanyaan:** Keputusan "total tidak disimpan" akan ditinjau ulang di Buku 2 Modul 2, ketika tabel arsip penjualan justru menyimpan total. Mengapa keputusan yang berbeda itu tetap konsisten?

**Jawaban:** Prinsipnya sama, yang berbeda adalah sifat datanya. Pada tabel operasional, sumber nilai (detail nota, harga, status anggota) masih bisa berubah dan tabel itu adalah sumber kebenarannya. Total yang disimpan akan menjadi salinan yang bisa ketinggalan, jadi lebih aman dihitung setiap kali dibutuhkan. Tabel arsip adalah potret historis yang tidak boleh berubah: setelah nota diarsipkan, total harus tetap sama walaupun harga, aturan diskon, atau status anggota kemudian berubah. Menghitung ulang dari data sumber justru bisa menghasilkan angka berbeda, sehingga total perlu disimpan sebagai potret. Alasannya selalu sama: simpan nilai hanya jika nilai itu tidak boleh berubah, dan hitung bila nilai itu mengikuti data yang masih hidup.

## 7. Pencocokan dengan skema kanonik (Tabel 4.2)

Hasil di atas dibandingkan dengan skema kanonik Kopma.

| Tabel | Kunci primer | Kunci unik | Kunci tamu | Perbedaan dengan hasil bagian 5 |
|---|---|---|---|---|
| petugas | id_petugas | kode_petugas | - | Kunci pengganti `id_petugas` ditambahkan; `kode_petugas` menjadi kunci unik |
| anggota | id_anggota | no_anggota, nim_anggota | - | Idem; `nim_anggota` ikut dibuat unik |
| barang | id_barang | kode_barang | - | Idem |
| pemasok | id_pemasok | - (ERD: kode_pemasok) | - | Dari proses pembelian (bukan nota penjualan) |
| penjualan | id_penjualan | no_nota_penjualan | id_petugas, id_anggota (boleh NULL) | `no_nota_penjualan` turun dari kunci primer menjadi kunci unik |
| detail_penjualan | (id_penjualan, id_barang) | - | id_penjualan, id_barang | Kunci komposit memakai kunci pengganti |
| pembelian | id_pembelian | no_faktur_pembelian (ERD) | id_pemasok | Lihat catatan bagian 11 |
| detail_pembelian | (id_pembelian, id_barang) | - | id_pembelian, id_barang | - |

Perbedaan utamanya sama dengan yang dijelaskan buku: kunci pengganti `id_*` menjadi kunci primer, sedangkan kode alami (nomor nota, kode barang, nomor anggota) menjadi kunci unik. Nama kolom mengikuti kamus data p02.

## 8. Pemeriksaan BCNF

Pertanyaan pemeriksa: adakah penentu yang bukan kunci kandidat? Pemeriksaan memakai kunci alami juga, bukan hanya kunci pengganti, karena kunci pengganti tidak menghapus dependensi fungsional.

| Tabel | Kunci kandidat | Penentu yang ada | Bukan kunci kandidat? | Hasil |
|---|---|---|---|---|
| petugas | id_petugas, kode_petugas | id_petugas, kode_petugas | Tidak ada | BCNF |
| anggota | id_anggota, no_anggota, nim_anggota | ketiganya | Tidak ada | BCNF |
| barang | id_barang, kode_barang | keduanya | Tidak ada | BCNF |
| pemasok | id_pemasok | id_pemasok | Tidak ada | BCNF |
| penjualan | id_penjualan, no_nota_penjualan | keduanya | Tidak ada | BCNF |
| detail_penjualan | (id_penjualan, id_barang) | kunci komposit | Tidak ada | BCNF |
| pembelian | id_pembelian, no_faktur_pembelian | keduanya | Tidak ada | BCNF |
| detail_pembelian | (id_pembelian, id_barang) | kunci komposit | Tidak ada | BCNF |

Tidak ada atribut bukan kunci yang menjadi penentu atribut lain, sehingga semua tabel memenuhi BCNF.

### Titik Analisis 3

**Pertanyaan:** Kolom `pemasok_brg` di spreadsheet lama tidak muncul di tabel barang. Di mana informasi "barang ini dipasok oleh siapa" kini disimpan? Apa keuntungannya dibanding menyimpan satu nama pemasok di tabel barang?

**Jawaban:** Informasinya disimpan melalui jalur `pemasok → pembelian → detail_pembelian → barang`: faktur pembelian mencatat pemasoknya (`pembelian.id_pemasok`) dan baris detail mencatat barangnya. Keuntungannya: (1) satu barang dapat dipasok beberapa pemasok dari waktu ke waktu, sedangkan satu kolom di tabel barang hanya muat satu nama; (2) riwayat siapa memasok apa dan kapan tetap tersimpan, bukan tertimpa; (3) nama dan kontak pemasok disimpan satu kali di tabel pemasok, sehingga ejaan yang berubah-ubah (keluhan ketua) tidak muncul dan anomali ubah hilang; (4) barang yang belum pernah dibeli tidak memaksa adanya pemasok.

## 9. Ringkasan tahapan UNF → 1NF → 2NF → 3NF

| Tahap | Relasi | Masalah yang dihilangkan | Hasil |
|---|---|---|---|
| UNF | NOTA_UNF | Grup berulang barang dalam satu nota | 1 relasi |
| 1NF | NOTA_1NF (kunci: no_nota_penjualan, kode_barang) | Grup berulang; data nota terulang di tiap baris | 1 relasi, 1 baris per barang per nota |
| 2NF | PENJUALAN_2NF, BARANG_2NF, DETAIL_PENJUALAN_2NF | Ketergantungan pada sebagian kunci (FD1, FD4) | 3 relasi |
| 3NF | PENJUALAN, DETAIL_PENJUALAN, BARANG, PETUGAS, ANGGOTA | Rantai transitif nota → petugas → nama dan nota → anggota → nama; nilai turunan dibuang | 5 relasi |
| BCNF | semua relasi | Penentu bukan kunci kandidat | Terpenuhi |

(Ditambah `pemasok`, `pembelian`, `detail_pembelian` dari proses pembelian, sehingga skema kanonik berjumlah 8 tabel.)

## 10. Latihan E

### E.1 Beberapa nomor telepon untuk setiap pemasok

Kebutuhan baru: satu pemasok dapat memiliki beberapa nomor telepon. Jika disimpan dalam satu kolom `telepon_pemasok` (misalnya `0812xxxx, 0813xxxx`), nilainya tidak atomik dan melanggar 1NF. Atribut itu harus dipisah ke relasi sendiri, satu baris per nomor:

```
PEMASOK (id_pemasok, kode_pemasok, nama_pemasok, alamat_pemasok)
TELEPON_PEMASOK (id_pemasok*, no_telepon_pemasok)
-- kunci primer TELEPON_PEMASOK: komposit (id_pemasok, no_telepon_pemasok)
-- id_pemasok merujuk ke PEMASOK
```

Kolom `telepon_pemasok` dihapus dari `pemasok`. Satu pemasok dapat memiliki nol atau banyak nomor (relasi 1 ke 0..N). Jika diterapkan ke proyek, ERD Kopma ikut berubah (satu entitas dan satu relasi baru).

### E.2 Pelanggaran 3NF jika nama_anggota disimpan di penjualan

Jika `nama_anggota` disimpan di tabel penjualan, muncul rantai `no_nota_penjualan → no_anggota → nama_anggota` (FD1 dan FD3), yaitu dependensi transitif yang melanggar 3NF. Ilustrasi data (tabel tidak normal, hanya untuk contoh; DDL sebenarnya baru dibuat pada Pertemuan 5):

| no_nota_penjualan | tgl_penjualan | no_anggota | nama_anggota |
|---|---|---|---|
| PJ-2609-0142 | 2026-09-15 | A-0457 | Rina Putri |
| PJ-2609-0155 | 2026-09-16 | A-0457 | Rina Putri |
| PJ-2609-0171 | 2026-09-18 | A-0457 | Rina Putri |

Anggota A-0457 mengubah namanya menjadi "Rina Putri Lestari". Kueri ubah yang hanya menyentuh satu nota memperlihatkan anomali ubah:

```sql
UPDATE penjualan_tidak_normal
SET nama_anggota = 'Rina Putri Lestari'
WHERE no_nota_penjualan = 'PJ-2609-0142';

SELECT no_anggota, nama_anggota
FROM penjualan_tidak_normal
WHERE no_anggota = 'A-0457';
```

Hasil kueri kedua memperlihatkan satu anggota dengan dua nama berbeda (tiga baris, satu bernama "Rina Putri Lestari" dan dua masih "Rina Putri"). Agar konsisten, ketiga baris harus diubah sekaligus; jika ada yang terlewat, data bertentangan. Pada skema 3NF nama hanya disimpan sekali di `anggota`, sehingga satu `UPDATE` cukup:

```sql
UPDATE anggota SET nama_anggota = 'Rina Putri Lestari' WHERE no_anggota = 'A-0457';
```

(Kueri di atas belum dijalankan; tabelnya dibuat setelah Pertemuan 5.)

## 11. Catatan konsistensi dengan Pertemuan 2 dan 3

1. **Petugas penerima pembelian.** ERD Kopma (p03) menambahkan relasi `petugas → pembelian` (`pembelian.id_petugas`, AB-11). Skema kanonik Tabel 4.2 hanya memiliki `id_pemasok` pada pembelian. Perbedaan ini sengaja dan sudah tercatat di p03 bagian 6.
2. **Kunci unik pemasok dan pembelian.** ERD memiliki `kode_pemasok` dan `no_faktur_pembelian` sebagai kunci unik, sedangkan Tabel 4.2 tidak mencantumkannya. Tidak ada pelanggaran normalisasi; keduanya hanya kunci kandidat tambahan.
3. **Atribut poin loyalitas.** ERD Kopma memuat `saldo_poin_anggota`, `poin_didapat_penjualan`, `poin_ditukar_penjualan`, dan `potongan_poin_penjualan` dari latihan Pertemuan 2. Atribut ini di luar Langkah D buku. Penempatannya mengikuti prinsip yang sama: saldo bergantung pada `no_anggota` (tabel anggota), sedangkan poin per transaksi bergantung pada `no_nota_penjualan` (tabel penjualan). Aturan bisnis yang mendasarinya (AB-07 sampai AB-10) belum tercantum di `p02_kebutuhan_data_kopma_25430045.md`, sehingga sebaiknya ditambahkan ke dokumen itu agar konsisten.
4. **Keputusan nilai turunan** `diskon_penjualan`, `total_penjualan`, dan `subtotal_detail_penjualan` yang ditunda ke Pertemuan 4 dijawab di bagian 6: tidak disimpan di tabel operasional.

Commit: `p04: normalisasi kopma`
