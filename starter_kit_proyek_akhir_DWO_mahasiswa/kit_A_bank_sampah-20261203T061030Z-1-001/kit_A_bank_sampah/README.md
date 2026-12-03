# Starter kit Proyek Akhir DWO — Kasus A: Bank Sampah Induk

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
| `sql/00…12` (+ `01` khusus MySQL 8) | Membuat database `banksampah_oltp` dan `banksampah_dw`, akun `cube_ro`, star schema, dimensi tanggal, tabel kendali ETL |
| `sql/20…22` | Jendela ETL: full load, Jendela I (1–10 Nov), Jendela II (11–15 Nov) |
| `sql/30_etl.sql` | ETL lengkap: dimensi SCD 1 & 2, inferred member, fakta. **Ada TODO-A1.** |
| `sql/40_cek.sql` | Rekonsiliasi OLTP vs DW (OK / BEDA) |
| `cube/` | Model OLAP Cube Core (`model/cubes/model.yml`, **ada TODO-A2**), `.env.example`, `docker-compose.yml` |
| `web/` | Dashboard Chart.js. Semua isi diatur di `web/config.js` (**ada TODO-A3**) |
| `cube/tools/` | Pembuat dan penguji JWT (bonus keamanan) |

Fakta di kasus ini: fact_setoran (transaksi) + fact_penarikan.

## Langkah pengerjaan (±105 menit)

| No | Langkah | Perintah | Waktu |
|---|---|---|---|
| 1 | Siapkan database dan full load | `jalankan siapkan` lalu `jalankan full` | 5′ |
| 2 | Cek rekonsiliasi — akan ada **BEDA** | `jalankan cek` | 5′ |
| 3 | **TODO-A1** di `sql/30_etl.sql`: buang data dobel (nomor setoran yang tersinkron dua kali). Lalu ulangi `siapkan`, `full`, `cek` sampai semua OK | edit SQL | 15′ |
| 4 | Muat data November, jalankan Jendela I dan II, lalu cek (semua OK) | `jalankan delta`, `inc1`, `inc2`, `cek` | 10′ |
| 5 | Uji idempotent: jalankan `inc2` sekali lagi, lalu `cek`. Angka tidak boleh berubah | `jalankan inc2`, `cek` | 5′ |
| 6 | Jalankan Cube, buka Playground http://localhost:4000, lakukan 5 operasi OLAP | `cd cube` → `npm run cube` | 20′ |
| 7 | **TODO-A2** di `cube/model/cubes/model.yml`: measure non-aditif `rata_kg_per_setoran` (Cube memuat ulang otomatis) | edit YAML | 10′ |
| 8 | Jalankan dashboard (terminal kedua), buka http://localhost:8088 | `cd cube` → `npm run web` | 5′ |
| 9 | **TODO-A3** di `web/config.js`: KPI "Rata-rata kg per setoran" dan grafik "Setoran vs penarikan per bulan" (dua fakta). Muat ulang halaman | edit JS | 15′ |
| 10 | Isi `LEMBAR_HASIL.md`: angka cek, 5 operasi OLAP, jawaban pertanyaan bisnis | — | 15′ |

Windows: `jalankan.bat siapkan`. Linux/macOS: `./jalankan.sh siapkan`. Perintah `jalankan semua` menjalankan seluruh langkah ETL (siapkan → full → cek → delta → inc1 → inc2 → cek) sekaligus.

Hal yang diuji oleh data November: nasabah pindah unit dan jenis sampah pindah kategori (SCD 2), nasabah yang menyetor sebelum terdaftar (inferred member), setoran Oktober yang baru tersinkron November.

## Bonus (bila waktu tersisa)

- **Keamanan:** ubah `cube/.env` ke mode produksi (lihat komentar di dalamnya), jalankan ulang Cube, lalu `npm run uji-token`
  (harus 403/403/403/200). Isi `token` di `web/config.js` dengan hasil `npm run token`.
- **Apache Hop:** buat workflow Hop dengan action *SQL script* yang menjalankan `20_jendela_full.sql` lalu `30_etl.sql`
  memakai koneksi MySQL ke `banksampah_dw`, untuk menggantikan `jalankan full`.
- **Pre-aggregation:** tambahkan satu `rollup` di model Cube (butuh Cube Store; lihat materi P13).

## Bila ada masalah

- `ERROR 1045 Access denied`: user/password MySQL di `jalankan.bat` atau `MYSQL_PASS` salah.
- Cube gagal terhubung dengan pesan `ER_NOT_SUPPORTED_AUTH_MODE` (MySQL 8): jalankan `sql/01_khusus_mysql8.sql` sebagai root
  (baca komentar di dalamnya untuk MySQL 8.4 ke atas). XAMPP/MariaDB tidak mengalami masalah ini.
- Huruf aneh seperti `â€”`: pastikan memakai `jalankan.bat/sh` (sudah memakai `--default-character-set=utf8mb4`).
- Kartu dashboard berisi pesan merah: measure/dimensi di `config.js` belum ada di model Cube (biasanya karena TODO-A2 belum selesai) atau Cube belum berjalan.
- Dashboard kosong saat dibuka dengan klik dua kali `index.html`: buka lewat `npm run web` (http://localhost:8088), bukan sebagai berkas.
