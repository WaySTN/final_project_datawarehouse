-- Skema DW Kasus C — Perpustakaan (accumulating snapshot). Jalankan di database perpus_dw.
DROP TABLE IF EXISTS fact_peminjaman;
DROP TABLE IF EXISTS dim_anggota;
DROP TABLE IF EXISTS dim_buku;
DROP TABLE IF EXISTS dim_eksemplar;

CREATE TABLE dim_buku (                      -- SCD 1; hierarki subjek > judul
  sk_buku      INT AUTO_INCREMENT PRIMARY KEY,
  id_buku      INT NOT NULL UNIQUE,
  judul        VARCHAR(120),
  pengarang    VARCHAR(80),
  tahun_terbit VARCHAR(16),
  bahasa       VARCHAR(12),
  kode_ddc     VARCHAR(5),
  subjek       VARCHAR(40),
  jumlah_eksemplar INT
) CHARACTER SET utf8mb4;

CREATE TABLE dim_eksemplar (                 -- SCD 1
  sk_eksemplar INT AUTO_INCREMENT PRIMARY KEY,
  id_eksemplar INT NOT NULL UNIQUE,
  barcode      VARCHAR(14),
  id_buku      INT,
  lokasi       VARCHAR(40)
) CHARACTER SET utf8mb4;

CREATE TABLE dim_anggota (                   -- SCD 2 pada status, prodi, fakultas
  sk_anggota     INT AUTO_INCREMENT PRIMARY KEY,
  id_anggota     INT NOT NULL,
  no_anggota     VARCHAR(14),
  jenis_anggota  VARCHAR(12),
  fakultas       VARCHAR(40),
  prodi          VARCHAR(40),
  angkatan       VARCHAR(10),
  status_anggota VARCHAR(10),
  berlaku_dari   DATETIME NOT NULL,
  berlaku_sampai DATETIME NOT NULL,
  is_current     TINYINT NOT NULL,
  KEY (id_anggota, is_current)
) CHARACTER SET utf8mb4;

CREATE TABLE fact_peminjaman (               -- accumulating snapshot: 1 baris = 1 peminjaman, DIPERBARUI
  id_pinjam          INT PRIMARY KEY,
  sk_eksemplar       INT NOT NULL,
  sk_buku            INT NOT NULL,
  sk_anggota         INT NOT NULL,           -- versi anggota saat meminjam
  sk_tgl_pinjam      INT NOT NULL,           -- role-playing: dim_tanggal
  sk_tgl_jatuh_tempo INT NOT NULL,           -- role-playing: dim_tanggal
  sk_tgl_kembali     INT NOT NULL,           -- 99991231 = belum kembali
  status_pinjam      VARCHAR(12) NOT NULL,
  jumlah_perpanjangan INT NOT NULL,
  lama_pinjam_hari   INT NULL,               -- hanya bila sudah kembali
  hari_terlambat     INT NULL,               -- hanya bila sudah kembali
  denda              DECIMAL(10,2) NOT NULL,
  is_kembali         TINYINT NOT NULL,
  is_terlambat       TINYINT NOT NULL,
  is_terbuka         TINYINT NOT NULL,
  is_hilang          TINYINT NOT NULL,
  jumlah_pinjam      TINYINT NOT NULL DEFAULT 1,
  batch_id           INT NOT NULL,           -- batch terakhir yang menyentuh baris ini
  KEY (sk_tgl_pinjam), KEY (sk_anggota), KEY (sk_buku)
) CHARACTER SET utf8mb4;
