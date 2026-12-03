-- Studi Kasus A — Bank Sampah (transaction fact)
-- DATA SIMULASI / SIMULATED DATA — generated with a fixed seed; not real records.
-- Tested on MariaDB 10.x (MySQL-compatible) and PostgreSQL 18.


CREATE TABLE unit_bank (
  id_unit INT PRIMARY KEY,
  nama_unit VARCHAR(60) NOT NULL,
  kelurahan VARCHAR(40) NOT NULL,
  kecamatan VARCHAR(40) NOT NULL,
  kota VARCHAR(40) NOT NULL
);
CREATE TABLE nasabah (
  id_nasabah INT PRIMARY KEY,
  no_nasabah VARCHAR(12) NOT NULL UNIQUE,
  nama VARCHAR(60) NOT NULL,
  jenis_nasabah VARCHAR(20) NOT NULL,      -- Rumah Tangga / Sekolah / UMKM
  id_unit INT NOT NULL REFERENCES unit_bank(id_unit),
  rt_rw VARCHAR(10),
  tgl_daftar DATE NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE kategori_sampah (
  id_kategori INT PRIMARY KEY,
  nama_kategori VARCHAR(40) NOT NULL
);
CREATE TABLE jenis_sampah (
  id_jenis INT PRIMARY KEY,
  nama_jenis VARCHAR(60) NOT NULL,
  id_kategori INT NOT NULL REFERENCES kategori_sampah(id_kategori),
  satuan VARCHAR(10) NOT NULL,
  harga_beli DECIMAL(10,2) NOT NULL,       -- current buying price per unit
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE setoran (
  id_setoran INT PRIMARY KEY,
  no_setoran VARCHAR(20) NOT NULL,         -- NOT unique: offline app may sync twice
  tgl_setoran TIMESTAMP NOT NULL,
  id_nasabah INT NOT NULL,                 -- no FK: registrations sync later than deposits
  id_unit INT NOT NULL REFERENCES unit_bank(id_unit),
  petugas VARCHAR(40),
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE setoran_detail (
  id_detail INT PRIMARY KEY,
  id_setoran INT NOT NULL REFERENCES setoran(id_setoran),
  id_jenis INT NOT NULL REFERENCES jenis_sampah(id_jenis),
  berat DECIMAL(8,2) NOT NULL,             -- negative = correction
  harga_per_satuan DECIMAL(10,2) NOT NULL, -- price at the time of deposit
  nilai DECIMAL(12,2) NOT NULL
);
CREATE TABLE penarikan (
  id_penarikan INT PRIMARY KEY,
  tgl_penarikan TIMESTAMP NOT NULL,
  id_nasabah INT NOT NULL,
  jumlah DECIMAL(12,2) NOT NULL,
  updated_at TIMESTAMP NOT NULL
);

