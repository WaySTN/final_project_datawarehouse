-- Rekonsiliasi OLTP vs DW Kasus B. Jalankan setelah full load dan setelah Jendela II.
SELECT MAX(w_end) INTO @hw FROM etl_batch;
SET @snap_end = DATE(@hw) - INTERVAL 1 DAY;
SELECT pemeriksaan, oltp, dw, IF(oltp = dw, 'OK', 'BEDA') AS status FROM (
  SELECT 1 urut, 'Kunjungan' pemeriksaan,
    (SELECT COUNT(*) FROM klinik_oltp.kunjungan k WHERE k.updated_at < @hw
       AND EXISTS (SELECT 1 FROM klinik_oltp.resep_detail r WHERE r.id_kunjungan = k.id_kunjungan)) oltp,
    (SELECT COUNT(DISTINCT id_kunjungan) FROM fact_pemakaian_obat) dw
  UNION ALL SELECT 2, 'Baris resep',
    (SELECT COUNT(*) FROM klinik_oltp.resep_detail r JOIN klinik_oltp.kunjungan k ON k.id_kunjungan = r.id_kunjungan WHERE k.updated_at < @hw),
    (SELECT COUNT(*) FROM fact_pemakaian_obat)
  UNION ALL SELECT 3, 'Nilai resep (Rp)',
    (SELECT SUM(r.qty * r.harga_satuan) FROM klinik_oltp.resep_detail r JOIN klinik_oltp.kunjungan k ON k.id_kunjungan = r.id_kunjungan WHERE k.updated_at < @hw),
    (SELECT SUM(nilai) FROM fact_pemakaian_obat)
  UNION ALL SELECT 4, CONCAT('Total stok akhir per ', @snap_end),
    (SELECT COALESCE((SELECT SUM(qty) FROM klinik_oltp.stok_awal), 0)
          + COALESCE((SELECT SUM(qty) FROM klinik_oltp.mutasi_stok WHERE tgl_mutasi <= @snap_end AND updated_at < @hw), 0)),
    (SELECT SUM(stok_akhir) FROM fact_stok_harian WHERE sk_tanggal = CAST(DATE_FORMAT(@snap_end, '%Y%m%d') AS UNSIGNED))
  UNION ALL SELECT 5, 'Stok Parasetamol klinik 2 per 31 Okt',
    (SELECT sa.qty + COALESCE((SELECT SUM(qty) FROM klinik_oltp.mutasi_stok m WHERE m.id_klinik = 2 AND m.id_obat = 1
                                AND m.tgl_mutasi <= '2026-10-31' AND m.updated_at < @hw), 0)
       FROM klinik_oltp.stok_awal sa WHERE sa.id_klinik = 2 AND sa.id_obat = 1),
    (SELECT f.stok_akhir FROM fact_stok_harian f JOIN dim_klinik k ON k.sk_klinik = f.sk_klinik
      WHERE f.sk_tanggal = 20261031 AND f.id_obat = 1 AND k.id_klinik = 2)
  UNION ALL SELECT 6, 'Pasien di dimensi (versi current)',
    (SELECT COUNT(*) FROM klinik_oltp.pasien WHERE updated_at < @hw),
    (SELECT COUNT(*) FROM dim_pasien WHERE is_current = 1)
  UNION ALL SELECT 7, 'Pasien tanpa kelompok umur', 0, (SELECT COUNT(*) FROM dim_pasien WHERE kelompok_umur IS NULL)
) t ORDER BY urut;
SELECT 'obat' dimensi, id_obat id, golongan nilai, berlaku_dari, berlaku_sampai, is_current
FROM dim_obat WHERE id_obat IN (SELECT id_obat FROM dim_obat GROUP BY id_obat HAVING COUNT(*) > 1)
UNION ALL
SELECT 'pasien', id_pasien, jenis_pembayaran, berlaku_dari, berlaku_sampai, is_current
FROM dim_pasien WHERE id_pasien IN (SELECT id_pasien FROM dim_pasien GROUP BY id_pasien HAVING COUNT(*) > 1) LIMIT 8;
