# Panduan Presentasi, Demo Langsung (10 Menit), dan Bank Q&A Silang
**Kelompok 5 · Studi Kasus C: Perpustakaan Kampus · Mata Kuliah Data Warehouse & OLAP (SI231133)**  
*Program Studi Sistem Informasi · Fakultas Ilmu Komputer · UPN "Veteran" Jawa Timur*

> **Catatan Penting (Panduan Proyek hal. 12):** Durasi demo dan presentasi adalah **10 menit** (diikuti tanya-jawab). Dosen penguji dapat mengajukan pertanyaan silang kepada **anggota mana pun mengenai bagian yang dikerjakan anggota lain**, sehingga seluruh 7 anggota wajib memahami alur proyek dari hulu (ETL) hingga hilir (Dashboard & Keamanan).

---

## 1. Susunan Tim & Pemetaan 7 Peran Resmi DW (Kimball P12 & RACI P14)

| Urutan Tampil | Nama Anggota | NPM | Peran Resmi DW | Alokasi Waktu | Fokus Utama Presentasi & Demo |
| :---: | :--- | :---: | :--- | :---: | :--- |
| 1 | **Wahyu Setiawan** *(Ketua)* | 23082010142 | Project Lead | `00:00 – 01:15` (75 dtk) | Pembukaan, Studi Kasus C (DATA SIMULASI), 7 peran RACI & arsitektur end-to-end |
| 2 | **Tahta Kharisma Tiwi S.P** | 23082010130 | Data Modeller | `01:15 – 02:30` (75 dtk) | Star Schema (`fact_peminjaman` Accumulating Snapshot, `dim_tanggal` 99991231, SCD 1 vs SCD 2) |
| 3 | **Amriza Saskirana I. H. P** | 23082010096 | ETL Developer | `02:30 – 04:15` (105 dtk) | **Live CLI:** TODO-C1 (`ON DUPLICATE KEY UPDATE`), analisis 629 baris, idempotensi, & **Bonus 2 Apache Hop** |
| 4 | **Ahmad Fadhoil** | 23082010144 | DBA / Operations | `04:15 – 05:30` (75 dtk) | Desain fisik RDBMS, *least privilege* (`etl_dwo` vs `cube_ro`), & **Bonus 1 Keamanan JWT Mode Produksi** |
| 5 | **Lingga Dwi Alfarizi** | 23082010146 | BI / Semantic Developer | `05:30 – 07:15` (105 dtk) | **Live Browser:** TODO-C2 (`persen_terlambat` Algebraic), OLAP di Playground, & TODO-C3 Dashboard + drill-down |
| 6 | **M Ahnaf Zaki** | 23082010147 | Business Analyst | `07:15 – 08:45` (90 dtk) | 4 jawaban pertanyaan bisnis + 2 analisis pelengkap (Sastra 0 pinjam) & rekomendasi bagi pengelola |
| 7 | **Dinda Aisa Selvira** | 23082010149 | QA / Data Steward | `08:45 – 10:00` (75 dtk) | Validasi independen V0–V5, bukti SCD 2 *as it was*, saksi kedua Cube, & 6 poin Test Checklist (+ penutup Ketua) |

---

## 2. Checklist Persiapan 5 Menit Sebelum Maju (Pre-Demo Runbook)

Lakukan seluruh langkah berikut **sebelum giliran Kelompok 5 dipanggil** agar demo 10 menit berjalan mulus tanpa hambatan:

### A. Pastikan MySQL & Posisi Data Akhir (629 Baris, 6/6 OK)
1. Buka **Laragon** → pastikan layanan **MySQL 8.0.30** berstatus **Running** (port `3306`).
2. Pastikan `cube/.env` berada pada **Mode Dev** (`CUBEJS_DEV_MODE=true`) agar Cube Playground aktif.

### B. Buka 3 Jendela Terminal PowerShell

**Terminal 1 — Jalankan Cube Core (biarkan tetap menyala):**
```powershell
cd "C:\laragon\www\final_project_dwo\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan\cube"
npm run cube
```
*Tunggu hingga muncul pesan `Cube API server is listening on 4000`.*

**Terminal 2 — Jalankan Server Dashboard Web (biarkan tetap menyala):**
```powershell
cd "C:\laragon\www\final_project_dwo\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan\cube"
npm run web
```
*Tunggu hingga server web mendengarkan di `http://localhost:8088`.*

**Terminal 3 — Siaga untuk Demo ETL (`jalankan.bat`), Apache Hop, dan Cek:**
```powershell
cd "C:\laragon\www\final_project_dwo\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan"
.\jalankan.bat cek
```
*Verifikasi output menunjukkan tepat **6 baris `OK`** (`629`, `97`, `528`, `173`, `3069000`, `220`) dan **7 pasangan riwayat SCD 2**.*

### C. Siapkan 2 Tab Browser Chrome & 1 Editor Kode
- **Tab 1:** `http://localhost:4000` (Cube Core Playground — pastikan 6 cube muncul di panel kiri).
- **Tab 2:** `http://localhost:8088` (Dashboard Layanan Sirkulasi Perpustakaan — verifikasi 5 KPI: `629`, `97`, `16,6 hari`, `Rp 3.069.000`, `32,8 %`, badge `DATA SIMULASI`, serta grafik Top 10 Prodi di bawah).
- **Editor (VS Code):** Buka 4 berkas kunci di tab siap klik: `sql/30_etl.sql`, `cube/model/cubes/model.yml`, `web/config.js`, dan `hop/etl_full_load.hwf` (atau `hop/00_buat_akun_etl_dwo.sql`).

> **PERINGATAN KRUSIAL SAAT DEMO PLAYGROUND (Bug `&` pada Cube Playground 1.6.77):**  
> Saat mendemokan operasi **Drill-down** pada subjek `Karya Umum & Komputer`, **JANGAN** memakai operator filter `equals` dengan nilai `Karya Umum & Komputer` karena karakter ampersand (`&`) pada URL hash Playground 1.6.77 memicu galat `JSON.parse`. Gunakan operator **`starts with`** dengan nilai **`Karya Umum`** — hasilnya 100% identik (16 judul, total 288 peminjaman) dan bebas error!

---

## 3. Naskah & Alur Demo Langsung Per Anggota (Tepat 10 Menit)

### [00:00 – 01:15] 1. Wahyu Setiawan — Project Lead (Ketua)
- **Tampilan layar:** Halaman sampul laporan / `LEMBAR_HASIL.md` bagian arsitektur & tabel RACI.
- **Poin bicara utama:**
  1. Salam pembuka, perkenalan Kelompok 5 (7 orang), dan ruang lingkup **Studi Kasus C — Perpustakaan Kampus** (*Perpustakaan Pusat* & *Ruang Baca FIK*, periode 1 Agustus – 15 November 2026). Tegaskan secara eksplisit bahwa seluruh angka merupakan **DATA SIMULASI**.
  2. Jelaskan alur arsitektur 4 lapis: `perpus_oltp` (5 tabel operasional MySQL) → **ETL Inkremental & Apache Hop** → `perpus_dw` (Star Schema) → **Cube Core 1.6.77** (lapisan semantik ROLAP + keamanan JWT) → **Dashboard Chart.js**.
  3. Soroti manajemen tim: 7 anggota dipetakan 1-ke-1 ke 7 peran resmi Kimball (Modul P12) dan Matriks RACI (Modul P14), menerapkan *Separation of Duties* (pengembang ETL & Dashboard diuji secara independen oleh QA).
- **Transisi:** *"Selanjutnya, desain Star Schema `perpus_dw` akan dijelaskan oleh Tahta selaku Data Modeller."*

### [01:15 – 02:30] 2. Tahta Kharisma Tiwi S.P — Data Modeller
- **Tampilan layar:** Tabel Star Schema di laporan atau berkas `sql/10_dw_schema.sql`.
- **Poin bicara utama:**
  1. **Tipe Fakta (`fact_peminjaman`):** *Accumulating Snapshot* — bukan *Transaction Fact* — dengan **grain 1 baris = 1 peminjaman** (`PRIMARY KEY id_pinjam`). Satu transaksi punya siklus hidup (pinjam → perpanjang → kembali/terlambat/hilang) sehingga baris fakta diperbarui di tempat (*in-place update*).
  2. **Role-Playing Date (`dim_tanggal`, 217 baris):** Smart key `YYYYMMDD` (1 Juli 2026 – 31 Jan 2027) ditambah 2 baris khusus: `0` (*Tidak diketahui*) dan **`99991231`** (*Belum terjadi*) untuk `sk_tgl_kembali` pinjaman terbuka agar FK tidak pernah `NULL` dan JOIN tidak menghilangkan baris.
  3. **Strategi Dimensi:** `dim_buku` (39 judul) & `dim_eksemplar` (129 eksemplar) menggunakan **SCD Type 1** (timpa langsung), sedangkan `dim_anggota` (220 aktif / 227 total baris) menggunakan **SCD Type 2** (`berlaku_dari`, `berlaku_sampai`, `is_current`) sehingga perubahan status lulus / pindah prodi tidak mengubah sejarah peminjaman lama.
- **Transisi:** *"Implementasi ETL inkremental TODO-C1 serta orkestrasi Apache Hop akan didemokan oleh Amriza selaku ETL Developer."*

### [02:30 – 04:15] 3. Amriza Saskirana I. H. P — ETL Developer *(LIVE DEMO TERMINAL)*
- **Tampilan layar:** Editor `sql/30_etl.sql` → pindah ke **Terminal 3**.
- **Aksi demo langsung:**
  1. Tunjukkan baris **TODO-C1** di `sql/30_etl.sql`: perubahan dari `INSERT IGNORE` menjadi `INSERT INTO fact_peminjaman ... ON DUPLICATE KEY UPDATE` untuk **12 kolom yang dapat berubah** (`sk_tgl_jatuh_tempo`, `sk_tgl_kembali`, `status_pinjam`, `jumlah_perpanjangan`, `lama_pinjam_hari`, `hari_terlambat`, `denda`, `is_kembali`, `is_terlambat`, `is_terbuka`, `is_hilang`, `batch_id`).
  2. Tekankan mengapa **4 kolom historis** (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) **TIDAK** ikut di-update: agar fakta lama tetap mengunci profil SCD 2 anggota pada saat meminjam (*as it was*).
  3. Jawab **pertanyaan analisis wajib**: sebelum perbaikan muncul **4 baris `BEDA`** setelah Jendela II karena `INSERT IGNORE` mengabaikan 70 peminjaman lama yang berubah di November (64 kembali + 6 perpanjang). Setelah upsert, baris fakta tetap tepat **`629 = 555 + 74`** (tidak bertambah 70 lagi) karena 70 perubahan memperbarui baris yang sudah ada.
  4. **Ketik live di Terminal 3:**
     ```powershell
     .\jalankan.bat inc2
     .\jalankan.bat cek
     ```
     Tunjukkan ke dosen: menjalankan ulang `inc2` bersifat **idempotent** (`f(f(x)) = f(x)`), seluruh **6/6 indikator berstatus `OK`**, dan di bawahnya tampak **7 pasang riwayat SCD 2** (6 lulus per 5 Nov + 1 pindah prodi Informatika → Sains Data per 3 Nov).
  5. Tunjukkan singkat berkas **Bonus 2 Apache Hop** (`hop/etl_full_load.hwf` dan gambar bukti `10_bonus_apache_hop.png`): workflow 2 SQL Action (`20_jendela_full.sql` → `30_etl.sql`) dilengkapi *failure hop* oranye menuju `Tulis log gagal → Abort` (`exit code 1`), telah diuji 1× jalur gagal + 2× sukses idempotent (`0,851"` & `0,864"`, `exit code 0`, cek `6/6 OK`).
- **Transisi:** *"Aspek operasional basis data, least privilege, dan bonus keamanan JWT akan disampaikan oleh Ahmad Fadhoil selaku DBA / Operations."*

### [04:15 – 05:30] 4. Ahmad Fadhoil — DBA / Operations
- **Tampilan layar:** `hop/00_buat_akun_etl_dwo.sql`, `hop/metadata/rdbms/perpus_dw.json`, dan bukti `09_bonus_jwt_uji_token.png`.
- **Poin bicara utama:**
  1. **Desain Fisik & Jendela Half-Open:** Kolom uang memakai `DECIMAL(10,2)` (bebas galat biner IEEE 754); jendela baca memakai interval setengah terbuka `[w_start, w_end)` pada `updated_at` agar tidak ada celah maupun tumpang tindih antarbatch.
  2. **Prinsip *Least Privilege* (Tidak Pakai `root`):**
     - Akun `etl_dwo` (untuk Apache Hop) hanya punya `SELECT` di `perpus_oltp.*` dan `SELECT, INSERT, UPDATE, DELETE, DROP` di `perpus_dw.*`, dengan sandi diinjeksi lewat parameter `${ETL_DWO_PASS}` (nol sandi polos di repo/ZIP).
     - Akun `cube_ro` (untuk Cube Core) hanya punya `SELECT` baca-saja di `perpus_dw.*`.
  3. **Bonus 1 — Keamanan JWT Mode Produksi (Modul P14 hal. 17–18):**
     - Jelaskan perbedaan mode dev (`CUBEJS_DEV_MODE=true`, Playground aktif, token tidak dicek) vs mode produksi (`CUBEJS_DEV_MODE=false`, `NODE_ENV=production`, `CUBEJS_CACHE_AND_QUEUE_DRIVER=memory`).
     - Tunjukkan hasil uji `npm run uji-token`: tanpa token `403`, token asal `403`, JWT kunci salah `403`, JWT sah HS256 `200`, serta query `POST /cubejs-api/v1/load` mengembalikan `629` & `32,77%`. Tegaskan bahwa `CUBEJS_API_SECRET` hanya disimpan di server (`cube/.env`), **tidak pernah** di `web/config.js` (peramban).
- **Transisi:** *"Berikutnya, model OLAP Cube Core TODO-C2 dan demonstrasi Dashboard TODO-C3 akan dibawakan oleh Lingga selaku BI / Semantic Developer."*

### [05:30 – 07:15] 5. Lingga Dwi Alfarizi — BI / Semantic Developer *(LIVE DEMO BROWSER)*
- **Tampilan layar:** Editor `cube/model/cubes/model.yml` → **Browser Tab 1 (`localhost:4000`)** → **Browser Tab 2 (`localhost:8088`)**.
- **Aksi demo langsung:**
  1. Tunjukkan **TODO-C2** di `model.yml`:
     ```yaml
     - name: persen_terlambat
       title: Pengembalian terlambat (%)
       sql: "100.0 * {jumlah_terlambat} / NULLIF({jumlah_kembali}, 0)"
       type: number
     ```
     Jelaskan singkat: rasio persentase adalah agregat **Algebraic / non-aditif** (Jim Gray, P13 hal. 10). Tidak boleh `sum` (bisa >100%) dan tidak boleh `avg` (rata-rata tak berbobot keliru saat jumlah pengembalian tiap grup berbeda). `type: number` membuat Cube menjumlah pembilang & penyebut dulu baru membagi, aman dari pembagian nol via `NULLIF`.
  2. **Demo cepat di Cube Playground (`localhost:4000`) — maks 35 detik:**
     - **Roll-up:** Pilih `peminjaman.jumlah_peminjaman`, `persen_terlambat`, `total_denda` + dimensi `buku.subjek` → klik **Run Query** (tampak 5 subjek, tertinggi `Karya Umum & Komputer = 288`).
     - **Drill-down:** Tambahkan dimensi `buku.judul` + filter `buku.subjek` **`starts with`** `Karya Umum` → **Run Query** (turun ke 16 judul, teratas `Rekayasa Perangkat Lunak = 37`).
     - *(Sebutkan bahwa Slice, Dice, dan Pivot telah diuji lengkap dan terdokumentasi di `LEMBAR_HASIL.md` & `screenshots/05–07`.)*
  3. **Demo langsung Dashboard Web (`localhost:8088`) — maks 45 detik:**
     - Tunjukkan 5 kartu KPI (termasuk **TODO-C3a**: `Pengembalian terlambat 32,8 %`), lencana `DATA SIMULASI`, grafik tren bulanan per lokasi, dan grafik lebar penuh di bawah (**TODO-C3b**: `Peminjaman per prodi (10 teratas)`).
     - **Klik batang `Karya Umum & Komputer`** pada grafik *Peminjaman per subjek* → batang tersorot oranye dan panel kanan otomatis berubah menjadi **`Judul: Karya Umum & Komputer`** (drill-down interaktif).
     - **Ubah dropdown `Jenis anggota` → `Mahasiswa`** → KPI `Jumlah peminjaman` otomatis berubah menjadi **`571`** (cocok dengan Slice Playground!), lalu kembalikan ke `Semua`.
- **Transisi:** *"Pembacaan temuan bisnis dari dashboard ini serta rekomendasi bagi pengelola akan disampaikan oleh Ahnaf selaku Business Analyst."*

### [07:15 – 08:45] 6. M Ahnaf Zaki — Business Analyst
- **Tampilan layar:** Biarkan **Browser Tab 2 (`localhost:8088`)** terbuka dalam posisi drill-down `Karya Umum & Komputer` sebagai alat bantu visual.
- **Poin bicara utama (menjawab langsung 4 pertanyaan bisnis + 2 temuan pelengkap):**
  1. **Koleksi terlaris:** Subjek **`Karya Umum & Komputer` (288 pinjam / 45,8%)**; hasil drill-down teratas adalah **`Rekayasa Perangkat Lunak` (37)** & **`Basis Data` (33)**. Lintas seluruh subjek, judul absolut tertinggi adalah **`Manajemen Proyek TI`** (subjek Teknologi, **39 pinjam / 5 eks = 7,80 pinjam/eks**).
  2. **Keterlambatan & Denda:** **`32,8%`** pengembalian terlambat (`173 / 528`), rata-rata lama pinjam **`16,6 hari`**, total denda **`Rp 3.069.000`** (`Rp 600.000` dari 4 buku hilang di Agustus + `Rp 2.469.000` denda harian). Subjek dengan keterlambatan tertinggi: *Manajemen & Bisnis* (`41,1%`).
  3. **Pinjaman terbuka per 15 Nov 2026:** **`97` peminjaman** (60 Perpustakaan Pusat, 37 Ruang Baca FIK); **31 di antaranya sudah lewat jatuh tempo**.
  4. **Prodi & Lokasi:** Prodi paling aktif **`Manajemen` (106)**, disusul `Sains Data` (100) dan `Informatika` (93). Lokasi teramai **`Perpustakaan Pusat` (398 / 63,3%)** dibanding `Ruang Baca FIK` (231 / 36,7%) — menariknya, dari hasil Pivot hanya subjek *Ilmu Sosial* yang lebih ramai di Ruang Baca FIK (`40 vs 27`).
  5. **Temuan Pelengkap:** Dosen/Tendik meminjam lebih lama (28,6 & 24,1 hari; terlambat ~40%) dibanding Mahasiswa (15,6 hari); sementara subjek **`Sastra` (3 judul, 13 eksemplar) memiliki `0` peminjaman**.
  6. **Rekomendasi Konkret:** (a) Pengingat jatuh tempo otomatis H-2 via email/WA kampus untuk menekan keterlambatan 32,8% dan menindaklanjuti 31 pinjaman overdue; (b) Tambah eksemplar buku inti TI/Manajemen (utilisasi >7×/eks); (c) Aktivasi koleksi Sastra lewat pojok baca & kegiatan literasi mahasiswa.
- **Transisi:** *"Terakhir, hasil pengujian independen kualitas data dan dashboard akan dilaporkan oleh Dinda selaku QA / Data Steward."*

### [08:45 – 10:00] 7. Dinda Aisa Selvira — QA / Data Steward *(+ Penutup Wahyu)*
- **Tampilan layar:** Bukti validasi `11_validasi_v0_v5_scd2.png` atau tabel validasi di `LEMBAR_HASIL.md`.
- **Poin bicara utama:**
  1. **Validasi V0–V5 (Modul P11):**
     - **V0 & V1:** Jumlah baris presisi (`629` fakta, `227` baris `dim_anggota`, `217` tanggal) dengan **0 duplikat `id_pinjam`**.
     - **V2:** Rekonsiliasi OLTP vs DW **6/6 OK**.
     - **V3 & V4:** **0 pelanggaran aturan bisnis** (status, sentinel `99991231`, durasi, perhitungan denda) dan **0 kunci yatim (*orphan keys*)** pada seluruh 6 Foreign Key.
     - **V5:** Distribusi bulanan wajar (Agu 217, Sep 170, Okt 168, Nov 1–15 = 74).
  2. **Bukti SCD 2 *As It Was* (Modul P12):** Seluruh **25 peminjaman lama** dari 7 anggota yang lulus / pindah prodi di November tetap tertaut pada `sk_anggota` versi lama (`is_current = 0`), bukan versi baru (`256–262`).
  3. **Saksi Kedua Cube Core & Daftar Uji 6 Poin Dashboard (Modul P14 hal. 19):** Seluruh KPI, konsistensi filter (`Mahasiswa = 571`), rasio non-aditif, pengaman data kosong (`NULLIF` → `'–'`), keamanan JWT (`403/403/403/200`), serta aksesibilitas (palet Okabe–Ito, batang mulai dari 0, badge `DATA SIMULASI`) berstatus **LULUS** dengan persetujuan Project Lead.
- **Penutup (10 detik — Wahyu Setiawan):** *"Demikian presentasi dan demo proyek akhir Kelompok 5 Studi Kasus C. Kami siap menerima pertanyaan dari Bapak/Ibu Dosen."*

---

## 4. Perintah Cadangan Bila Dosen Meminta Demo Live Bonus

### A. Demo Live Bonus 2 (Apache Hop — Jalur Gagal & Sukses Idempotent)
*(Jalankan dari Terminal 3; setelah selesai, **WAJIB** kembalikan DW ke 629 baris dengan `.\jalankan.bat inc1` dan `.\jalankan.bat inc2`!)*
```powershell
# 1. Uji jalur gagal (sandi salah -> Tulis log gagal -> Abort -> exit code 1)
& "C:\Project\data-warehouse\hop\hop-run.bat" -j kit_c_perpus -r local -f "C:\laragon\www\final_project_dwo\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan\hop\etl_full_load.hwf" -l Basic -p ETL_DWO_PASS=password_salah
Write-Host "EXIT CODE = $LASTEXITCODE"

# 2. Uji jalur sukses dengan akun least privilege etl_dwo (exit code 0)
& "C:\Project\data-warehouse\hop\hop-run.bat" -j kit_c_perpus -r local -f "C:\laragon\www\final_project_dwo\starter_kit_proyek_akhir_DWO_mahasiswa\kit_C_perpustakaan-20261203T061034Z-1-001\kit_C_perpustakaan\hop\etl_full_load.hwf" -l Basic -p ETL_DWO_PASS=etl_dwo_123
Write-Host "EXIT CODE = $LASTEXITCODE"

# 3. Kembalikan data November agar DW tetap 629 baris (6/6 OK)
.\jalankan.bat inc1
.\jalankan.bat inc2
.\jalankan.bat cek
```

### B. Demo Live Bonus 1 (JWT Mode Produksi)
Jika dosen ingin melihat langsung `npm run uji-token` mengembalikan `403/403/403/200`:
1. Hentikan Terminal 1 (`Ctrl+C`).
2. Ubah sementara di `cube/.env`: `CUBEJS_DEV_MODE=false`, tambahkan `NODE_ENV=production` dan `CUBEJS_CACHE_AND_QUEUE_DRIVER=memory`.
3. Jalankan `npm run cube` di Terminal 1, lalu di Terminal 3 jalankan:
   ```powershell
   cd cube
   npm run uji-token
   ```
4. Setelah dosen melihat `403, 403, 403, 200`, kembalikan `cube/.env` ke `CUBEJS_DEV_MODE=true` bila ingin lanjut memakai Playground.

---

## 5. Bank Tanya-Jawab Silang (Wajib Dikuasai Semua 7 Anggota)

Gunakan daftar 16 pertanyaan yang paling sering ditanyakan dosen penguji ini sebagai bahan latihan silang sebelum maju:

1. **T: Apa bedanya *Accumulating Snapshot* (Kasus C) dengan *Transaction Fact*?**  
   **J:** *Transaction Fact* mencatat satu baris per kejadian titik waktu dan bersifat *append-only* (tidak pernah diubah). *Accumulating Snapshot* (`fact_peminjaman`) mencatat satu baris per entitas siklus hidup (1 peminjaman = 1 baris, PK `id_pinjam`) yang **diperbarui di tempat (upsert)** setiap kali tahap prosesnya maju (pinjam → perpanjang → kembali/hilang).

2. **T: Mengapa jumlah baris `fact_peminjaman` tepat `629 = 555 + 74`, padahal di November ada 70 peminjaman lama yang ikut berubah?**  
   **J:** Karena 70 perubahan lama tersebut (64 kembali + 6 perpanjang) memiliki `id_pinjam` yang sudah ada di DW. Klausa `ON DUPLICATE KEY UPDATE` memperbarui 12 kolom mutabel pada baris yang sudah ada, bukan menyisipkan baris baru. Hanya 74 transaksi baru (`id_pinjam` 556–629) yang menambah jumlah baris.

3. **T: Mengapa sebelum perbaikan TODO-C1, `full load` awal sudah `OK`, tapi baru `BEDA` setelah Jendela II?**  
   **J:** Saat `full load` awal semua 555 baris bersifat baru sehingga `INSERT IGNORE` memasukkannya semua. Masalah `INSERT IGNORE` baru tampak ketika baris lama mengalami `UPDATE` di OLTP (delta November), karena `INSERT IGNORE` diam-diam membuang pembaruan untuk `id_pinjam` yang sudah ada.

4. **T: Mengapa 4 kolom (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) sengaja TIDAK dimasukkan ke `ON DUPLICATE KEY UPDATE`?**  
   **J:** Keempatnya adalah atribut historis saat transaksi pertama kali terjadi. Khususnya `sk_anggota`: bila anggota lulus atau pindah prodi (SCD Type 2) sebelum mengembalikan buku, menimpa `sk_anggota` dengan versi `is_current = 1` akan merusak sejarah (*as it was*) seolah-olah transaksi lama terjadi setelah lulus/pindah prodi.

5. **T: Apa maksud nilai `99991231` pada `sk_tgl_kembali`? Kenapa tidak dibiarkan `NULL` saja?**  
   **J:** Nilai `99991231` adalah baris sentinel *"Belum terjadi"* pada `dim_tanggal`. Di Star Schema Kimball, Foreign Key pada tabel fakta dihindari bernilai `NULL` karena `INNER JOIN` akan menghilangkan 97 baris peminjaman terbuka dan merusak agregasi.

6. **T: Apa itu *Role-Playing Dimension* di Kasus C?**  
   **J:** Satu tabel fisik `dim_tanggal` dipakai dalam tiga peran berbeda pada `fact_peminjaman`: `sk_tgl_pinjam`, `sk_tgl_jatuh_tempo`, dan `sk_tgl_kembali` (di Cube Core tampak sebagai cube terpisah `tgl_pinjam` dan `tgl_kembali` yang membaca tabel `dim_tanggal` yang sama).

7. **T: Bagaimana cara membuktikan SCD Type 2 di Kasus C benar-benar menjaga sejarah (*as it was*)?**  
   **J:** Pada uji V0–V5 & SCD 2 Witness (`11_validasi_v0_v5_scd2.png`), 7 anggota yang berubah di November (6 lulus, 1 pindah dari Informatika ke Sains Data) punya 2 baris di `dim_anggota` (`is_current = 0` dan `is_current = 1`). Query JOIN ke `fact_peminjaman` membuktikan semua **25 pinjaman lama** mereka tetap menunjuk ke `sk_anggota` lama (`is_current = 0`), sedangkan versi baru (`256–262`) masih memiliki `0` pinjaman.

8. **T: Apa arti jendela *half-open* `[w_start, w_end)` dan apa manfaatnya?**  
   **J:** Filter `updated_at >= @ws AND updated_at < @we` menyertakan batas awal tapi mengecualikan batas akhir. Saat batch berikutnya mulai di `@we` lama (`>=`), tidak ada satu detik pun yang terlewat (*gap*) maupun terbaca ganda (*overlap*) di perbatasan tengah malam.

9. **T: Apa itu *idempotensi* ETL dan bagaimana kelompok kalian membuktikannya?**  
   **J:** Sifat `f(f(x)) = f(x)` — menjalankan batch ETL yang sama berkali-kali menghasilkan isi DW yang persis sama tanpa duplikasi fakta atau versi SCD 2 ganda. Kami buktikan baik pada `.\jalankan.bat inc2` (2× eksekusi, tetap 629 baris & 6/6 OK) maupun pada Apache Hop (`hop-run.bat` 2× berturut-turut, tetap 555 baris & 6/6 OK).

10. **T: Mengapa `persen_terlambat` (TODO-C2) wajib pakai `type: number`, bukan `type: avg` atau `type: sum`?**  
    **J:** Menurut klasifikasi 3 kelas agregat Jim Gray (Modul P13), rasio persentase adalah **Algebraic (non-aditif)**. `sum` salah karena menjumlahkan persentase bisa >100%; `avg` salah karena merata-ratakan persentase tiap kategori tanpa bobot penyebut (*average of ratios ≠ ratio of sums*). Dengan `type: number` dan rumus `100.0 * {jumlah_terlambat} / NULLIF({jumlah_kembali}, 0)`, Cube menjumlahkan pembilang dan penyebut dulu sesuai filter aktif, baru membagi secara aman.

11. **T: Apa fungsi `NULLIF({jumlah_kembali}, 0)` pada rumus TODO-C2?**  
    **J:** Mencegah galat pembagian dengan nol (*division by zero*) saat pengguna memilih kombinasi filter yang belum memiliki buku dikembalikan (misalnya transaksi bulan November yang masih terbuka semua), sehingga mengembalikan `NULL` yang dirender bersih sebagai tanda `'–'` oleh dashboard.

12. **T: Apa bedanya ROLAP, MOLAP, dan HOLAP, dan di mana posisi Cube Core?**  
    **J:** **ROLAP** menerjemahkan query OLAP ke SQL secara langsung di atas RDBMS (`perpus_dw`); **MOLAP** menyimpan kubus teragregasi di struktur multidimensi khusus; **HOLAP** menggabungkan keduanya (RDBMS + *pre-aggregations* tercache). Dalam konfigurasi proyek ini, Cube Core berjalan sebagai mesin **ROLAP** (dan mendukung pre-aggregation HOLAP bila diaktifkan).

13. **T: Mengapa semua angka dihitung oleh Cube Core, bukan dihitung di JavaScript (`app.js`) pada browser?**  
    **J:** Agar berlaku prinsip *Single Source of Truth* (lapisan semantik terpusat): definisi metrik (`persen_terlambat`, `rata_lama_pinjam`, `total_denda`) hanya ditulis satu kali di `model.yml`, sehingga Cube Playground, Dashboard Web, atau aplikasi BI lain dijamin selalu menampilkan angka identik dan beban agregasi tidak membebani browser.

14. **T: Apa bedanya *Authentication* dan *Authorization* pada JWT, serta mengapa `CUBEJS_API_SECRET` tidak boleh ditaruh di `web/config.js`?**  
    **J:** *Authentication* memverifikasi identitas pembawa token (tanda tangan HS256 sah → HTTP 200 vs 403), sedangkan *Authorization* menentukan data apa yang boleh dilihat (mis. `securityContext` per peran/fakultas). `CUBEJS_API_SECRET` haram di `web/config.js` karena kode frontend terbuka di DevTools browser siapa pun — bila bocor, siapa saja bisa mencetak JWT sah sendiri.

15. **T: Mengapa koneksi Apache Hop tidak menggunakan `root`, dan apa gunanya jalur gagal (*failure hop*) oranye?**  
    **J:** Prinsip *least privilege* membatasi kerusakan bila akun ETL bocor: `etl_dwo` hanya boleh membaca `perpus_oltp` dan menulis ke `perpus_dw`, tidak bisa menyentuh database sistem atau menghapus OLTP. Jalur gagal oranye (`Tulis log gagal → Abort`) memastikan bila langkah 1 gagal (mis. koneksi/sandi salah), langkah 2 tidak jalan membabi-buta dan scheduler menerima **exit code 1** (bukan diam-diam sukses).

16. **T: Mengapa kolom `denda` di `perpus_dw` memakai `DECIMAL(10,2)` dan bukan `FLOAT` atau `DOUBLE`?**  
    **J:** `FLOAT`/`DOUBLE` menggunakan representasi biner floating-point IEEE 754 yang memunculkan galat pembulatan desimal saat menjumlahkan uang dalam skala besar. `DECIMAL(10,2)` menyimpan angka desimal eksak sehingga rekonsiliasi keuangan (`Rp 3.069.000`) selalu tepat hingga rupiah terakhir.
