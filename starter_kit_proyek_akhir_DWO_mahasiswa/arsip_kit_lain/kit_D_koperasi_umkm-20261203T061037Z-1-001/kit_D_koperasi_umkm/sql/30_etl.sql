-- ETL Kasus D — Koperasi UMKM. Sumber: koperasi_oltp, target: koperasi_dw (database aktif).
SELECT batch_id, w_start, w_end INTO @b, @ws, @we FROM etl_batch ORDER BY batch_id DESC LIMIT 1;
UPDATE etl_batch SET mulai = NOW() WHERE batch_id = @b;

-- 1. dim_channel (SCD 1)
INSERT INTO dim_channel (id_channel, nama_channel) SELECT id_channel, nama_channel FROM koperasi_oltp.channel
ON DUPLICATE KEY UPDATE nama_channel = VALUES(nama_channel);

-- 2. dim_produk (SCD 2 pada kategori). Tabel produk punya updated_at.
UPDATE dim_produk d
JOIN koperasi_oltp.produk p ON p.id_produk = d.id_produk
JOIN koperasi_oltp.kategori_produk k ON k.id_kategori = p.id_kategori
SET d.berlaku_sampai = p.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND p.updated_at >= @ws AND p.updated_at < @we AND d.kategori <> k.nama_kategori;
INSERT INTO dim_produk (id_produk, sku, nama_produk, kategori, pengrajin, kota_pengrajin, harga_terkini, hpp,
                        berlaku_dari, berlaku_sampai, is_current)
SELECT p.id_produk, p.sku, p.nama_produk, k.nama_kategori, g.nama_usaha, g.kota, p.harga_jual, p.hpp,
       IF(EXISTS (SELECT 1 FROM dim_produk x WHERE x.id_produk = p.id_produk), p.updated_at, '1900-01-01'), '9999-12-31', 1
FROM koperasi_oltp.produk p
JOIN koperasi_oltp.kategori_produk k ON k.id_kategori = p.id_kategori
JOIN koperasi_oltp.pengrajin g ON g.id_pengrajin = p.id_pengrajin
LEFT JOIN dim_produk d ON d.id_produk = p.id_produk AND d.is_current = 1
WHERE d.sk_produk IS NULL AND p.updated_at >= @ws AND p.updated_at < @we;
UPDATE dim_produk d JOIN koperasi_oltp.produk p ON p.id_produk = d.id_produk
SET d.harga_terkini = p.harga_jual, d.hpp = p.hpp, d.nama_produk = p.nama_produk
WHERE d.is_current = 1 AND p.updated_at >= @ws AND p.updated_at < @we;

-- 3. dim_pelanggan (SCD 2 pada kota & provinsi)
UPDATE dim_pelanggan d JOIN koperasi_oltp.pelanggan c ON c.id_pelanggan = d.id_pelanggan
SET d.berlaku_sampai = c.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND c.updated_at >= @ws AND c.updated_at < @we
  AND (d.kota <> COALESCE(c.kota, 'Tidak diketahui') OR d.provinsi <> COALESCE(c.provinsi, 'Tidak diketahui'));
INSERT INTO dim_pelanggan (id_pelanggan, nama_pelanggan, tipe_pelanggan, kota, provinsi, berlaku_dari, berlaku_sampai, is_current)
SELECT c.id_pelanggan, c.nama_pelanggan, c.tipe_pelanggan, COALESCE(c.kota, 'Tidak diketahui'),
       COALESCE(c.provinsi, 'Tidak diketahui'),
       IF(EXISTS (SELECT 1 FROM dim_pelanggan x WHERE x.id_pelanggan = c.id_pelanggan), c.updated_at, '1900-01-01'), '9999-12-31', 1
FROM koperasi_oltp.pelanggan c
LEFT JOIN dim_pelanggan d ON d.id_pelanggan = c.id_pelanggan AND d.is_current = 1
WHERE d.sk_pelanggan IS NULL AND c.updated_at >= @ws AND c.updated_at < @we;

-- 4. fact_penjualan: hapus lalu isi ulang SEMUA baris dari pesanan yang berubah (termasuk batal susulan)
DELETE f FROM fact_penjualan f
JOIN koperasi_oltp.pesanan o ON o.id_pesanan = f.id_pesanan
WHERE o.updated_at >= @ws AND o.updated_at < @we;
INSERT INTO fact_penjualan (id_detail, id_pesanan, no_pesanan, sk_tanggal, waktu_pesan, sk_produk, sk_pelanggan,
  sk_channel, status_pesanan, is_batal, qty, harga_satuan, penjualan_kotor, diskon, penjualan_bersih, hpp_total,
  margin, batch_id)
SELECT d.id_detail, o.id_pesanan, o.no_pesanan, CAST(DATE_FORMAT(o.tgl_pesanan, '%Y%m%d') AS UNSIGNED), o.tgl_pesanan,
       dp.sk_produk, dc.sk_pelanggan, ch.sk_channel, o.status_pesanan, IF(o.status_pesanan = 'Batal', 1, 0),
       d.qty, d.harga_satuan, d.qty * d.harga_satuan,
       d.diskon,                                       -- TODO-D1 (ETL): diskon NULL artinya tidak ada diskon.
       d.qty * d.harga_satuan - d.diskon,              --   Saat ini NULL ikut ke perhitungan sehingga penjualan
       d.qty * dp.hpp,                                 --   bersih & margin menjadi NULL untuk sebagian besar baris.
       d.qty * d.harga_satuan - d.diskon - d.qty * dp.hpp,  -- Perbaiki dengan COALESCE(d.diskon, 0) di tiga tempat.
                                                       --   Cek dengan 40_cek.sql: "Penjualan bersih" harus OK.
       @b
FROM koperasi_oltp.pesanan o
JOIN koperasi_oltp.pesanan_detail d ON d.id_pesanan = o.id_pesanan
JOIN dim_channel ch ON ch.id_channel = o.id_channel
JOIN dim_produk dp ON dp.id_produk = d.id_produk AND o.tgl_pesanan >= dp.berlaku_dari AND o.tgl_pesanan < dp.berlaku_sampai
JOIN dim_pelanggan dc ON dc.id_pelanggan = o.id_pelanggan AND o.tgl_pesanan >= dc.berlaku_dari AND o.tgl_pesanan < dc.berlaku_sampai
WHERE o.updated_at >= @ws AND o.updated_at < @we;

-- 5. fact_retur (dimensi diambil dari baris penjualan yang diretur -> dimensi seragam)
DELETE f FROM fact_retur f JOIN koperasi_oltp.retur r ON r.id_retur = f.id_retur
WHERE r.updated_at >= @ws AND r.updated_at < @we;
INSERT INTO fact_retur (id_retur, no_retur, id_detail, sk_tanggal, waktu_retur, sk_produk, sk_pelanggan, sk_channel,
  alasan, qty_retur, nilai_retur, batch_id)
SELECT r.id_retur, r.no_retur, r.id_detail, CAST(DATE_FORMAT(r.tgl_retur, '%Y%m%d') AS UNSIGNED), r.tgl_retur,
       fp.sk_produk, fp.sk_pelanggan, fp.sk_channel, r.alasan, r.qty_retur, r.qty_retur * fp.harga_satuan, @b
FROM koperasi_oltp.retur r
JOIN fact_penjualan fp ON fp.id_detail = r.id_detail
WHERE r.updated_at >= @ws AND r.updated_at < @we;

UPDATE etl_batch SET selesai = NOW(),
  catatan = CONCAT('penjualan=', (SELECT COUNT(*) FROM fact_penjualan), ', retur=', (SELECT COUNT(*) FROM fact_retur))
WHERE batch_id = @b;
SELECT batch_id, jenis, w_start, w_end, catatan FROM etl_batch WHERE batch_id = @b;
