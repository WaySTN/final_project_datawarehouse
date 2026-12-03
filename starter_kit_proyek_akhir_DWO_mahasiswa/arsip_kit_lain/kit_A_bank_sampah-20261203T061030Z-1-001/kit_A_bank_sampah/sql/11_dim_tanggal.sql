-- Dimensi tanggal 1 Juli 2026 – 31 Januari 2027 + dua baris khusus.
-- Tanpa CTE agar jalan di MySQL 8 maupun MariaDB (XAMPP).
DROP TABLE IF EXISTS dim_tanggal;
CREATE TABLE dim_tanggal (
  sk_tanggal  INT PRIMARY KEY,          -- format yyyymmdd
  tanggal     DATE NOT NULL,
  nama_hari   VARCHAR(10) NOT NULL,
  jenis_hari  VARCHAR(16) NOT NULL,     -- Hari kerja / Akhir pekan / (khusus)
  minggu_ke   TINYINT,
  bulan       TINYINT,
  nama_bulan  VARCHAR(12) NOT NULL,
  kuartal     TINYINT,
  tahun       SMALLINT
) CHARACTER SET utf8mb4;

INSERT INTO dim_tanggal
SELECT CAST(DATE_FORMAT(t, '%Y%m%d') AS UNSIGNED), t,
       ELT(DAYOFWEEK(t), 'Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'),
       IF(DAYOFWEEK(t) IN (1, 7), 'Akhir pekan', 'Hari kerja'),
       WEEK(t, 3), MONTH(t),
       ELT(MONTH(t), 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'),
       QUARTER(t), YEAR(t)
FROM (SELECT DATE_ADD('2026-07-01', INTERVAL (a.n + b.n * 10 + c.n * 100) DAY) AS t
      FROM (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) a,
           (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) b,
           (SELECT 0 n UNION ALL SELECT 1 UNION ALL SELECT 2) c) x
WHERE t <= '2027-01-31';

INSERT INTO dim_tanggal VALUES
  (0,        '1900-01-01', '-', 'Tidak diketahui', NULL, NULL, '-', NULL, NULL),
  (99991231, '9999-12-31', '-', 'Belum terjadi',   NULL, NULL, '-', NULL, NULL);
