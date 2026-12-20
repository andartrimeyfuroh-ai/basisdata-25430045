# Normalisasi Proyek - Perpustakaan Kampus Pustaka Sejahtera (fiktif)

Nama: Andar Tri Mey Furoh · NIM: 25430045 · Praktikum Basis Data · Pertemuan 4 (Milestone Proyek 4)

Dasar: `p02_kebutuhan_data_25430045.md` (AB-01 sampai AB-10, P = 1) dan `p03_erd_25430045.md`.

---

## 1. Dokumen sumber

Titik awal adalah **slip peminjaman** (p02 bagian 3.1). Slip dipilih karena memuat grup berulang (baris eksemplar) dan data dari banyak entitas sekaligus (petugas, anggota, eksemplar, judul).

```
No. Slip   : PM-2610-0021
Tanggal    : 07-10-2026 13:20
Petugas    : PT-02 (Sari)
Anggota    : M-0123 (NIM 25430011, Budi, Ilmu Komputer)
No  No. Induk   Judul                  Jatuh Tempo
1   EKS-00451   Basis Data Dasar       14-10-2026
2   EKS-00812   Pemrograman Python     14-10-2026
Jumlah buku : 2    Tarif denda : Rp1.000 / hari / buku
```

Slip tidak memuat tanggal kembali dan denda, karena keduanya baru terjadi saat pengembalian (PB-03). `tgl_kembali_detail` tetap diikutkan sebagai atribut baris detail (kosong saat slip dicetak). Entitas `denda` dinormalisasi terpisah pada bagian 6.

## 2. UNF

```
SLIP_UNF (no_slip_peminjaman, tgl_jam_peminjaman, kode_petugas, nama_petugas,
          no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota,
          { no_induk_eksemplar, kode_judul, judul_buku, tgl_jatuh_tempo,
            tarif_denda_detail, tgl_kembali_detail },
          jumlah_buku_peminjaman)
```

`{ ... }` menandai grup berulang: satu slip berisi satu sampai tiga eksemplar (AB-01, AB-02).

## 3. Tahap 1NF

Grup berulang dibuka menjadi satu baris per eksemplar pada setiap slip. Kunci primer: komposit (`no_slip_peminjaman`, `no_induk_eksemplar`), sejalan dengan AB-05 (satu eksemplar tidak dipinjam dua kali bersamaan).

```
SLIP_1NF (no_slip_peminjaman, no_induk_eksemplar, tgl_jam_peminjaman,
          kode_petugas, nama_petugas, no_anggota, nim_nidn_anggota,
          nama_anggota, prodi_anggota, kode_judul, judul_buku,
          tgl_jatuh_tempo, tarif_denda_detail, tgl_kembali_detail,
          jumlah_buku_peminjaman)
```

Semua sel atomik. Namun data slip, petugas, anggota, dan judul kini terulang di setiap baris eksemplar.

## 4. Dependensi fungsional

FD diturunkan dari aturan bisnis dan dokumen sumber, bukan dari isi contoh data.

| FD | Dependensi | Dasar |
|---|---|---|
| FD1 | no_slip_peminjaman → tgl_jam_peminjaman, kode_petugas, no_anggota | AB-01 (no slip unik); slip 3.2: satu slip satu waktu, satu petugas pencatat, satu anggota |
| FD2 | kode_petugas → nama_petugas, peran_petugas | Kamus data no. 8-10 (kode petugas unik); tidak ada kode AB khusus |
| FD3 | no_anggota → nim_nidn_anggota, nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota, status_aktif_anggota | AB-08 |
| FD3' | nim_nidn_anggota → no_anggota | AB-08: NIM/NIDN unik (menjadikannya kunci kandidat) |
| FD4 | no_induk_eksemplar → kode_judul, kondisi_eksemplar, status_eksemplar | AB-09 (no induk unik, satu eksemplar satu judul); AB-05 (status) |
| FD5 | kode_judul → isbn_judul, judul_buku, pengarang_judul, penerbit_judul, tahun_terbit_judul, kategori_judul | AB-09; katalog (PB-05), kamus data no. 11-15 |
| FD6 | no_slip_peminjaman → tgl_jatuh_tempo | AB-06: jatuh tempo = tanggal peminjaman + 7 hari |
| FD7 | (no_slip_peminjaman, no_induk_eksemplar) → tarif_denda_detail, tgl_kembali_detail | AB-04 (tarif disimpan per baris); AB-05; PB-03 (tiap eksemplar dikembalikan sendiri) |
| FD8 | no_denda → no_slip_peminjaman, no_induk_eksemplar, jenis_denda, hari_terlambat_denda, jumlah_denda, status_bayar_denda, tgl_bayar_denda | AB-04, AB-07, AB-10; kamus data no. 24-28 |
| FD9 (turunan) | no_slip_peminjaman → jumlah_buku_peminjaman = jumlah baris detail | AB-01, AB-02 |
| FD10 (turunan) | hari_terlambat = tgl_kembali_detail - tgl_jatuh_tempo; denda terlambat = hari_terlambat x tarif_denda_detail | AB-06, AB-04 |

## 5. Tahap 2NF

Kunci komposit: (`no_slip_peminjaman`, `no_induk_eksemplar`). Ketergantungan sebagian dipisahkan:

- Bergantung pada `no_slip_peminjaman` saja (FD1, FD3, FD6, FD9 dan atribut turunannya `nama_petugas`, `nim_nidn_anggota`, `nama_anggota`, `prodi_anggota`) menjadi **PEMINJAMAN**.
- Bergantung pada `no_induk_eksemplar` saja (FD4 dan `judul_buku` lewat `kode_judul`) menjadi **EKSEMPLAR**.
- Bergantung pada kedua bagian kunci (FD7) menjadi **DETAIL_PEMINJAMAN**.

```
PEMINJAMAN_2NF (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo,
                kode_petugas, nama_petugas, no_anggota, nim_nidn_anggota,
                nama_anggota, prodi_anggota, jumlah_buku_peminjaman)
EKSEMPLAR_2NF (no_induk_eksemplar, kode_judul, judul_buku, kondisi_eksemplar,
               status_eksemplar)
DETAIL_PEMINJAMAN_2NF (no_slip_peminjaman*, no_induk_eksemplar*,
                       tarif_denda_detail, tgl_kembali_detail)
```

**Temuan penting pada tahap ini: `tgl_jatuh_tempo` pindah dari baris detail ke PEMINJAMAN.** Menurut AB-06, jatuh tempo dihitung dari tanggal peminjaman, sehingga semua eksemplar pada satu slip memiliki jatuh tempo yang sama (pada slip contoh, kedua buku jatuh tempo 14-10-2026). Itu berarti `tgl_jatuh_tempo` hanya bergantung pada `no_slip_peminjaman` (FD6), bukan pada kunci komposit penuh, yaitu ketergantungan sebagian yang melanggar 2NF. Pada ERD Pertemuan 3 atribut ini berada di `detail_peminjaman`, jadi ERD perlu diperbarui (bagian 10).

`tarif_denda_detail` tetap di detail karena AB-04 menyatakan tarif disimpan per baris detail (lihat catatan keputusan 2 di bagian 11).

## 6. Tahap 3NF

Pada `PEMINJAMAN_2NF` dan `EKSEMPLAR_2NF` ada rantai transitif:

- `no_slip_peminjaman → kode_petugas → nama_petugas` (FD1, FD2)
- `no_slip_peminjaman → no_anggota → nim_nidn_anggota, nama_anggota, prodi_anggota` (FD1, FD3)
- `no_induk_eksemplar → kode_judul → judul_buku` (FD4, FD5)

Petugas, anggota, dan judul dipisahkan menjadi relasi sendiri. `jumlah_buku_peminjaman` tidak disimpan (bagian 8).

Entitas **denda** (dari pengembalian, FD8) memiliki kunci `no_denda`, sedangkan atributnya hanya bergantung pada kunci itu, sehingga sudah 3NF tanpa pemecahan lebih lanjut.

```
ANGGOTA (no_anggota, nim_nidn_anggota, nama_anggota, prodi_anggota, no_hp_anggota,
         tgl_daftar_anggota, status_aktif_anggota)
PETUGAS (kode_petugas, nama_petugas, peran_petugas)
JUDUL (kode_judul, isbn_judul, judul_buku, pengarang_judul, penerbit_judul,
       tahun_terbit_judul, kategori_judul)
EKSEMPLAR (no_induk_eksemplar, kode_judul*, kondisi_eksemplar, status_eksemplar)
PEMINJAMAN (no_slip_peminjaman, tgl_jam_peminjaman, tgl_jatuh_tempo,
            kode_petugas*, no_anggota*)
DETAIL_PEMINJAMAN (no_slip_peminjaman*, no_induk_eksemplar*, tarif_denda_detail,
                   tgl_kembali_detail)
DENDA (no_denda, no_slip_peminjaman*, no_induk_eksemplar*, jenis_denda,
       hari_terlambat_denda, jumlah_denda, status_bayar_denda, tgl_bayar_denda)
-- * = kunci tamu; kunci primer = atribut pertama atau pasangan kunci komposit
```

## 7. Pemeriksaan BCNF

Pertanyaan pemeriksa: adakah penentu yang bukan kunci kandidat? Kunci alami ikut dihitung sebagai kunci kandidat.

| Tabel | Kunci kandidat | Penentu | Penentu bukan kunci? | Hasil |
|---|---|---|---|---|
| anggota | id_anggota, no_anggota, nim_nidn_anggota (AB-08) | ketiganya | Tidak ada | BCNF |
| petugas | id_petugas, kode_petugas | keduanya | Tidak ada | BCNF |
| judul | id_judul, kode_judul | keduanya | Tidak ada* | BCNF |
| eksemplar | id_eksemplar, no_induk_eksemplar (AB-09) | keduanya | Tidak ada | BCNF |
| peminjaman | id_peminjaman, no_slip_peminjaman (AB-01) | keduanya | Tidak ada | BCNF |
| detail_peminjaman | (id_peminjaman, id_eksemplar) | kunci komposit | Tidak ada | BCNF |
| denda | id_denda, no_denda | keduanya | Tidak ada | BCNF |

*`isbn_judul` pada praktiknya mengidentifikasi satu terbitan, tetapi tidak ada aturan bisnis yang menyatakan ISBN menentukan atribut lain, dan ISBN boleh kosong (kamus data no. 12), sehingga tidak diklaim sebagai penentu. Untuk mencegah judul ganda (isu kualitas no. 4 pada p02) disarankan membuat `isbn_judul` unik (boleh NULL) pada Pertemuan 5.

Pada `denda`, hanya `no_denda` (dan kunci penggantinya) yang diklaim sebagai penentu. Tidak ada FD lain yang diturunkan dari aturan bisnis.

## 8. Keputusan nilai turunan dan redundansi

| Nilai | Rumus / sumber | Keputusan | Alasan |
|---|---|---|---|
| jumlah_buku_peminjaman | jumlah baris detail per slip (FD9) | **Dihitung**, tidak disimpan | Selalu dapat dihitung dari detail; kolom tersimpan bisa tidak cocok bila baris detail berubah. Batas maksimal 3 (AB-02) dijaga oleh aturan/pemeriksaan program, bukan oleh kolom |
| tgl_jatuh_tempo | tanggal pinjam + 7 hari (AB-06) | **Disimpan** (di peminjaman) | Walau dapat dihitung, p02 bagian 3.2 menyatakan disimpan karena lama pinjam bisa berubah; menghitung ulang dengan aturan baru akan menggeser jatuh tempo transaksi lama |
| tarif_denda_detail | tarif saat transaksi (AB-04) | **Disimpan** per baris | Tarif bukan turunan dari kolom lain; menyimpannya menjaga denda lama tidak berubah saat tarif naik (keluhan kepala perpustakaan) |
| hari_terlambat_denda | tgl_kembali_detail - tgl_jatuh_tempo (FD10) | **Disimpan** sebagai potret saat pengembalian | Catatan denda dibuat bersamaan dengan pengembalian dan tidak diubah, kecuali status bayarnya. Nilai ini adalah redundansi terkendali; kepastian konsistensinya dijaga saat implementasi (transaksi pada Pertemuan 14) |
| jumlah_denda | hari x tarif (terlambat) atau harga pengganti (AB-10) | **Disimpan** | Denda hilang/rusak (AB-10) tidak dapat dihitung dari kolom lain karena harga pengganti tidak ada di skema; denda juga berfungsi sebagai catatan tagihan yang harus tetap sama sampai dibayar; KI-04 langsung membaca tabel denda |
| status_eksemplar | keadaan terkini eksemplar | **Disimpan** | Status Rusak dan Hilang tidak dapat diturunkan dari data lain, dan AB-05 memakainya untuk validasi cepat. Sebagian nilai (Dipinjam) sejalan dengan baris detail yang `tgl_kembali_detail`-nya kosong; keduanya harus diubah dalam satu transaksi |

## 9. Skema relasional akhir (3NF, bentuk fisik)

Seperti pada Kopma, kunci pengganti `id_*` menjadi kunci primer dan kode alami menjadi kunci unik.

| Tabel | Kunci primer | Kunci unik | Kunci tamu | Atribut lain |
|---|---|---|---|---|
| anggota | id_anggota | no_anggota, nim_nidn_anggota | - | nama_anggota, prodi_anggota, no_hp_anggota, tgl_daftar_anggota, status_aktif_anggota |
| petugas | id_petugas | kode_petugas | - | nama_petugas, peran_petugas |
| judul | id_judul | kode_judul | - | isbn_judul, judul_buku, pengarang_judul, penerbit_judul, tahun_terbit_judul, kategori_judul |
| eksemplar | id_eksemplar | no_induk_eksemplar | id_judul | kondisi_eksemplar, status_eksemplar |
| peminjaman | id_peminjaman | no_slip_peminjaman | id_anggota, id_petugas | tgl_jam_peminjaman, **tgl_jatuh_tempo** |
| detail_peminjaman | (id_peminjaman, id_eksemplar) | - | id_peminjaman, id_eksemplar | tarif_denda_detail, tgl_kembali_detail |
| denda | id_denda | no_denda | (id_peminjaman, id_eksemplar) | jenis_denda, hari_terlambat_denda, jumlah_denda, status_bayar_denda, tgl_bayar_denda |

## 10. Ringkasan tahapan UNF → 1NF → 2NF → 3NF dan perubahan ERD

| Tahap | Relasi | Masalah yang dihilangkan | Jumlah relasi |
|---|---|---|---:|
| UNF | SLIP_UNF | Grup berulang eksemplar dalam satu slip | 1 |
| 1NF | SLIP_1NF (kunci: no_slip, no_induk) | Grup berulang; data slip terulang di tiap baris | 1 |
| 2NF | PEMINJAMAN_2NF, EKSEMPLAR_2NF, DETAIL_PEMINJAMAN_2NF | Ketergantungan sebagian pada kunci (FD1, FD3, FD4, FD6) | 3 |
| 3NF | ANGGOTA, PETUGAS, JUDUL, EKSEMPLAR, PEMINJAMAN, DETAIL_PEMINJAMAN (+ DENDA) | Rantai transitif slip → petugas/anggota → nama; eksemplar → judul → judul_buku; nilai turunan dibuang | 7 |
| BCNF | semua relasi | Penentu bukan kunci kandidat | 7, terpenuhi |

### Perubahan pada ERD (p03)

| No | Perubahan | Alasan |
|---|---|---|
| 1 | `tgl_jatuh_tempo` dipindah dari `detail_peminjaman` ke `peminjaman` | FD6 dan AB-06: bergantung pada slip, bukan pada pasangan slip-eksemplar (temuan 2NF) |
| 2 | `detail_peminjaman` kini berisi: `tarif_denda_detail`, `tgl_kembali_detail` (2 atribut + 2 kunci = 4); `peminjaman` kini 7 atribut pada ERD (6 kolom fisik: id, no slip, tanggal-jam, jatuh tempo, anggota, petugas; ditambah atribut turunan `jumlah_buku_peminjaman`) | Akibat perubahan 1 |
| 3 | `jumlah_buku_peminjaman` tetap atribut turunan (/) dan tidak menjadi kolom tabel | Keputusan bagian 8 |

Kardinalitas dan relasi tidak berubah. Jalur KI-03 (eksemplar melewati jatuh tempo) tetap dapat ditelusuri: `tgl_jatuh_tempo` kini dibaca dari `peminjaman`, `tgl_kembali_detail` dari `detail_peminjaman`. `detail_peminjaman` tetap entitas asosiatif dengan atribut sendiri (`tarif_denda_detail`, `tgl_kembali_detail`).

Yang harus diperbarui: `p03_erd_25430045.drawio`, `p03_erd_25430045.png`, dan tabel entitas pada `p03_erd_25430045.md` (jumlah atribut `peminjaman` dan `detail_peminjaman`, serta kalimat tentang atribut entitas asosiatif).

## 11. Catatan keputusan yang perlu dikonfirmasi

1. **Pemindahan `tgl_jatuh_tempo`** didasarkan pada AB-06 (lama pinjam 7 hari untuk seluruh slip). Jika di masa depan ada perpanjangan per buku, atribut ini perlu dikembalikan ke detail; hal itu sebaiknya dinyatakan sebagai aturan bisnis baru terlebih dahulu.
2. **`tarif_denda_detail` tetap di detail** karena AB-04 menyebutnya secara eksplisit "per baris detail", sedangkan slip mencetaknya sekali per slip. Jika tarif selalu sama untuk seluruh baris dalam satu slip, kedua atribut bisa diperlakukan sama; keputusan ini sebaiknya dikonfirmasi bersama dosen atau lewat revisi kalimat AB-04.
3. **Kunci kandidat kedua pada denda.** AB-10 mencatat denda hilang/rusak terpisah dari denda terlambat, yang memungkinkan satu baris detail memiliki dua catatan denda. Kombinasi (baris detail, `jenis_denda`) tidak diklaim sebagai kunci kandidat karena belum ada aturan yang menyatakan maksimal satu denda per jenis. Jika aturan itu ditambahkan, kunci tersebut ikut diperiksa pada BCNF.
4. **Atribut di luar kamus Pertemuan 2** (`penerbit_judul`, `kategori_judul`, `jenis_denda`, kunci pengganti `id_*`) sudah dicatat di p03 dan sebaiknya ditambahkan ke kamus data.

Commit: `p04: normalisasi proyek perpustakaan`
