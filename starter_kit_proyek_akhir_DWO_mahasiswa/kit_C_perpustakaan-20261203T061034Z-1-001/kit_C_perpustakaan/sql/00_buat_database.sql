-- Membuat ulang database OLTP dan DW untuk kasus ini, serta akun baca-saja untuk Cube.
-- PERHATIAN: database perpus_oltp dan perpus_dw akan DIHAPUS lalu dibuat ulang.
DROP DATABASE IF EXISTS perpus_oltp;
DROP DATABASE IF EXISTS perpus_dw;
CREATE DATABASE perpus_oltp CHARACTER SET utf8mb4;
CREATE DATABASE perpus_dw CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'cube_ro'@'localhost' IDENTIFIED BY 'cube_ro_123';
CREATE USER IF NOT EXISTS 'cube_ro'@'%' IDENTIFIED BY 'cube_ro_123';
GRANT SELECT ON perpus_dw.* TO 'cube_ro'@'localhost';
GRANT SELECT ON perpus_dw.* TO 'cube_ro'@'%';
FLUSH PRIVILEGES;
