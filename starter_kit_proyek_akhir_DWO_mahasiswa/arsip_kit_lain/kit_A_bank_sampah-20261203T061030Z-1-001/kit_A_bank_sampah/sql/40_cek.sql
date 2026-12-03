-- Rekonsiliasi OLTP vs DW Kasus A. Jalankan setelah full load dan setelah Jendela II.
-- Sisi OLTP hanya menghitung data yang sudah masuk jendela ETL terakhir (updated_at < w_end).
SELECT MAX(w_end) INTO @hw FROM etl_batch;
SELECT pemeriksaan, oltp, dw, IF(oltp = dw, 'OK', 'BEDA') AS status FROM (
  SELECT 1 urut, 'Nomor setoran unik' pemeriksaan,
    (SELECT COUNT(DISTINCT no_setoran) FROM banksampah_oltp.setoran WHERE updated_at < @hw) oltp,
    (SELECT COUNT(DISTINCT no_setoran) FROM fact_setoran) dw
  UNION ALL SELECT 2, 'Baris detail setoran (tanpa data dobel)',
    (SELECT COUNT(*) FROM banksampah_oltp.setoran_detail d JOIN banksampah_oltp.setoran s ON s.id_setoran = d.id_setoran
      WHERE s.updated_at < @hw AND s.id_setoran IN (SELECT MIN(id_setoran) FROM banksampah_oltp.setoran GROUP BY no_setoran)),
    (SELECT COUNT(*) FROM fact_setoran)
  UNION ALL SELECT 3, 'Total nilai (Rp)',
    (SELECT SUM(d.nilai) FROM banksampah_oltp.setoran_detail d JOIN banksampah_oltp.setoran s ON s.id_setoran = d.id_setoran
      WHERE s.updated_at < @hw AND s.id_setoran IN (SELECT MIN(id_setoran) FROM banksampah_oltp.setoran GROUP BY no_setoran)),
    (SELECT SUM(nilai) FROM fact_setoran)
  UNION ALL SELECT 4, 'Total berat (kg)',
    (SELECT SUM(d.berat) FROM banksampah_oltp.setoran_detail d JOIN banksampah_oltp.setoran s ON s.id_setoran = d.id_setoran
      JOIN banksampah_oltp.jenis_sampah j ON j.id_jenis = d.id_jenis
      WHERE j.satuan = 'kg' AND s.updated_at < @hw AND s.id_setoran IN (SELECT MIN(id_setoran) FROM banksampah_oltp.setoran GROUP BY no_setoran)),
    (SELECT SUM(berat_kg) FROM fact_setoran)
  UNION ALL SELECT 5, 'Total penarikan (Rp)',
    (SELECT SUM(jumlah) FROM banksampah_oltp.penarikan WHERE updated_at < @hw),
    (SELECT SUM(jumlah) FROM fact_penarikan)
  UNION ALL SELECT 6, 'Nasabah aktif di dimensi (versi current)',
    (SELECT COUNT(*) FROM banksampah_oltp.nasabah WHERE updated_at < @hw),
    (SELECT COUNT(*) FROM dim_nasabah WHERE is_current = 1 AND is_inferred = 0)
  UNION ALL SELECT 7, 'Inferred member yang belum lengkap',
    0, (SELECT COUNT(*) FROM dim_nasabah WHERE is_inferred = 1)
) t ORDER BY urut;
-- Info tambahan (bukan pemeriksaan): riwayat SCD 2
SELECT 'nasabah' dimensi, id_nasabah id, nama_unit nilai, berlaku_dari, berlaku_sampai, is_current
FROM dim_nasabah WHERE id_nasabah IN (SELECT id_nasabah FROM dim_nasabah GROUP BY id_nasabah HAVING COUNT(*) > 1)
UNION ALL
SELECT 'jenis_sampah', id_jenis, kategori, berlaku_dari, berlaku_sampai, is_current
FROM dim_jenis_sampah WHERE id_jenis IN (SELECT id_jenis FROM dim_jenis_sampah GROUP BY id_jenis HAVING COUNT(*) > 1);
