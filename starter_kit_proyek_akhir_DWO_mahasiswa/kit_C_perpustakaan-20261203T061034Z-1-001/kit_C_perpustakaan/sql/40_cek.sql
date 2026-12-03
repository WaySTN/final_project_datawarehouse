-- Rekonsiliasi OLTP vs DW Kasus C. Jalankan setelah full load dan setelah Jendela II.
SELECT MAX(w_end) INTO @hw FROM etl_batch;
SELECT pemeriksaan, oltp, dw, IF(oltp = dw, 'OK', 'BEDA') AS status FROM (
  SELECT 1 urut, 'Jumlah peminjaman' pemeriksaan,
    (SELECT COUNT(*) FROM perpus_oltp.peminjaman WHERE updated_at < @hw) oltp,
    (SELECT COUNT(*) FROM fact_peminjaman) dw
  UNION ALL SELECT 2, 'Masih dipinjam (terbuka)',
    (SELECT COUNT(*) FROM perpus_oltp.peminjaman WHERE updated_at < @hw AND status_pinjam = 'Dipinjam'),
    (SELECT SUM(is_terbuka) FROM fact_peminjaman)
  UNION ALL SELECT 3, 'Sudah kembali',
    (SELECT COUNT(*) FROM perpus_oltp.peminjaman WHERE updated_at < @hw AND status_pinjam = 'Kembali'),
    (SELECT SUM(is_kembali) FROM fact_peminjaman)
  UNION ALL SELECT 4, 'Kembali terlambat',
    (SELECT COUNT(*) FROM perpus_oltp.peminjaman WHERE updated_at < @hw AND tgl_kembali > tgl_jatuh_tempo),
    (SELECT SUM(is_terlambat) FROM fact_peminjaman)
  UNION ALL SELECT 5, 'Total denda (Rp)',
    (SELECT SUM(denda) FROM perpus_oltp.peminjaman WHERE updated_at < @hw),
    (SELECT SUM(denda) FROM fact_peminjaman)
  UNION ALL SELECT 6, 'Anggota di dimensi (versi current)',
    (SELECT COUNT(*) FROM perpus_oltp.anggota WHERE updated_at < @hw),
    (SELECT COUNT(*) FROM dim_anggota WHERE is_current = 1)
) t ORDER BY urut;
SELECT 'anggota' dimensi, id_anggota id, CONCAT(status_anggota, ' / ', prodi) nilai, berlaku_dari, berlaku_sampai, is_current
FROM dim_anggota WHERE id_anggota IN (SELECT id_anggota FROM dim_anggota GROUP BY id_anggota HAVING COUNT(*) > 1);
