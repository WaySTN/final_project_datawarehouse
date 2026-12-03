-- Studi Kasus B — Klinik Pratama: pemakaian & stok obat (transaction + periodic snapshot)
-- DATA SIMULASI / SIMULATED DATA — generated with a fixed seed; not real records.
-- Tested on MariaDB 10.x (MySQL-compatible) and PostgreSQL 18.


CREATE TABLE klinik (
  id_klinik INT PRIMARY KEY,
  nama_klinik VARCHAR(60) NOT NULL,
  kecamatan VARCHAR(40) NOT NULL,
  kota VARCHAR(40) NOT NULL
);
CREATE TABLE kelas_terapi (
  id_kelas INT PRIMARY KEY,
  nama_kelas VARCHAR(40) NOT NULL
);
CREATE TABLE golongan_obat (
  id_golongan INT PRIMARY KEY,
  nama_golongan VARCHAR(40) NOT NULL       -- Obat Bebas / Bebas Terbatas / Keras
);
CREATE TABLE obat (
  id_obat INT PRIMARY KEY,
  kode_obat VARCHAR(12) NOT NULL UNIQUE,
  nama_obat VARCHAR(80) NOT NULL,
  bentuk VARCHAR(20) NOT NULL,
  satuan VARCHAR(10) NOT NULL,
  id_kelas INT NOT NULL REFERENCES kelas_terapi(id_kelas),
  id_golongan INT NOT NULL REFERENCES golongan_obat(id_golongan),
  harga_satuan DECIMAL(10,2) NOT NULL,
  stok_minimum INT NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE pasien (
  id_pasien INT PRIMARY KEY,
  kode_pasien VARCHAR(16) NOT NULL UNIQUE, -- pseudonym; no names are stored in this dataset
  tahun_lahir INT NOT NULL,
  jenis_kelamin CHAR(1) NOT NULL,
  kecamatan VARCHAR(40),
  jenis_pembayaran VARCHAR(10) NOT NULL,  -- Umum / BPJS
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE kunjungan (
  id_kunjungan INT PRIMARY KEY,
  tgl_kunjungan TIMESTAMP NOT NULL,
  id_pasien INT NOT NULL REFERENCES pasien(id_pasien),
  id_klinik INT NOT NULL REFERENCES klinik(id_klinik),
  poli VARCHAR(20) NOT NULL,
  kode_dokter VARCHAR(10),
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE resep_detail (
  id_resep_detail INT PRIMARY KEY,
  id_kunjungan INT NOT NULL REFERENCES kunjungan(id_kunjungan),
  id_obat INT NOT NULL REFERENCES obat(id_obat),
  qty INT NOT NULL,
  harga_satuan DECIMAL(10,2) NOT NULL
);
CREATE TABLE stok_awal (
  id_klinik INT NOT NULL REFERENCES klinik(id_klinik),
  id_obat INT NOT NULL REFERENCES obat(id_obat),
  tgl_saldo DATE NOT NULL,
  qty INT NOT NULL,
  PRIMARY KEY (id_klinik, id_obat)
);
CREATE TABLE mutasi_stok (
  id_mutasi INT PRIMARY KEY,
  tgl_mutasi DATE NOT NULL,
  id_klinik INT NOT NULL REFERENCES klinik(id_klinik),
  id_obat INT NOT NULL REFERENCES obat(id_obat),
  jenis_mutasi VARCHAR(12) NOT NULL,       -- MASUK / KELUAR / PENYESUAIAN / KADALUARSA
  qty INT NOT NULL,                        -- signed: + in, - out
  id_resep_detail INT,                     -- filled for KELUAR from prescriptions
  keterangan VARCHAR(80),
  updated_at TIMESTAMP NOT NULL
);

