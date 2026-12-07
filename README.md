# Proyek Akhir Data Warehouse & OLAP (SI231133) — Kelompok 5
**Studi Kasus C: Perpustakaan Kampus**  
*Program Studi Sistem Informasi · Fakultas Ilmu Komputer · UPN "Veteran" Jawa Timur*

> **Catatan:** Seluruh data pada proyek ini (anggota, buku, prodi, dan transaksi periode 1 Agustus – 15 November 2026) merupakan **DATA SIMULASI** untuk keperluan pembelajaran.

Repositori ini berisi implementasi lengkap **Studi Kasus C (`kit_C_perpustakaan`)**:
- **TODO-C1 (`sql/30_etl.sql`):** Upsert *Accumulating Snapshot* (`ON DUPLICATE KEY UPDATE` untuk 12 kolom mutabel, menjaga 4 kolom historis SCD Type 2).
- **TODO-C2 (`cube/model/cubes/model.yml`):** Measure non-aditif (*Algebraic*) `persen_terlambat` dengan `type: number` dan pengaman `NULLIF`.
- **TODO-C3 (`web/config.js`):** Kartu KPI *Pengembalian terlambat (%)* dan grafik batang horizontal *Peminjaman per prodi (10 teratas)*.
- **Bonus 1 (Keamanan JWT):** Konfigurasi & uji token mode produksi (`npm run uji-token` → `403, 403, 403, 200`).
- **Bonus 2 (Apache Hop):** Workflow `hop/etl_full_load.hwf` menggunakan akun *least privilege* (`etl_dwo`), sandi parameter `${ETL_DWO_PASS}`, dan *failure path* (`Tulis log gagal → Abort`).

---

## Anggota Kelompok 5

| No | Nama Anggota | NPM | Peran Proyek DW |
| :-: | :--- | :-: | :--- |
| 1 | **Wahyu Setiawan** *(Ketua)* | 23082010142 | Project Lead |
| 2 | Amriza Saskirana I. H. P | 23082010096 | ETL Developer |
| 3 | Tahta Kharisma Tiwi S.P | 23082010130 | Data Modeller |
| 4 | Ahmad Fadhoil | 23082010144 | DBA / Operations |
| 5 | Lingga Dwi Alfarizi | 23082010146 | BI / Semantic Developer |
| 6 | M Ahnaf Zaki | 23082010147 | Business Analyst |
| 7 | Dinda Aisa Selvira | 23082010149 | QA / Data Steward |

---

## Struktur Folder Utama

```text
starter_kit_proyek_akhir_DWO_mahasiswa/
└── kit_C_perpustakaan-20261203T061034Z-1-001/
    └── kit_C_perpustakaan/
        ├── data/          # Skema OLTP & data simulasi (Agt–Okt + delta Nov)
        ├── sql/           # Skema DW, dim_tanggal, jendela ETL, 30_etl.sql, 40_cek.sql
        ├── cube/          # Model semantik OLAP Cube Core (model.yml, tools JWT, .env.example)
        ├── web/           # Dashboard interaktif Chart.js (config.js, app.js, index.html)
        ├── hop/           # Bonus 2: Proyek & workflow Apache Hop (etl_full_load.hwf)
        ├── screenshots/   # 11 tangkapan layar bukti CLI, 5 OLAP, Dashboard, & Bonus
        ├── jalankan.bat   # Otomatisasi ETL untuk Windows
        ├── jalankan.sh    # Otomatisasi ETL untuk Linux/macOS
        └── LEMBAR_HASIL.md
```

---

## Panduan Menjalankan di Laptop Anggota (Dari Clone sampai Dashboard Jalan)

### Prasyarat
Pastikan di laptop sudah terpasang:
1. **Git**
2. **MySQL 8 / MariaDB** (disarankan lewat **Laragon** atau **XAMPP**, berjalan di port `3306`)
3. **Node.js** versi 18+ (termasuk `npm`)

---

### Langkah 1 — Clone Repositori & Masuk ke Folder Kit C
Buka **PowerShell** (Windows) atau Terminal, lalu jalankan:

```powershell
git clone https://github.com/WaySTN/final_project_datawarehouse.git
cd final_project_datawarehouse\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan
```

---

### Langkah 2 — Nyalakan MySQL & Muat Database (`perpus_oltp` dan `perpus_dw`)
1. Buka **Laragon** (atau **XAMPP**) lalu klik **Start All** hingga layanan **MySQL** aktif.
2. *(Khusus pengguna XAMPP atau jika `mysql` belum masuk PATH / punya password)*:  
   Buka `jalankan.bat` dan sesuaikan baris `MYSQL=`, `MYSQL_USER=`, dan `MYSQL_PASS=`.
3. Jalankan seluruh alur setup + ETL (`siapkan → full → cek → delta → inc1 → inc2 → cek`) dengan satu perintah:
   ```powershell
   .\jalankan.bat semua
   ```
   *(Pengguna Linux/macOS dapat memakai `bash jalankan.sh semua`.)*
4. **Khusus MySQL 8** (agar user baca-saja `cube_ro` bisa login dari Cube Core tanpa error autentikasi):
   ```powershell
   cmd /c "mysql -u root < sql\01_khusus_mysql8.sql"
   ```
   *(Jika akun `root` MySQL memakai password, tambahkan `-p` setelah `-u root`.)*
5. **Verifikasi hasil:** Pada akhir output `.\jalankan.bat semua`, pastikan seluruh **6 pemeriksaan berstatus `OK`**:
   - Jumlah peminjaman: `629`
   - Masih dipinjam (terbuka): `97`
   - Sudah kembali: `528`
   - Kembali terlambat: `173`
   - Total denda (Rp): `3.069.000`
   - Anggota di dimensi (versi current): `220` (dengan 7 pasangan riwayat SCD Type 2 di tabel bawahnya)

---

### Langkah 3 — Siapkan Konfigurasi `cube/.env` & Install Dependensi Node.js
Karena `.env` dan `node_modules/` sengaja tidak disimpan di GitHub, setiap anggota perlu membuatnya sekali di laptop masing-masing:

```powershell
cd cube
Copy-Item .env.example .env
npm install
```

> **Troubleshooting (Khusus pengguna Node v24 / npm v12+):**  
> Jika saat menjalankan `npm run cube` muncul error `Unable to load @cubejs-backend/native`, jalankan perintah berikut sekali dari folder `cube/`:
> ```powershell
> .\node_modules\@cubejs-backend\native\scripts\post-installer.cmd
> node .\node_modules\@cubejs-backend\cubestore\bin\post-install
> ```

---

### Langkah 4 — Jalankan Cube Core & Dashboard Web (2 Terminal)

Buka **2 jendela/tab PowerShell terpisah** di dalam folder `kit_C_perpustakaan\cube`:

**Terminal 1 — Jalankan Mesin OLAP Cube Core (port `4000`):**
```powershell
npm run cube
```
*Tunggu hingga muncul `Cube API server is listening on 4000`. Biarkan terminal ini tetap terbuka.*

**Terminal 2 — Jalankan Server Dashboard Web (port `8088`):**
```powershell
npm run web
```
*Biarkan terminal ini tetap terbuka.*

---

### Langkah 5 — Buka di Browser
- **Cube Core Playground (OLAP):** http://localhost:4000
- **Dashboard Web Chart.js:** http://localhost:8088

> **Catatan Demo OLAP Playground (Cube Core 1.6.77):**  
> Saat mencoba filter **Drill-down** pada subjek `Karya Umum & Komputer`, gunakan operator **`starts with`** dengan nilai **`Karya Umum`** (hindari operator `equals` dengan karakter `&` karena kendala parsing URL hash pada Cube Playground v1.6.77).

---

## Opsional: Menguji 2 Fitur Bonus

### Bonus 1 — Keamanan JWT (Mode Produksi)
1. Hentikan `npm run cube` (`Ctrl + C`).
2. Di `cube/.env`, ubah sementara menjadi:
   ```env
   CUBEJS_DEV_MODE=false
   NODE_ENV=production
   CUBEJS_CACHE_AND_QUEUE_DRIVER=memory
   ```
3. Jalankan ulang `npm run cube` di Terminal 1, lalu di terminal lain (folder `cube/`) jalankan:
   ```powershell
   npm run uji-token
   ```
   Output yang benar: `403`, `403`, `403`, `200`. Setelah selesai, kembalikan `CUBEJS_DEV_MODE=true` bila ingin membuka Playground lagi.

### Bonus 2 — Workflow Apache Hop
1. Buat akun *least privilege* `etl_dwo` di MySQL sekali saja:
   ```powershell
   cmd /c "mysql -u root < hop\00_buat_akun_etl_dwo.sql"
   ```
2. Daftarkan folder `hop/` sebagai proyek Apache Hop (`kit_c_perpus`), lalu jalankan `hop/etl_full_load.hwf` lewat `hop-run.bat` dengan parameter `-p ETL_DWO_PASS=etl_dwo_123` (atau sandi salah untuk menguji jalur gagal → `exit code 1`).
3. Setelah menguji *full load* via Apache Hop, jalankan `.\jalankan.bat inc1` lalu `.\jalankan.bat inc2` agar DW kembali ke kondisi akhir `629` peminjaman (`6/6 OK`).
