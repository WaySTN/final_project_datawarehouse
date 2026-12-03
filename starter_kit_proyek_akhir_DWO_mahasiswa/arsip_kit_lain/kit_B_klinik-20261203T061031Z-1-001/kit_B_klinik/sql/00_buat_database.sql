-- Membuat ulang database OLTP dan DW untuk kasus ini, serta akun baca-saja untuk Cube.
-- PERHATIAN: database klinik_oltp dan klinik_dw akan DIHAPUS lalu dibuat ulang.
DROP DATABASE IF EXISTS klinik_oltp;
DROP DATABASE IF EXISTS klinik_dw;
CREATE DATABASE klinik_oltp CHARACTER SET utf8mb4;
CREATE DATABASE klinik_dw CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'cube_ro'@'localhost' IDENTIFIED BY 'cube_ro_123';
CREATE USER IF NOT EXISTS 'cube_ro'@'%' IDENTIFIED BY 'cube_ro_123';
GRANT SELECT ON klinik_dw.* TO 'cube_ro'@'localhost';
GRANT SELECT ON klinik_dw.* TO 'cube_ro'@'%';
FLUSH PRIVILEGES;
