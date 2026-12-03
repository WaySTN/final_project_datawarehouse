-- Tabel kendali ETL: satu baris per batch (jendela updated_at).
DROP TABLE IF EXISTS etl_batch;
CREATE TABLE etl_batch (
  batch_id  INT AUTO_INCREMENT PRIMARY KEY,
  jenis     VARCHAR(12) NOT NULL,       -- FULL / INC1 / INC2
  w_start   DATETIME NOT NULL,          -- inklusif
  w_end     DATETIME NOT NULL,          -- eksklusif
  mulai     DATETIME NULL,
  selesai   DATETIME NULL,
  catatan   VARCHAR(200) NULL
) CHARACTER SET utf8mb4;
