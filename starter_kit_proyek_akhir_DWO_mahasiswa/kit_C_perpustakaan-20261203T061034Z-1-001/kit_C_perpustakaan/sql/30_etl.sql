-- ETL Kasus C — Perpustakaan. Sumber: perpus_oltp, target: perpus_dw (database aktif).
SELECT batch_id, w_start, w_end INTO @b, @ws, @we FROM etl_batch ORDER BY batch_id DESC LIMIT 1;
UPDATE etl_batch SET mulai = NOW() WHERE batch_id = @b;

-- 1. dim_buku dan dim_eksemplar (SCD 1)
INSERT INTO dim_buku (id_buku, judul, pengarang, tahun_terbit, bahasa, kode_ddc, subjek, jumlah_eksemplar)
SELECT b.id_buku, b.judul, COALESCE(b.pengarang, 'Tidak diketahui'),
       COALESCE(CAST(b.tahun_terbit AS CHAR), 'Tidak diketahui'), b.bahasa, s.kode_ddc, s.nama_subjek,
       (SELECT COUNT(*) FROM perpus_oltp.eksemplar e WHERE e.id_buku = b.id_buku)
FROM perpus_oltp.buku b JOIN perpus_oltp.subjek s ON s.id_subjek = b.id_subjek
ON DUPLICATE KEY UPDATE judul = VALUES(judul), pengarang = VALUES(pengarang), tahun_terbit = VALUES(tahun_terbit),
  subjek = VALUES(subjek), kode_ddc = VALUES(kode_ddc), jumlah_eksemplar = VALUES(jumlah_eksemplar);
INSERT INTO dim_eksemplar (id_eksemplar, barcode, id_buku, lokasi)
SELECT id_eksemplar, barcode, id_buku, lokasi FROM perpus_oltp.eksemplar
ON DUPLICATE KEY UPDATE lokasi = VALUES(lokasi), id_buku = VALUES(id_buku);

-- 2. dim_anggota (SCD 2 pada status, prodi, fakultas)
UPDATE dim_anggota d JOIN perpus_oltp.anggota a ON a.id_anggota = d.id_anggota
SET d.berlaku_sampai = a.updated_at, d.is_current = 0
WHERE d.is_current = 1 AND a.updated_at >= @ws AND a.updated_at < @we
  AND (d.status_anggota <> a.status_anggota
       OR d.prodi <> COALESCE(a.prodi, '(bukan mahasiswa)') OR d.fakultas <> COALESCE(a.fakultas, 'Tidak diketahui'));
INSERT INTO dim_anggota (id_anggota, no_anggota, jenis_anggota, fakultas, prodi, angkatan, status_anggota,
                         berlaku_dari, berlaku_sampai, is_current)
SELECT a.id_anggota, a.no_anggota, a.jenis_anggota, COALESCE(a.fakultas, 'Tidak diketahui'), COALESCE(a.prodi, '(bukan mahasiswa)'),
       COALESCE(CAST(a.angkatan AS CHAR), '-'), a.status_anggota,
       IF(EXISTS (SELECT 1 FROM dim_anggota x WHERE x.id_anggota = a.id_anggota), a.updated_at, '1900-01-01'), '9999-12-31', 1
FROM perpus_oltp.anggota a
LEFT JOIN dim_anggota d ON d.id_anggota = a.id_anggota AND d.is_current = 1
WHERE d.sk_anggota IS NULL AND a.updated_at >= @ws AND a.updated_at < @we;

-- 3. fact_peminjaman: baris lama yang berubah harus DIPERBARUI, bukan ditambah.
-- TODO-C1 (SELESAI): menggunakan INSERT ... ON DUPLICATE KEY UPDATE (upsert) agar 70 peminjaman
--   lama yang berubah (dikembalikan, diperpanjang, hilang) memperbarui baris fakta yang sudah ada
--   tanpa menambah baris ganda dan tanpa mengubah dimensi historis saat meminjam (sk_anggota, dll.).
INSERT INTO fact_peminjaman (id_pinjam, sk_eksemplar, sk_buku, sk_anggota, sk_tgl_pinjam, sk_tgl_jatuh_tempo,
  sk_tgl_kembali, status_pinjam, jumlah_perpanjangan, lama_pinjam_hari, hari_terlambat, denda,
  is_kembali, is_terlambat, is_terbuka, is_hilang, batch_id)
SELECT p.id_pinjam, de.sk_eksemplar, db.sk_buku, da.sk_anggota,
       CAST(DATE_FORMAT(p.tgl_pinjam, '%Y%m%d') AS UNSIGNED),
       CAST(DATE_FORMAT(p.tgl_jatuh_tempo, '%Y%m%d') AS UNSIGNED),
       IF(p.tgl_kembali IS NULL, 99991231, CAST(DATE_FORMAT(p.tgl_kembali, '%Y%m%d') AS UNSIGNED)),
       p.status_pinjam, p.jumlah_perpanjangan,
       IF(p.tgl_kembali IS NULL, NULL, DATEDIFF(p.tgl_kembali, p.tgl_pinjam)),
       IF(p.tgl_kembali IS NULL, NULL, GREATEST(0, DATEDIFF(p.tgl_kembali, p.tgl_jatuh_tempo))),
       p.denda,
       IF(p.status_pinjam = 'Kembali', 1, 0),
       IF(p.tgl_kembali IS NOT NULL AND p.tgl_kembali > p.tgl_jatuh_tempo, 1, 0),
       IF(p.status_pinjam = 'Dipinjam', 1, 0),
       IF(p.status_pinjam = 'Hilang', 1, 0), @b
FROM perpus_oltp.peminjaman p
JOIN dim_eksemplar de ON de.id_eksemplar = p.id_eksemplar
JOIN dim_buku db ON db.id_buku = de.id_buku
JOIN dim_anggota da ON da.id_anggota = p.id_anggota
     AND TIMESTAMP(p.tgl_pinjam) >= da.berlaku_dari AND TIMESTAMP(p.tgl_pinjam) < da.berlaku_sampai
WHERE p.updated_at >= @ws AND p.updated_at < @we
ON DUPLICATE KEY UPDATE
  sk_tgl_jatuh_tempo  = VALUES(sk_tgl_jatuh_tempo),
  sk_tgl_kembali      = VALUES(sk_tgl_kembali),
  status_pinjam       = VALUES(status_pinjam),
  jumlah_perpanjangan = VALUES(jumlah_perpanjangan),
  lama_pinjam_hari    = VALUES(lama_pinjam_hari),
  hari_terlambat      = VALUES(hari_terlambat),
  denda               = VALUES(denda),
  is_kembali          = VALUES(is_kembali),
  is_terlambat        = VALUES(is_terlambat),
  is_terbuka          = VALUES(is_terbuka),
  is_hilang           = VALUES(is_hilang),
  batch_id            = VALUES(batch_id);

UPDATE etl_batch SET selesai = NOW(),
  catatan = CONCAT('fact_peminjaman=', (SELECT COUNT(*) FROM fact_peminjaman), ' baris')
WHERE batch_id = @b;
SELECT batch_id, jenis, w_start, w_end, catatan FROM etl_batch WHERE batch_id = @b;
