-- p06_cek_konsistensi_25430045.sql
-- Pemeriksaan konsistensi data sampel perpus_045. Semua baris harus bernilai 0.
USE perpus_045;

SELECT 'slip berisi lebih dari 3 eksemplar (AB-02)' AS pemeriksaan, COUNT(*) AS pelanggaran
FROM (SELECT id_peminjaman FROM detail_peminjaman
      GROUP BY id_peminjaman HAVING COUNT(*) > 3) x
UNION ALL
SELECT 'belum kembali tetapi status bukan dipinjam/hilang (AB-05)', COUNT(*)
FROM detail_peminjaman d JOIN eksemplar e ON e.id_eksemplar = d.id_eksemplar
WHERE d.tgl_kembali_detail IS NULL AND e.status_eksemplar NOT IN ('dipinjam','hilang')
UNION ALL
SELECT 'status dipinjam tanpa slip terbuka (AB-05)', COUNT(*)
FROM eksemplar e
WHERE e.status_eksemplar = 'dipinjam'
  AND NOT EXISTS (SELECT 1 FROM detail_peminjaman d
                  WHERE d.id_eksemplar = e.id_eksemplar AND d.tgl_kembali_detail IS NULL)
UNION ALL
SELECT 'hari terlambat tidak sama dengan selisih tanggal (AB-06)', COUNT(*)
FROM denda dn
JOIN peminjaman p ON p.id_peminjaman = dn.id_peminjaman
JOIN detail_peminjaman d ON d.id_peminjaman = dn.id_peminjaman AND d.id_eksemplar = dn.id_eksemplar
WHERE dn.jenis_denda = 'terlambat'
  AND DATEDIFF(d.tgl_kembali_detail, p.tgl_jatuh_tempo) <> dn.hari_terlambat_denda
UNION ALL
SELECT 'jatuh tempo bukan tanggal pinjam + 7 hari (AB-06)', COUNT(*)
FROM peminjaman
WHERE tgl_jatuh_tempo <> DATE_ADD(DATE(tgl_jam_peminjaman), INTERVAL 7 DAY);
