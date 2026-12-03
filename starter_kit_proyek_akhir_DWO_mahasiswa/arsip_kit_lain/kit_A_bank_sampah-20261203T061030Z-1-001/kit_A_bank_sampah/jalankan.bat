@echo off
setlocal
REM ===== Atur sesuai komputer Anda =====
set MYSQL=mysql
REM Contoh XAMPP:  set MYSQL=C:\xampp\mysql\bin\mysql.exe
set MYSQL_USER=root
set MYSQL_PASS=
REM =====================================
set OLTP=banksampah_oltp
set DW=banksampah_dw
set PASSOPT=
if not "%MYSQL_PASS%"=="" set PASSOPT=-p%MYSQL_PASS%
set M="%MYSQL%" -u%MYSQL_USER% %PASSOPT% --default-character-set=utf8mb4

if /i "%~1"=="siapkan" goto siapkan
if /i "%~1"=="full" goto full
if /i "%~1"=="delta" goto delta
if /i "%~1"=="inc1" goto inc1
if /i "%~1"=="inc2" goto inc2
if /i "%~1"=="cek" goto cek
if /i "%~1"=="semua" goto semua
echo Pemakaian: jalankan.bat [siapkan ^| full ^| delta ^| inc1 ^| inc2 ^| cek ^| semua]
goto :eof

:siapkan
echo [siapkan] membuat ulang %OLTP% dan %DW%, memuat data Agustus-Oktober...
%M% < sql\00_buat_database.sql || goto gagal
%M% %OLTP% < data\01_schema.sql || goto gagal
%M% %OLTP% < data\02_seed_aug_oct.sql || goto gagal
%M% %DW% < sql\10_dw_schema.sql || goto gagal
%M% %DW% < sql\11_dim_tanggal.sql || goto gagal
%M% %DW% < sql\12_etl_batch.sql || goto gagal
echo [siapkan] selesai.
goto :eof

:full
%M% %DW% < sql\20_jendela_full.sql || goto gagal
%M% -t %DW% < sql\30_etl.sql || goto gagal
goto :eof

:delta
echo [delta] memuat data 1-15 November ke %OLTP% ...
%M% %OLTP% < data\03_delta_nov.sql || goto gagal
goto :eof

:inc1
%M% %DW% < sql\21_jendela_inc1.sql || goto gagal
%M% -t %DW% < sql\30_etl.sql || goto gagal
goto :eof

:inc2
%M% %DW% < sql\22_jendela_inc2.sql || goto gagal
%M% -t %DW% < sql\30_etl.sql || goto gagal
goto :eof

:cek
%M% -t %DW% < sql\40_cek.sql || goto gagal
goto :eof

:semua
call "%~f0" siapkan || goto gagal
call "%~f0" full || goto gagal
call "%~f0" cek
call "%~f0" delta || goto gagal
call "%~f0" inc1 || goto gagal
call "%~f0" inc2 || goto gagal
call "%~f0" cek
goto :eof

:gagal
echo GAGAL. Periksa pesan galat di atas (nama database, user/password MySQL, atau isi skrip).
exit /b 1
