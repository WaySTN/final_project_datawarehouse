-- Skema DW Kasus D — Koperasi UMKM (dua fakta, dimensi seragam). Jalankan di database koperasi_dw.
DROP TABLE IF EXISTS fact_penjualan;
DROP TABLE IF EXISTS fact_retur;
DROP TABLE IF EXISTS dim_produk;
DROP TABLE IF EXISTS dim_pelanggan;
DROP TABLE IF EXISTS dim_channel;

CREATE TABLE dim_channel (                   -- SCD 1
  sk_channel   INT AUTO_INCREMENT PRIMARY KEY,
  id_channel   INT NOT NULL UNIQUE,
  nama_channel VARCHAR(30) NOT NULL
) CHARACTER SET utf8mb4;

CREATE TABLE dim_produk (                    -- SCD 2 pada kategori; hierarki pengrajin/kategori > produk
  sk_produk      INT AUTO_INCREMENT PRIMARY KEY,
  id_produk      INT NOT NULL,
  sku            VARCHAR(12),
  nama_produk    VARCHAR(80),
  kategori       VARCHAR(40),
  pengrajin      VARCHAR(60),
  kota_pengrajin VARCHAR(40),
  harga_terkini  DECIMAL(12,2),              -- SCD 1
  hpp            DECIMAL(12,2),              -- SCD 1
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  KEY (id_produk, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_pelanggan (                 -- SCD 2 pada kota & provinsi
  sk_pelanggan   INT AUTO_INCREMENT PRIMARY KEY,
  id_pelanggan   INT NOT NULL,
  nama_pelanggan VARCHAR(60),
  tipe_pelanggan VARCHAR(12),
  kota           VARCHAR(40),
  provinsi       VARCHAR(40),
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  KEY (id_pelanggan, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_penjualan (                -- grain: 1 baris pesanan
  id_detail        INT PRIMARY KEY,
  id_pesanan       INT NOT NULL,
  no_pesanan       VARCHAR(20) NOT NULL,
  sk_tanggal       INT NOT NULL,
  waktu_pesan      DATETIME NOT NULL,
  sk_produk        INT NOT NULL,
  sk_pelanggan     INT NOT NULL,
  sk_channel       INT NOT NULL,
  status_pesanan   VARCHAR(10) NOT NULL,
  is_batal         TINYINT NOT NULL,
  qty              INT NOT NULL,
  harga_satuan     DECIMAL(12,2) NOT NULL,
  penjualan_kotor  DECIMAL(14,2) NOT NULL,
  diskon           DECIMAL(12,2),             -- harus 0 bila tidak ada diskon
  penjualan_bersih DECIMAL(14,2),
  hpp_total        DECIMAL(14,2) NOT NULL,
  margin           DECIMAL(14,2),
  batch_id         INT NOT NULL,
  KEY (sk_tanggal), KEY (sk_produk), KEY (sk_channel)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_retur (                    -- grain: 1 baris retur
  id_retur      INT PRIMARY KEY,
  no_retur      VARCHAR(20) NOT NULL,
  id_detail     INT NOT NULL,                -- tautan ke baris penjualan
  sk_tanggal    INT NOT NULL,                -- tanggal retur
  waktu_retur   DATETIME NOT NULL,
  sk_produk     INT NOT NULL,                -- versi produk saat dipesan
  sk_pelanggan  INT NOT NULL,
  sk_channel    INT NOT NULL,
  alasan        VARCHAR(30) NOT NULL,
  qty_retur     INT NOT NULL,
  nilai_retur   DECIMAL(14,2) NOT NULL,
  batch_id      INT NOT NULL,
  KEY (sk_tanggal), KEY (sk_produk), KEY (sk_channel)
) CHARACTER SET utf8mb4;
