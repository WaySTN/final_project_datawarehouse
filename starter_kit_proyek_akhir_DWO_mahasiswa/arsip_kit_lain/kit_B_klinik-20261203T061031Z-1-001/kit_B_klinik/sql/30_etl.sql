-- ETL Kasus B — Klinik Pratama. Sumber: klinik_oltp, target: klinik_dw (database aktif).
SELECT batch_id, w_start, w_end INTO @b, @ws, @we FROM etl_batch ORDER BY batch_id DESC LIMIT 1;
UPDATE etl_batch SET mulai = NOW() WHERE batch_id = @b;

-- 1. dim_klinik (SCD 1)
INSERT INTO dim_klinik (id_klinik, nama_klinik, kecamatan, kota)
SELECT id_klinik, nama_klinik, kecamatan, kota FROM klinik_oltp.klinik
ON DUPLICATE KEY UPDATE nama_klinik = VALUES(nama_klinik), kecamatan = VALUES(kecamatan), kota = VALUES(kota);

-- 2. dim_obat (SCD 2 pada golongan & kelas terapi)
UPDATE dim_obat d
JOIN klinik_oltp.obat o ON o.id_obat = d.id_obat
JOIN klinik_oltp.kelas_terapi k ON k.id_kelas = o.id_kelas
JOIN klinik_oltp.golongan_obat g ON g.id_golongan = o.id_golongan
SET d.berlaku_sampai = o.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND o.updated_at >= @ws AND o.updated_at < @we
  AND (d.golongan <> g.nama_golongan OR d.kelas_terapi <> k.nama_kelas);
INSERT INTO dim_obat (id_obat, kode_obat, nama_obat, bentuk, kelas_terapi, golongan, harga_terkini, stok_minimum,
                      berlaku_dari, berlaku_sampai, is_current)
SELECT o.id_obat, o.kode_obat, o.nama_obat, o.bentuk, k.nama_kelas, g.nama_golongan, o.harga_satuan, o.stok_minimum,
       IF(EXISTS (SELECT 1 FROM dim_obat x WHERE x.id_obat = o.id_obat), o.updated_at, '1900-01-01'), '9999-12-31', 1
FROM klinik_oltp.obat o
JOIN klinik_oltp.kelas_terapi k ON k.id_kelas = o.id_kelas
JOIN klinik_oltp.golongan_obat g ON g.id_golongan = o.id_golongan
LEFT JOIN dim_obat d ON d.id_obat = o.id_obat AND d.is_current = 1
WHERE d.sk_obat IS NULL AND o.updated_at >= @ws AND o.updated_at < @we;
UPDATE dim_obat d JOIN klinik_oltp.obat o ON o.id_obat = d.id_obat
SET d.harga_terkini = o.harga_satuan, d.stok_minimum = o.stok_minimum, d.nama_obat = o.nama_obat
WHERE d.is_current = 1 AND o.updated_at >= @ws AND o.updated_at < @we;

-- 3. dim_pasien (SCD 2 pada jenis_pembayaran). Tahun lahir diubah menjadi kelompok umur.
UPDATE dim_pasien d JOIN klinik_oltp.pasien p ON p.id_pasien = d.id_pasien
SET d.berlaku_sampai = p.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND p.updated_at >= @ws AND p.updated_at < @we AND d.jenis_pembayaran <> p.jenis_pembayaran;
INSERT INTO dim_pasien (id_pasien, kelompok_umur, jenis_kelamin, kecamatan, jenis_pembayaran,
                        berlaku_dari, berlaku_sampai, is_current)
SELECT p.id_pasien,
       NULL,  -- TODO-B1 (ETL, privasi): ganti NULL dengan CASE yang mengubah p.tahun_lahir menjadi
              --   kelompok umur per tahun 2026: '0-5', '6-17', '18-44', '45-59', '60+'.
              --   Cek dengan 40_cek.sql: baris "Pasien tanpa kelompok umur" harus 0.
       p.jenis_kelamin, COALESCE(p.kecamatan, 'Tidak diketahui'), p.jenis_pembayaran,
       IF(EXISTS (SELECT 1 FROM dim_pasien x WHERE x.id_pasien = p.id_pasien), p.updated_at, '1900-01-01'), '9999-12-31', 1
FROM klinik_oltp.pasien p
LEFT JOIN dim_pasien d ON d.id_pasien = p.id_pasien AND d.is_current = 1
WHERE d.sk_pasien IS NULL AND p.updated_at >= @ws AND p.updated_at < @we;

-- 4. fact_pemakaian_obat: hapus lalu isi ulang kunjungan yang berubah di jendela ini
DELETE f FROM fact_pemakaian_obat f
JOIN klinik_oltp.kunjungan k ON k.id_kunjungan = f.id_kunjungan
WHERE k.updated_at >= @ws AND k.updated_at < @we;
INSERT INTO fact_pemakaian_obat (id_resep_detail, id_kunjungan, sk_tanggal, waktu, sk_pasien, sk_obat, sk_klinik,
  poli, kode_dokter, qty, harga_satuan, nilai, batch_id)
SELECT r.id_resep_detail, k.id_kunjungan, CAST(DATE_FORMAT(k.tgl_kunjungan, '%Y%m%d') AS UNSIGNED), k.tgl_kunjungan,
       dp.sk_pasien, dob.sk_obat, dk.sk_klinik, k.poli, COALESCE(k.kode_dokter, 'Tidak diketahui'),
       r.qty, r.harga_satuan, r.qty * r.harga_satuan, @b
FROM klinik_oltp.kunjungan k
JOIN klinik_oltp.resep_detail r ON r.id_kunjungan = k.id_kunjungan
JOIN dim_klinik dk ON dk.id_klinik = k.id_klinik
JOIN dim_pasien dp ON dp.id_pasien = k.id_pasien AND k.tgl_kunjungan >= dp.berlaku_dari AND k.tgl_kunjungan < dp.berlaku_sampai
JOIN dim_obat dob ON dob.id_obat = r.id_obat AND k.tgl_kunjungan >= dob.berlaku_dari AND k.tgl_kunjungan < dob.berlaku_sampai
WHERE k.updated_at >= @ws AND k.updated_at < @we;

-- 5. fact_stok_harian: dibangun ulang dari stok_awal + mutasi yang SUDAH TERCATAT (updated_at < w_end).
--    Karena dibangun ulang, koreksi yang terlambat dicatat otomatis memperbaiki snapshot lama.
SET @snap_end = DATE(@we) - INTERVAL 1 DAY;
DELETE FROM fact_stok_harian;
INSERT INTO fact_stok_harian (sk_tanggal, id_obat, sk_obat, sk_klinik, qty_masuk, qty_keluar, qty_penyesuaian,
  qty_kadaluarsa, stok_akhir, stok_minimum, di_bawah_minimum, batch_id)
SELECT g.sk_tanggal, g.id_obat, dob.sk_obat, dk.sk_klinik, g.masuk, g.keluar, g.penyesuaian, g.kadaluarsa,
       g.stok_akhir, dob.stok_minimum, IF(g.stok_akhir < dob.stok_minimum, 1, 0), @b
FROM (
  SELECT x.*, x.saldo_awal + SUM(x.net) OVER (PARTITION BY x.id_klinik, x.id_obat ORDER BY x.tanggal
                                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS stok_akhir
  FROM (
    SELECT t.sk_tanggal, t.tanggal, o.id_obat, kl.id_klinik, COALESCE(sa.qty, 0) AS saldo_awal,
           COALESCE(m.masuk, 0) masuk, COALESCE(m.keluar, 0) keluar, COALESCE(m.penyesuaian, 0) penyesuaian,
           COALESCE(m.kadaluarsa, 0) kadaluarsa, COALESCE(m.net, 0) net
    FROM dim_tanggal t
    CROSS JOIN (SELECT DISTINCT id_obat FROM dim_obat) o
    CROSS JOIN klinik_oltp.klinik kl
    LEFT JOIN klinik_oltp.stok_awal sa ON sa.id_klinik = kl.id_klinik AND sa.id_obat = o.id_obat
    LEFT JOIN (SELECT tgl_mutasi, id_klinik, id_obat,
                      SUM(CASE WHEN jenis_mutasi = 'MASUK' THEN qty ELSE 0 END) masuk,
                      SUM(CASE WHEN jenis_mutasi = 'KELUAR' THEN -qty ELSE 0 END) keluar,
                      SUM(CASE WHEN jenis_mutasi = 'PENYESUAIAN' THEN qty ELSE 0 END) penyesuaian,
                      SUM(CASE WHEN jenis_mutasi = 'KADALUARSA' THEN -qty ELSE 0 END) kadaluarsa,
                      SUM(qty) net
               FROM klinik_oltp.mutasi_stok WHERE updated_at < @we
               GROUP BY tgl_mutasi, id_klinik, id_obat) m
           ON m.tgl_mutasi = t.tanggal AND m.id_klinik = kl.id_klinik AND m.id_obat = o.id_obat
    WHERE t.tanggal BETWEEN '2026-08-01' AND @snap_end
  ) x
) g
JOIN dim_klinik dk ON dk.id_klinik = g.id_klinik
JOIN dim_obat dob ON dob.id_obat = g.id_obat
     AND TIMESTAMP(g.tanggal, '23:59:59') >= dob.berlaku_dari AND TIMESTAMP(g.tanggal, '23:59:59') < dob.berlaku_sampai;

UPDATE etl_batch SET selesai = NOW(),
  catatan = CONCAT('pemakaian=', (SELECT COUNT(*) FROM fact_pemakaian_obat), ', snapshot=', (SELECT COUNT(*) FROM fact_stok_harian))
WHERE batch_id = @b;
SELECT batch_id, jenis, w_start, w_end, catatan FROM etl_batch WHERE batch_id = @b;
