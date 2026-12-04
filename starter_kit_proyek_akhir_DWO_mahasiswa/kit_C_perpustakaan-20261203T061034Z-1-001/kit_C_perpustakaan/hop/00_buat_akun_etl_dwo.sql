-- Membuat akun ETL khusus sesuai prinsip Least Privilege (Modul DWO P11 hal. 16-17).
-- Jalankan sekali sebagai root sebelum menjalankan workflow Apache Hop (hop/etl_full_load.hwf).
-- Akun etl_dwo hanya memiliki hak SELECT pada perpus_oltp dan hak baca/tulis pada perpus_dw
-- (tidak memakai root dan terpisah dari akun baca-saja cube_ro).

CREATE USER IF NOT EXISTS 'etl_dwo'@'localhost' IDENTIFIED WITH mysql_native_password BY 'etl_dwo_123';
CREATE USER IF NOT EXISTS 'etl_dwo'@'127.0.0.1' IDENTIFIED WITH mysql_native_password BY 'etl_dwo_123';
ALTER USER 'etl_dwo'@'localhost' IDENTIFIED WITH mysql_native_password BY 'etl_dwo_123';
ALTER USER 'etl_dwo'@'127.0.0.1' IDENTIFIED WITH mysql_native_password BY 'etl_dwo_123';

GRANT SELECT ON perpus_oltp.* TO 'etl_dwo'@'localhost', 'etl_dwo'@'127.0.0.1';
GRANT SELECT, INSERT, UPDATE, DELETE, DROP ON perpus_dw.* TO 'etl_dwo'@'localhost', 'etl_dwo'@'127.0.0.1';
FLUSH PRIVILEGES;
