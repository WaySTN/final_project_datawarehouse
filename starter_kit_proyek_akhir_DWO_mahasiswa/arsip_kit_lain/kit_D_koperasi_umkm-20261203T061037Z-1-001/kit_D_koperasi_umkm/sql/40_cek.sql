-- Rekonsiliasi OLTP vs DW Kasus D. Jalankan setelah full load dan setelah Jendela II.
SELECT MAX(w_end) INTO @hw FROM etl_batch;
SELECT pemeriksaan, oltp, dw, IF(oltp = dw, 'OK', 'BEDA') AS status FROM (
  SELECT 1 urut, 'Pesanan' pemeriksaan,
    (SELECT COUNT(*) FROM koperasi_oltp.pesanan WHERE updated_at < @hw) oltp,
    (SELECT COUNT(DISTINCT id_pesanan) FROM fact_penjualan) dw
  UNION ALL SELECT 2, 'Pesanan batal',
    (SELECT COUNT(*) FROM koperasi_oltp.pesanan WHERE updated_at < @hw AND status_pesanan = 'Batal'),
    (SELECT COUNT(DISTINCT id_pesanan) FROM fact_penjualan WHERE is_batal = 1)
  UNION ALL SELECT 3, 'Qty terjual (pesanan selesai)',
    (SELECT SUM(d.qty) FROM koperasi_oltp.pesanan_detail d JOIN koperasi_oltp.pesanan o ON o.id_pesanan = d.id_pesanan
      WHERE o.updated_at < @hw AND o.status_pesanan = 'Selesai'),
    (SELECT SUM(qty) FROM fact_penjualan WHERE is_batal = 0)
  UNION ALL SELECT 4, 'Penjualan bersih (Rp, pesanan selesai)',
    (SELECT SUM(d.qty * d.harga_satuan - COALESCE(d.diskon, 0)) FROM koperasi_oltp.pesanan_detail d
      JOIN koperasi_oltp.pesanan o ON o.id_pesanan = d.id_pesanan WHERE o.updated_at < @hw AND o.status_pesanan = 'Selesai'),
    (SELECT SUM(penjualan_bersih) FROM fact_penjualan WHERE is_batal = 0)
  UNION ALL SELECT 5, 'Baris penjualan dengan nilai NULL', 0,
    (SELECT COUNT(*) FROM fact_penjualan WHERE penjualan_bersih IS NULL OR margin IS NULL)
  UNION ALL SELECT 6, 'Retur (baris)',
    (SELECT COUNT(*) FROM koperasi_oltp.retur WHERE updated_at < @hw), (SELECT COUNT(*) FROM fact_retur)
  UNION ALL SELECT 7, 'Qty retur',
    (SELECT SUM(qty_retur) FROM koperasi_oltp.retur WHERE updated_at < @hw), (SELECT SUM(qty_retur) FROM fact_retur)
) t ORDER BY urut;
SELECT 'produk' dimensi, id_produk id, kategori nilai, berlaku_dari, berlaku_sampai, is_current
FROM dim_produk WHERE id_produk IN (SELECT id_produk FROM dim_produk GROUP BY id_produk HAVING COUNT(*) > 1)
UNION ALL
SELECT 'pelanggan', id_pelanggan, kota, berlaku_dari, berlaku_sampai, is_current
FROM dim_pelanggan WHERE id_pelanggan IN (SELECT id_pelanggan FROM dim_pelanggan GROUP BY id_pelanggan HAVING COUNT(*) > 1);
