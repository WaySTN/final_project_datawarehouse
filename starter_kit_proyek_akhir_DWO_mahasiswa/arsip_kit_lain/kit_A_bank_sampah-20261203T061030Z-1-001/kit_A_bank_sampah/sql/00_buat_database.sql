-- Membuat ulang database OLTP dan DW untuk kasus ini, serta akun baca-saja untuk Cube.
-- PERHATIAN: database banksampah_oltp dan banksampah_dw akan DIHAPUS lalu dibuat ulang.
DROP DATABASE IF EXISTS banksampah_oltp;
DROP DATABASE IF EXISTS banksampah_dw;
CREATE DATABASE banksampah_oltp CHARACTER SET utf8mb4;
CREATE DATABASE banksampah_dw CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'cube_ro'@'localhost' IDENTIFIED BY 'cube_ro_123';
CREATE USER IF NOT EXISTS 'cube_ro'@'%' IDENTIFIED BY 'cube_ro_123';
GRANT SELECT ON banksampah_dw.* TO 'cube_ro'@'localhost';
GRANT SELECT ON banksampah_dw.* TO 'cube_ro'@'%';
FLUSH PRIVILEGES;
