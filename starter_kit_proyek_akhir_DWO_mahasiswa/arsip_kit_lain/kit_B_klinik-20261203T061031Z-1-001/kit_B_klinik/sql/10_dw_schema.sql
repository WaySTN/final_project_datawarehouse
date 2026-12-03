-- Skema DW Kasus B — Klinik Pratama. Jalankan di database klinik_dw.
DROP TABLE IF EXISTS fact_pemakaian_obat;
DROP TABLE IF EXISTS fact_stok_harian;
DROP TABLE IF EXISTS dim_obat;
DROP TABLE IF EXISTS dim_pasien;
DROP TABLE IF EXISTS dim_klinik;

CREATE TABLE dim_klinik (                    -- SCD 1
  sk_klinik   INT AUTO_INCREMENT PRIMARY KEY,
  id_klinik   INT NOT NULL UNIQUE,
  nama_klinik VARCHAR(80) NOT NULL,
  kecamatan   VARCHAR(40), kota VARCHAR(40)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_obat (                      -- SCD 2 pada golongan & kelas terapi
  sk_obat        INT AUTO_INCREMENT PRIMARY KEY,
  id_obat        INT NOT NULL,
  kode_obat      VARCHAR(12),
  nama_obat      VARCHAR(80),
  bentuk         VARCHAR(20),
  kelas_terapi   VARCHAR(40),
  golongan       VARCHAR(40),
  harga_terkini  DECIMAL(10,2),              -- SCD 1
  stok_minimum   INT,                        -- SCD 1
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  KEY (id_obat, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_pasien (                    -- SCD 2 pada jenis_pembayaran. Tanpa kode pasien & tahun lahir (privasi)
  sk_pasien        INT AUTO_INCREMENT PRIMARY KEY,
  id_pasien        INT NOT NULL,             -- kunci teknis, jangan ditampilkan di dashboard
  kelompok_umur    VARCHAR(12),
  jenis_kelamin    CHAR(1),
  kecamatan        VARCHAR(40),
  jenis_pembayaran VARCHAR(10),
  berlaku_dari     DATETIME NOT NULL,
  berlaku_sampai   DATETIME NOT NULL,
  is_current       TINYINT NOT NULL,
  KEY (id_pasien, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_pemakaian_obat (           -- grain: 1 obat dalam 1 resep
  id_resep_detail INT PRIMARY KEY,
  id_kunjungan    INT NOT NULL,
  sk_tanggal      INT NOT NULL,
  waktu           DATETIME NOT NULL,
  sk_pasien       INT NOT NULL,
  sk_obat         INT NOT NULL,
  sk_klinik       INT NOT NULL,
  poli            VARCHAR(20) NOT NULL,
  kode_dokter     VARCHAR(16) NOT NULL,
  qty             INT NOT NULL,
  harga_satuan    DECIMAL(10,2) NOT NULL,
  nilai           DECIMAL(12,2) NOT NULL,
  batch_id        INT NOT NULL,
  KEY (sk_tanggal), KEY (sk_obat), KEY (sk_pasien)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_stok_harian (              -- periodic snapshot: 1 obat x 1 klinik x 1 hari
  sk_tanggal      INT NOT NULL,
  id_obat         INT NOT NULL,
  sk_obat         INT NOT NULL,
  sk_klinik       INT NOT NULL,
  qty_masuk       INT NOT NULL,
  qty_keluar      INT NOT NULL,              -- positif
  qty_penyesuaian INT NOT NULL,              -- bertanda
  qty_kadaluarsa  INT NOT NULL,              -- positif
  stok_akhir      INT NOT NULL,              -- SEMI-ADITIF: jangan dijumlah antar hari
  stok_minimum    INT NOT NULL,
  di_bawah_minimum TINYINT NOT NULL,
  batch_id        INT NOT NULL,
  PRIMARY KEY (sk_tanggal, id_obat, sk_klinik)
) CHARACTER SET utf8mb4;
