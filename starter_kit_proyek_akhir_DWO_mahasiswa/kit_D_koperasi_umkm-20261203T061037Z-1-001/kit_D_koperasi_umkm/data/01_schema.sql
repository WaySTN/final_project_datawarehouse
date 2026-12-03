-- Studi Kasus D — Koperasi UMKM Kriya: penjualan & retur (two facts, drill-across)
-- DATA SIMULASI / SIMULATED DATA — generated with a fixed seed; not real records.
-- Tested on MariaDB 10.x (MySQL-compatible) and PostgreSQL 18.


CREATE TABLE pengrajin (
  id_pengrajin INT PRIMARY KEY,
  nama_usaha VARCHAR(60) NOT NULL,
  kota VARCHAR(40) NOT NULL,
  tgl_bergabung DATE NOT NULL
);
CREATE TABLE kategori_produk (
  id_kategori INT PRIMARY KEY,
  nama_kategori VARCHAR(40) NOT NULL
);
CREATE TABLE produk (
  id_produk INT PRIMARY KEY,
  sku VARCHAR(12) NOT NULL UNIQUE,
  nama_produk VARCHAR(80) NOT NULL,
  id_kategori INT NOT NULL REFERENCES kategori_produk(id_kategori),
  id_pengrajin INT NOT NULL REFERENCES pengrajin(id_pengrajin),
  harga_jual DECIMAL(12,2) NOT NULL,
  hpp DECIMAL(12,2) NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE channel (
  id_channel INT PRIMARY KEY,
  nama_channel VARCHAR(30) NOT NULL
);
CREATE TABLE pelanggan (
  id_pelanggan INT PRIMARY KEY,
  nama_pelanggan VARCHAR(60) NOT NULL,
  tipe_pelanggan VARCHAR(12) NOT NULL,     -- Reseller / Retail
  kota VARCHAR(40),
  provinsi VARCHAR(40),
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE pesanan (
  id_pesanan INT PRIMARY KEY,
  no_pesanan VARCHAR(20) NOT NULL UNIQUE,
  tgl_pesanan TIMESTAMP NOT NULL,
  id_pelanggan INT NOT NULL REFERENCES pelanggan(id_pelanggan),
  id_channel INT NOT NULL REFERENCES channel(id_channel),
  status_pesanan VARCHAR(10) NOT NULL,     -- Selesai / Batal
  ongkir DECIMAL(10,2) NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE pesanan_detail (
  id_detail INT PRIMARY KEY,
  id_pesanan INT NOT NULL REFERENCES pesanan(id_pesanan),
  id_produk INT NOT NULL REFERENCES produk(id_produk),
  qty INT NOT NULL,
  harga_satuan DECIMAL(12,2) NOT NULL,
  diskon DECIMAL(12,2)                     -- NULL = no discount
);
CREATE TABLE retur (
  id_retur INT PRIMARY KEY,
  no_retur VARCHAR(20) NOT NULL UNIQUE,
  tgl_retur TIMESTAMP NOT NULL,
  id_detail INT NOT NULL REFERENCES pesanan_detail(id_detail),
  qty_retur INT NOT NULL,
  alasan VARCHAR(30) NOT NULL,             -- Cacat / Salah Kirim / Tidak Sesuai Foto
  updated_at TIMESTAMP NOT NULL
);

