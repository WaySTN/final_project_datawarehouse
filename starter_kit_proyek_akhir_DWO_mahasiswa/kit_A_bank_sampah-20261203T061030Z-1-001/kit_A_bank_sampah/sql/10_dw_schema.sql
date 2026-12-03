-- Skema DW Kasus A — Bank Sampah (star schema). Jalankan di database banksampah_dw.
DROP TABLE IF EXISTS fact_setoran;
DROP TABLE IF EXISTS fact_penarikan;
DROP TABLE IF EXISTS dim_nasabah;
DROP TABLE IF EXISTS dim_jenis_sampah;
DROP TABLE IF EXISTS dim_unit;

CREATE TABLE dim_unit (                      -- SCD 1
  sk_unit    INT AUTO_INCREMENT PRIMARY KEY,
  id_unit    INT NOT NULL UNIQUE,
  nama_unit  VARCHAR(60) NOT NULL,
  kelurahan  VARCHAR(40), kecamatan VARCHAR(40), kota VARCHAR(40)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_nasabah (                   -- SCD 2 pada unit & rt_rw
  sk_nasabah     INT AUTO_INCREMENT PRIMARY KEY,
  id_nasabah     INT NOT NULL,               -- natural key
  no_nasabah     VARCHAR(12),
  nama           VARCHAR(60),
  jenis_nasabah  VARCHAR(20),
  id_unit        INT,
  nama_unit      VARCHAR(60),
  rt_rw          VARCHAR(16),
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  is_inferred    TINYINT NOT NULL DEFAULT 0,
  KEY (id_nasabah, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_jenis_sampah (              -- SCD 2 pada kategori
  sk_jenis       INT AUTO_INCREMENT PRIMARY KEY,
  id_jenis       INT NOT NULL,
  nama_jenis     VARCHAR(60),
  kategori       VARCHAR(40),
  satuan         VARCHAR(10),
  harga_terkini  DECIMAL(10,2),              -- SCD 1 (riwayat harga ada di fakta)
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  KEY (id_jenis, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_setoran (                  -- grain: 1 jenis sampah dalam 1 setoran
  id_detail        INT PRIMARY KEY,          -- degenerate (dari setoran_detail)
  id_setoran       INT NOT NULL,
  no_setoran       VARCHAR(20) NOT NULL,
  sk_tanggal       INT NOT NULL,
  waktu_setor      DATETIME NOT NULL,
  sk_nasabah       INT NOT NULL,
  id_nasabah       INT NOT NULL,             -- durable key, untuk hitung nasabah unik
  sk_jenis         INT NOT NULL,
  sk_unit          INT NOT NULL,
  satuan           VARCHAR(10) NOT NULL,
  berat_kg         DECIMAL(10,2) NOT NULL,   -- 0 bila satuan liter
  volume_liter     DECIMAL(10,2) NOT NULL,   -- 0 bila satuan kg
  harga_per_satuan DECIMAL(10,2) NOT NULL,
  nilai            DECIMAL(12,2) NOT NULL,
  is_koreksi       TINYINT NOT NULL,
  batch_id         INT NOT NULL,
  KEY (sk_tanggal), KEY (sk_nasabah), KEY (sk_jenis), KEY (sk_unit)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_penarikan (                -- grain: 1 transaksi penarikan
  id_penarikan  INT PRIMARY KEY,
  sk_tanggal    INT NOT NULL,
  sk_nasabah    INT NOT NULL,
  id_nasabah    INT NOT NULL,
  jumlah        DECIMAL(12,2) NOT NULL,
  batch_id      INT NOT NULL
) CHARACTER SET utf8mb4;
