-- HANYA untuk MySQL 8.0 (tidak perlu untuk XAMPP/MariaDB).
-- Driver MySQL milik Cube belum mendukung metode login bawaan MySQL 8 (caching_sha2_password),
-- sehingga Cube gagal terhubung dengan pesan ER_NOT_SUPPORTED_AUTH_MODE. Jalankan sekali sebagai root:
ALTER USER 'cube_ro'@'localhost' IDENTIFIED WITH mysql_native_password BY 'cube_ro_123';
ALTER USER 'cube_ro'@'%' IDENTIFIED WITH mysql_native_password BY 'cube_ro_123';
-- MySQL 8.4 ke atas: plugin mysql_native_password nonaktif secara default. Tambahkan
--   mysql_native_password=ON  di bagian [mysqld] pada my.ini / my.cnf, restart MySQL, lalu jalankan file ini.
