-- Membuat ulang database OLTP dan DW untuk kasus ini, serta akun baca-saja untuk Cube.
-- PERHATIAN: database koperasi_oltp dan koperasi_dw akan DIHAPUS lalu dibuat ulang.
DROP DATABASE IF EXISTS koperasi_oltp;
DROP DATABASE IF EXISTS koperasi_dw;
CREATE DATABASE koperasi_oltp CHARACTER SET utf8mb4;
CREATE DATABASE koperasi_dw CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'cube_ro'@'localhost' IDENTIFIED BY 'cube_ro_123';
CREATE USER IF NOT EXISTS 'cube_ro'@'%' IDENTIFIED BY 'cube_ro_123';
GRANT SELECT ON koperasi_dw.* TO 'cube_ro'@'localhost';
GRANT SELECT ON koperasi_dw.* TO 'cube_ro'@'%';
FLUSH PRIVILEGES;
