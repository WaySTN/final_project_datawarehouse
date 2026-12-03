# Starter kit Proyek Akhir DWO — Kasus C: Perpustakaan kampus

**DATA SIMULASI** — nama orang, usaha, dan lembaga fiktif.

Kit ini sudah berisi data warehouse, ETL, model OLAP, dan dashboard yang **langsung bisa dijalankan**.
Tugas kalian: menjalankan seluruh alur, menyelesaikan **3 TODO**, memeriksa angka, dan menjawab pertanyaan bisnis di
`LEMBAR_HASIL.md`. Perkiraan waktu: **±1 jam 45 menit** (belum termasuk instalasi perangkat lunak).

## Sebelum kelas (instalasi, ±15 menit, cukup sekali)

1. MySQL 8 atau XAMPP (MariaDB) berjalan di port 3306.
2. Node.js 20 atau lebih baru (untuk Cube dan server dashboard).
3. Di folder `cube/`: salin `.env.example` menjadi `.env`, lalu jalankan `npm install`.
   Alternatif tanpa Node: Docker → `docker compose up -d` di folder `cube/`.
4. Windows: buka `jalankan.bat`, isi `MYSQL` (mis. `C:\xampp\mysql\bin\mysql.exe`) dan password root bila ada.
   Linux/macOS: `chmod +x jalankan.sh`, password lewat variabel `MYSQL_PASS`.

## Isi kit

| Folder / berkas | Isi |
|---|---|
| `data/` | Database operasional (OLTP): skema, data Agu–Okt, data baru 1–15 Nov |
| `sql/00…12` (+ `01` khusus MySQL 8) | Membuat database `perpus_oltp` dan `perpus_dw`, akun `cube_ro`, star schema, dimensi tanggal, tabel kendali ETL |
| `sql/20…22` | Jendela ETL: full load, Jendela I (1–10 Nov), Jendela II (11–15 Nov) |
| `sql/30_etl.sql` | ETL lengkap: dimensi SCD 1 & 2, inferred member, fakta. **Ada TODO-C1.** |
| `sql/40_cek.sql` | Rekonsiliasi OLTP vs DW (OK / BEDA) |
| `cube/` | Model OLAP Cube Core (`model/cubes/model.yml`, **ada TODO-C2**), `.env.example`, `docker-compose.yml` |
| `web/` | Dashboard Chart.js. Semua isi diatur di `web/config.js` (**ada TODO-C3**) |
| `cube/tools/` | Pembuat dan penguji JWT (bonus keamanan) |

Fakta di kasus ini: fact_peminjaman (accumulating snapshot).

## Langkah pengerjaan (±105 menit)

| No | Langkah | Perintah | Waktu |
|---|---|---|---|
| 1 | Siapkan database dan full load, lalu cek (semua OK) | `jalankan siapkan`, `full`, `cek` | 5′ |
| 2 | Muat data November, jalankan Jendela I dan II, cek — akan ada **BEDA** | `jalankan delta`, `inc1`, `inc2`, `cek` | 10′ |
| 3 | **TODO-C1** di `sql/30_etl.sql`: perbarui baris peminjaman lama yang berubah (upsert), bukan diabaikan. Lalu jalankan `jalankan semua` sampai cek terakhir semua OK | edit SQL | 15′ |
| 4 | Uji idempotent: jalankan `inc2` sekali lagi, lalu `cek`. Angka tidak boleh berubah | `jalankan inc2`, `cek` | 5′ |
| 5 | Jalankan Cube, buka Playground http://localhost:4000, lakukan 5 operasi OLAP | `cd cube` → `npm run cube` | 20′ |
| 6 | **TODO-C2** di `cube/model/cubes/model.yml`: measure non-aditif `persen_terlambat` (Cube memuat ulang otomatis) | edit YAML | 10′ |
| 7 | Jalankan dashboard (terminal kedua), buka http://localhost:8088 | `cd cube` → `npm run web` | 5′ |
| 8 | **TODO-C3** di `web/config.js`: KPI "Pengembalian terlambat" dan grafik "Peminjaman per prodi (10 teratas)". Muat ulang halaman | edit JS | 15′ |
| 9 | Isi `LEMBAR_HASIL.md`: angka cek, 5 operasi OLAP, jawaban pertanyaan bisnis | — | 15′ |

Windows: `jalankan.bat siapkan`. Linux/macOS: `./jalankan.sh siapkan`. Perintah `jalankan semua` menjalankan seluruh langkah ETL (siapkan → full → cek → delta → inc1 → inc2 → cek) sekaligus.

Hal yang diuji oleh data November: 70 peminjaman lama berubah (dikembalikan, diperpanjang, hilang), 6 mahasiswa lulus dan 1 pindah prodi (SCD 2).

## Bonus (bila waktu tersisa)

- **Keamanan:** ubah `cube/.env` ke mode produksi (lihat komentar di dalamnya), jalankan ulang Cube, lalu `npm run uji-token`
  (harus 403/403/403/200). Isi `token` di `web/config.js` dengan hasil `npm run token`.
- **Apache Hop:** buat workflow Hop dengan action *SQL script* yang menjalankan `20_jendela_full.sql` lalu `30_etl.sql`
  memakai koneksi MySQL ke `perpus_dw`, untuk menggantikan `jalankan full`.
- **Pre-aggregation:** tambahkan satu `rollup` di model Cube (butuh Cube Store; lihat materi P13).

## Bila ada masalah

- `ERROR 1045 Access denied`: user/password MySQL di `jalankan.bat` atau `MYSQL_PASS` salah.
- Cube gagal terhubung dengan pesan `ER_NOT_SUPPORTED_AUTH_MODE` (MySQL 8): jalankan `sql/01_khusus_mysql8.sql` sebagai root
  (baca komentar di dalamnya untuk MySQL 8.4 ke atas). XAMPP/MariaDB tidak mengalami masalah ini.
- Huruf aneh seperti `â€”`: pastikan memakai `jalankan.bat/sh` (sudah memakai `--default-character-set=utf8mb4`).
- Kartu dashboard berisi pesan merah: measure/dimensi di `config.js` belum ada di model Cube (biasanya karena TODO-C2 belum selesai) atau Cube belum berjalan.
- Dashboard kosong saat dibuka dengan klik dua kali `index.html`: buka lewat `npm run web` (http://localhost:8088), bukan sebagai berkas.
