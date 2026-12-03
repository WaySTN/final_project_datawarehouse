-- ETL Kasus A — Bank Sampah. Sumber: banksampah_oltp, target: banksampah_dw (database aktif).
-- Membaca jendela dari baris terakhir etl_batch. Aman dijalankan ulang (idempotent).
SELECT batch_id, w_start, w_end INTO @b, @ws, @we FROM etl_batch ORDER BY batch_id DESC LIMIT 1;
UPDATE etl_batch SET mulai = NOW() WHERE batch_id = @b;

-- 1. dim_unit (SCD 1: sisip baru, timpa yang berubah)
INSERT INTO dim_unit (id_unit, nama_unit, kelurahan, kecamatan, kota)
SELECT u.id_unit, u.nama_unit, u.kelurahan, u.kecamatan, u.kota FROM banksampah_oltp.unit_bank u
ON DUPLICATE KEY UPDATE nama_unit = VALUES(nama_unit), kelurahan = VALUES(kelurahan),
  kecamatan = VALUES(kecamatan), kota = VALUES(kota);

-- 2. dim_nasabah (SCD 2 pada id_unit dan rt_rw)
-- 2a. Lengkapi inferred member yang data aslinya baru datang (timpa, tanpa versi baru)
UPDATE dim_nasabah d
JOIN banksampah_oltp.nasabah n ON n.id_nasabah = d.id_nasabah
JOIN banksampah_oltp.unit_bank u ON u.id_unit = n.id_unit
SET d.no_nasabah = n.no_nasabah, d.nama = n.nama, d.jenis_nasabah = n.jenis_nasabah,
    d.id_unit = n.id_unit, d.nama_unit = u.nama_unit,
    d.rt_rw = COALESCE(n.rt_rw, 'Tidak diketahui'), d.is_inferred = 0
WHERE d.is_inferred = 1 AND n.updated_at >= @ws AND n.updated_at < @we;
-- 2b. Tutup versi lama bila atribut SCD 2 berubah
UPDATE dim_nasabah d
JOIN banksampah_oltp.nasabah n ON n.id_nasabah = d.id_nasabah
SET d.berlaku_sampai = n.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND d.is_inferred = 0
  AND n.updated_at >= @ws AND n.updated_at < @we
  AND (d.id_unit <> n.id_unit OR d.rt_rw <> COALESCE(n.rt_rw, 'Tidak diketahui'));
-- 2c. Sisipkan versi baru (nasabah baru atau yang versinya baru ditutup)
INSERT INTO dim_nasabah (id_nasabah, no_nasabah, nama, jenis_nasabah, id_unit, nama_unit, rt_rw,
                         berlaku_dari, berlaku_sampai, is_current, is_inferred)
SELECT n.id_nasabah, n.no_nasabah, n.nama, n.jenis_nasabah, n.id_unit, u.nama_unit,
       COALESCE(n.rt_rw, 'Tidak diketahui'),
       IF(EXISTS (SELECT 1 FROM dim_nasabah x WHERE x.id_nasabah = n.id_nasabah), n.updated_at, '1900-01-01'),
       '9999-12-31', 1, 0
FROM banksampah_oltp.nasabah n
JOIN banksampah_oltp.unit_bank u ON u.id_unit = n.id_unit
LEFT JOIN dim_nasabah d ON d.id_nasabah = n.id_nasabah AND d.is_current = 1
WHERE d.sk_nasabah IS NULL AND n.updated_at >= @ws AND n.updated_at < @we;
-- 2d. Type 1 untuk atribut lain (nama, jenis) di versi aktif
UPDATE dim_nasabah d JOIN banksampah_oltp.nasabah n ON n.id_nasabah = d.id_nasabah
SET d.nama = n.nama, d.jenis_nasabah = n.jenis_nasabah, d.no_nasabah = n.no_nasabah
WHERE d.is_current = 1 AND d.is_inferred = 0 AND n.updated_at >= @ws AND n.updated_at < @we;

-- 3. dim_jenis_sampah (SCD 2 pada kategori; harga = SCD 1)
UPDATE dim_jenis_sampah d
JOIN banksampah_oltp.jenis_sampah j ON j.id_jenis = d.id_jenis
JOIN banksampah_oltp.kategori_sampah k ON k.id_kategori = j.id_kategori
SET d.berlaku_sampai = j.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND j.updated_at >= @ws AND j.updated_at < @we AND d.kategori <> k.nama_kategori;
INSERT INTO dim_jenis_sampah (id_jenis, nama_jenis, kategori, satuan, harga_terkini, berlaku_dari, berlaku_sampai, is_current)
SELECT j.id_jenis, j.nama_jenis, k.nama_kategori, j.satuan, j.harga_beli,
       IF(EXISTS (SELECT 1 FROM dim_jenis_sampah x WHERE x.id_jenis = j.id_jenis), j.updated_at, '1900-01-01'),
       '9999-12-31', 1
FROM banksampah_oltp.jenis_sampah j
JOIN banksampah_oltp.kategori_sampah k ON k.id_kategori = j.id_kategori
LEFT JOIN dim_jenis_sampah d ON d.id_jenis = j.id_jenis AND d.is_current = 1
WHERE d.sk_jenis IS NULL AND j.updated_at >= @ws AND j.updated_at < @we;
UPDATE dim_jenis_sampah d JOIN banksampah_oltp.jenis_sampah j ON j.id_jenis = d.id_jenis
SET d.harga_terkini = j.harga_beli, d.nama_jenis = j.nama_jenis
WHERE d.is_current = 1 AND j.updated_at >= @ws AND j.updated_at < @we;

-- 4. Inferred member: setoran/penarikan dari nasabah yang belum ada di dimensi
INSERT INTO dim_nasabah (id_nasabah, no_nasabah, nama, jenis_nasabah, id_unit, nama_unit, rt_rw,
                         berlaku_dari, berlaku_sampai, is_current, is_inferred)
SELECT DISTINCT x.id_nasabah, NULL, '(belum terdaftar)', 'Tidak diketahui', NULL, 'Tidak diketahui',
       'Tidak diketahui', '1900-01-01', '9999-12-31', 1, 1
FROM (SELECT id_nasabah, updated_at FROM banksampah_oltp.setoran
      UNION ALL SELECT id_nasabah, updated_at FROM banksampah_oltp.penarikan) x
LEFT JOIN dim_nasabah d ON d.id_nasabah = x.id_nasabah
WHERE d.sk_nasabah IS NULL AND x.updated_at >= @ws AND x.updated_at < @we;

-- 5. fact_setoran: hapus lalu isi ulang setoran yang berubah di jendela ini
DELETE f FROM fact_setoran f
JOIN banksampah_oltp.setoran s ON s.id_setoran = f.id_setoran
WHERE s.updated_at >= @ws AND s.updated_at < @we;

INSERT INTO fact_setoran (id_detail, id_setoran, no_setoran, sk_tanggal, waktu_setor, sk_nasabah, id_nasabah,
  sk_jenis, sk_unit, satuan, berat_kg, volume_liter, harga_per_satuan, nilai, is_koreksi, batch_id)
SELECT d.id_detail, s.id_setoran, s.no_setoran,
       CAST(DATE_FORMAT(s.tgl_setoran, '%Y%m%d') AS UNSIGNED), s.tgl_setoran,
       dn.sk_nasabah, s.id_nasabah, dj.sk_jenis, du.sk_unit, j.satuan,
       IF(j.satuan = 'kg', d.berat, 0), IF(j.satuan = 'liter', d.berat, 0),
       d.harga_per_satuan, d.nilai, IF(d.berat < 0, 1, 0), @b
FROM banksampah_oltp.setoran s
JOIN banksampah_oltp.setoran_detail d ON d.id_setoran = s.id_setoran
JOIN banksampah_oltp.jenis_sampah j ON j.id_jenis = d.id_jenis
JOIN dim_unit du ON du.id_unit = s.id_unit
JOIN dim_nasabah dn ON dn.id_nasabah = s.id_nasabah
     AND s.tgl_setoran >= dn.berlaku_dari AND s.tgl_setoran < dn.berlaku_sampai
JOIN dim_jenis_sampah dj ON dj.id_jenis = d.id_jenis
     AND s.tgl_setoran >= dj.berlaku_dari AND s.tgl_setoran < dj.berlaku_sampai
WHERE s.updated_at >= @ws AND s.updated_at < @we
-- TODO-A1 (ETL): satu nomor setoran tersinkron dua kali dengan id_setoran berbeda.
--   Tambahkan syarat di sini agar hanya SATU id_setoran per no_setoran yang dimuat
--   (pilih id_setoran terkecil). Petunjuk: subquery dengan GROUP BY no_setoran.
--   Cek hasilnya dengan 40_cek.sql: baris "Total nilai (Rp)" harus OK.
;

-- 6. fact_penarikan
DELETE f FROM fact_penarikan f
JOIN banksampah_oltp.penarikan p ON p.id_penarikan = f.id_penarikan
WHERE p.updated_at >= @ws AND p.updated_at < @we;
INSERT INTO fact_penarikan (id_penarikan, sk_tanggal, sk_nasabah, id_nasabah, jumlah, batch_id)
SELECT p.id_penarikan, CAST(DATE_FORMAT(p.tgl_penarikan, '%Y%m%d') AS UNSIGNED), dn.sk_nasabah, p.id_nasabah, p.jumlah, @b
FROM banksampah_oltp.penarikan p
JOIN dim_nasabah dn ON dn.id_nasabah = p.id_nasabah
     AND p.tgl_penarikan >= dn.berlaku_dari AND p.tgl_penarikan < dn.berlaku_sampai
WHERE p.updated_at >= @ws AND p.updated_at < @we;

UPDATE etl_batch SET selesai = NOW(),
  catatan = CONCAT('fact_setoran=', (SELECT COUNT(*) FROM fact_setoran), ' baris')
WHERE batch_id = @b;
SELECT batch_id, jenis, w_start, w_end, catatan FROM etl_batch WHERE batch_id = @b;
