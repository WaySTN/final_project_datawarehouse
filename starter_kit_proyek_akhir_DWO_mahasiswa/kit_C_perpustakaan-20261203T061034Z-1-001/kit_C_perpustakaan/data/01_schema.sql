-- Studi Kasus C — Perpustakaan: siklus peminjaman (accumulating snapshot)
-- DATA SIMULASI / SIMULATED DATA — generated with a fixed seed; not real records.
-- Tested on MariaDB 10.x (MySQL-compatible) and PostgreSQL 18.


CREATE TABLE subjek (
  id_subjek INT PRIMARY KEY,
  kode_ddc VARCHAR(5) NOT NULL,
  nama_subjek VARCHAR(40) NOT NULL
);
CREATE TABLE buku (
  id_buku INT PRIMARY KEY,
  isbn VARCHAR(17),
  judul VARCHAR(120) NOT NULL,
  pengarang VARCHAR(80),
  tahun_terbit INT,
  id_subjek INT NOT NULL REFERENCES subjek(id_subjek),
  bahasa VARCHAR(12) NOT NULL
);
CREATE TABLE eksemplar (
  id_eksemplar INT PRIMARY KEY,
  barcode VARCHAR(14) NOT NULL UNIQUE,
  id_buku INT NOT NULL REFERENCES buku(id_buku),
  lokasi VARCHAR(40) NOT NULL,
  status_eksemplar VARCHAR(12) NOT NULL,   -- Tersedia / Dipinjam / Hilang
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE anggota (
  id_anggota INT PRIMARY KEY,
  no_anggota VARCHAR(14) NOT NULL UNIQUE,
  jenis_anggota VARCHAR(12) NOT NULL,      -- Mahasiswa / Dosen / Tendik
  fakultas VARCHAR(40),
  prodi VARCHAR(40),
  angkatan INT,
  status_anggota VARCHAR(10) NOT NULL,     -- Aktif / Cuti / Lulus
  updated_at TIMESTAMP NOT NULL
);
CREATE TABLE peminjaman (
  id_pinjam INT PRIMARY KEY,
  id_eksemplar INT NOT NULL REFERENCES eksemplar(id_eksemplar),
  id_anggota INT NOT NULL REFERENCES anggota(id_anggota),
  tgl_pinjam DATE NOT NULL,
  tgl_jatuh_tempo DATE NOT NULL,           -- changes when the loan is extended
  jumlah_perpanjangan INT NOT NULL,
  tgl_kembali DATE,                        -- NULL while the loan is open
  denda DECIMAL(10,2) NOT NULL,
  status_pinjam VARCHAR(12) NOT NULL,      -- Dipinjam / Kembali / Hilang
  updated_at TIMESTAMP NOT NULL
);

