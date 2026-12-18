# Lembar Hasil — Kasus C: Perpustakaan Kampus

> **CATATAN PENTING — DATA SIMULASI:** Seluruh data pada proyek ini merupakan **data simulasi** (nama anggota, buku, prodi, dan transaksi bersifat fiktif untuk keperluan pembelajaran Data Warehouse & OLAP — SI231133).

**Kelompok:** Kelompok 5 (Studi Kasus C — Perpustakaan Kampus)  
**Mata Kuliah / Instansi:** Data Warehouse & OLAP (SI231133) · Program Studi Sistem Informasi · Fakultas Ilmu Komputer · Universitas Pembangunan Nasional "Veteran" Jawa Timur  
**Repositori GitHub:** https://github.com/WaySTN/final_project_datawarehouse

### Daftar Anggota & 7 Peran Resmi Proyek DW (Kimball, Modul P12 hal. 37)

| No | Nama Anggota | NPM | Peran Resmi (P12 hal. 37) | Tanggung Jawab Utama |
|---|---|---|---|---|
| 1 | **Wahyu Setiawan** *(Ketua)* | `23082010142` | **Project Lead & End-to-End Integrator** | Koordinasi tim dan arsitektur menyeluruh, setup lingkungan kerja serta repositori GitHub, integrasi dan troubleshooting lintas lapis (TODO-C1, TODO-C2, TODO-C3), verifikasi eksekusi fitur bonus (JWT dan Apache Hop), pemegang akuntabilitas (`A`) validasi akhir, serta penyusun utama laporan akhir. |
| 2 | **Tahta Kharisma Tiwi S.P** | `23082010130` | **Data Modeller** *(Pemodel Data)* | Desain star schema `perpus_dw`, grain `fact_peminjaman` (*accumulating snapshot*), *role-playing dimension* `dim_tanggal` (`99991231`), keputusan SCD Type 1 vs Type 2 (`dim_anggota`). |
| 3 | **Amriza Saskirana I. H. P** | `23082010096` | **ETL Developer** *(Pengembang ETL)* | `sql/30_etl.sql` (TODO-C1 *upsert* 12 kolom mutabel), jendela *half-open* `[w_start, w_end)`, uji idempotent, workflow Apache Hop (`hop/etl_full_load.hwf`). |
| 4 | **Ahmad Fadhoil** | `23082010144` | **DBA / Operations** *(DBA / Operasional)* | DDL `perpus_oltp`/`perpus_dw`, akun *least privilege* (`etl_dwo` & `cube_ro`, `01_khusus_mysql8.sql`), eksekusi `hop-run` & *exit code*, konfigurasi produksi & keamanan JWT (`uji-token`). |
| 5 | **Lingga Dwi Alfarizi** | `23082010146` | **BI / Semantic Developer** *(Pengembang BI / Semantik)* | Model semantik Cube Core (`model.yml`, TODO-C2 `persen_terlambat`), 5 operasi OLAP Playground, dan kode dashboard Chart.js (`web/config.js`, TODO-C3, filter & drill-down). |
| 6 | **M Ahnaf Zaki** | `23082010147` | **Business Analyst** *(Analis Bisnis)* | Pemetaan *Pertanyaan Bisnis → KPI → Measure Cube → Visual* (P14 hal. 5), jawaban seluruh pertanyaan bisnis utama dan analisis pelengkap berbasis angka DW, serta perumusan rekomendasi manajerial. |
| 7 | **Dinda Aisa Selvira** | `23082010149` | **QA / Data Steward** *(QA / Penguji Data)* | Pengujian independen (*Separation of Duties*): rekonsiliasi `cek` BEDA → OK, validasi **V0–V5** & saksi SCD 2, verifikasi saksi kedua Cube Core, *Test Checklist* 6 poin (P14 hal. 19), dan pengecekan kelengkapan artefak. |

### Matriks RACI Terpadu (Modul P12 hal. 38 & P14 hal. 21)

| Luaran (*Deliverable*) | Lead (Wahyu) | Mod (Tahta) | ETL (Amriza) | DBA (Fadhoil) | BI (Lingga) | Anl (Zaki) | QA (Dinda) |
|---|---|---|---|---|---|---|---|
| Perencanaan, Arsitektur & Repo GitHub | **A/R** | C | C | C | C | C | I |
| Daftar KPI & pertanyaan bisnis | C | C | I | I | C | **A/R** | I |
| Desain Star Schema & SCD 2 | C | **A/R** | C | C | C | C | I |
| DDL & akun *least privilege* (`etl_dwo`, `cube_ro`) | C | C | C | **A/R** | I | I | I |
| ETL (TODO-C1) & Workflow Apache Hop | **R** | C | **A/R** | C | I | I | C |
| Model Cube Core (TODO-C2) & 5 Operasi OLAP | **R** | C | I | I | **A/R** | C | C |
| Kode Dashboard Chart.js (TODO-C3) | **R** | I | I | I | **A/R** | C | C |
| Konfigurasi Produksi & Keamanan JWT | **R** | I | I | **A/R** | R | I | C |
| Validasi V0–V5, *Cube Witness* & *Test Checklist* | **A** | C | C | C | C | C | **R** |
| Integrasi Akhir & Laporan Proyek | **A/R** | C | C | C | C | C | C |

*(Aturan RACI terpenuhi: tepat satu `A` per luaran; **Separation of Duties** terjaga karena pengujian independen V0–V5 dan Test Checklist 6 poin dilaksanakan oleh QA dengan akuntabilitas akhir pada Project Lead.)*

---

## 1. Rekonsiliasi (hasil `jalankan.bat cek`) & Validasi V0–V5

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Full load awal (sebelum TODO-C1) | Ya (6/6 OK) | Khusus Kasus C, `full` load awal belum menimbulkan `BEDA` (555 peminjaman, 105 terbuka, 446 kembali, 144 terlambat, denda Rp 2.439.000, 220 anggota). |
| **Cek pertama yang BEDA (sebelum TODO-C1, setelah `delta → inc1 → inc2`)** | **Tidak (4 baris BEDA)** | Baris yang `BEDA`: (1) **Masih dipinjam (terbuka)**: OLTP `97` vs DW `161`; (2) **Sudah kembali**: OLTP `528` vs DW `464`; (3) **Kembali terlambat**: OLTP `173` vs DW `144`; (4) **Total denda (Rp)**: OLTP `3.069.000` vs DW `2.439.000`. Sementara `Jumlah peminjaman` (`629`) dan `Anggota current` (`220`) tetap `OK`. |
| Setelah full load, sesudah TODO-C1 | Ya (6/6 OK) | 555 peminjaman, 105 terbuka, 446 kembali, 144 terlambat, total denda Rp 2.439.000, 220 anggota current. (Juga lulus 6/6 OK pada 2× eksekusi idempotent workflow Apache Hop `hop/etl_full_load.hwf`.) |
| Setelah Jendela II (`delta → inc1 → inc2`) | Ya (6/6 OK) | 629 peminjaman (555 + 74), 97 terbuka, 528 kembali, 173 terlambat, total denda Rp 3.069.000, 220 anggota current. Riwayat SCD 2 `dim_anggota` tercatat untuk 7 anggota (6 lulus per `2026-11-05 09:00:00`: ID 13, 15, 17, 26, 32, 46; dan 1 pindah prodi `Informatika → Sains Data` per `2026-11-03 10:00:00`: ID 76). |
| Setelah Jendela II dijalankan ulang (**uji idempotent `f(f(x)) = f(x)`**) | Ya (6/6 OK) | Seluruh angka identik (`629`, `97`, `528`, `173`, `Rp 3.069.000`, `220`) tanpa baris fakta ganda maupun versi SCD 2 ganda. |

### Bukti Output Rekonsiliasi
- **Sebelum TODO-C1 (BEDA setelah Jendela II):** `screenshots/01_cek_sebelum_todo_c1_beda.png`
- **Cek terakhir setelah TODO-C1 & Uji Idempotent (Semua OK + Riwayat SCD 2):** `screenshots/02_cek_terakhir_semua_ok.png`
- **Validasi V0–V5 & Saksi SCD 2 ("As It Was"):** `screenshots/11_validasi_v0_v5_scd2.png`

```text
+------------------------------------+------------+------------+--------+
| pemeriksaan                        | oltp       | dw         | status |
+------------------------------------+------------+------------+--------+
| Jumlah peminjaman                  |     629.00 |     629.00 | OK     |
| Masih dipinjam (terbuka)           |      97.00 |      97.00 | OK     |
| Sudah kembali                      |     528.00 |     528.00 | OK     |
| Kembali terlambat                  |     173.00 |     173.00 | OK     |
| Total denda (Rp)                   | 3069000.00 | 3069000.00 | OK     |
| Anggota di dimensi (versi current) |     220.00 |     220.00 | OK     |
+------------------------------------+------------+------------+--------+
```

### Validasi Standar V0–V5 (Modul P11 hal. 42–43)

| Uji | Aspek yang Diuji | Hasil Aktual di `perpus_dw` | Status |
|---|---|---|---|
| **V0** | Jumlah baris (*Row counts*) | `dim_tanggal`: 217 (215 hari + 2 khusus `0` & `99991231`) · `dim_buku`: 39 · `dim_eksemplar`: 129 · `dim_anggota`: 227 (220 current + 7 historis SCD 2) · `fact_peminjaman`: 629 | **LULUS** |
| **V1** | Keunikan grain (`id_pinjam`) | `0` baris duplikat pada `fact_peminjaman` | **LULUS** |
| **V2** | Rekonsiliasi total OLTP vs DW | Peminjaman `629=629`, Terbuka `97=97`, Kembali `528=528`, Terlambat `173=173`, Total denda `Rp 3.069.000 = Rp 3.069.000`, Anggota current `220=220` | **LULUS** |
| **V3** | Integritas aturan bisnis | Flag status menyimpang: `0` · Terbuka bukan `99991231`: `0` · Durasi negatif: `0` · Denda hilang ≠ Rp 150.000: `0` · Denda kembali ≠ `hari_terlambat × 1000`: `0` | **LULUS** |
| **V4** | Integritas referensial (*Orphan keys*) | `0` kunci yatim pada seluruh 6 FK (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`, `sk_tgl_jatuh_tempo`, `sk_tgl_kembali`) | **LULUS** |
| **V5** | Distribusi per bulan pinjam | Agu: 217 (Rp 1.770.000) · Sep: 170 (Rp 1.105.000) · Okt: 168 (Rp 194.000) · Nov 1–15: 74 (Rp 0) — total 629 & Rp 3.069.000 | **LULUS** |

### Cube Core sebagai Saksi Kedua ETL (Modul P12 hal. 34)

| Pemeriksaan | Query Cube Core (`perpus_dw` via `cube_ro`) | Hasil & Kecocokan | Status |
|---|---|---|---|
| Total sirkulasi & denda | `peminjaman.jumlah_peminjaman`, `masih_dipinjam`, `jumlah_kembali`, `jumlah_terlambat`, `total_denda` | `629`, `97`, `528`, `173`, `Rp 3.069.000` — identik dengan V2 & `40_cek.sql` | **COCOK** |
| Measure non-aditif (*Algebraic*) | `peminjaman.rata_lama_pinjam`, `peminjaman.persen_terlambat` | `16,58 hari` dan `32,77 %` — cocok dengan perhitungan SQL langsung (`100 × 173 / 528`) | **COCOK** |
| SCD 2 *"As It Was"* | Join `fact_peminjaman.sk_anggota = dim_anggota.sk_anggota` pada 7 anggota berubah (ID 13, 15, 17, 26, 32, 46, 76) | Seluruh **25 peminjaman lama** (Agu–Okt) tetap menempel pada `sk_anggota` versi lama (`is_current = 0`: `Aktif` / `Informatika`); `0` fakta lama berpindah ke versi baru (`Lulus` / `Sains Data`) | **COCOK** |
| Tanpa kunci yatim (*No orphans*) | `jumlah_peminjaman` per `buku.subjek`, `anggota.prodi`, `eksemplar.lokasi` | Total di semua dimensi = `629`, tidak ada baris kategori `NULL` | **COCOK** |

### Pertanyaan Analisis
> **Pertanyaan:** Setelah Jendela II, jumlah baris fakta tetap 629 (555 + 74). Jelaskan kenapa tidak bertambah 70 baris lagi.

**Jawaban:**  
Tabel `fact_peminjaman` dirancang sebagai **accumulating snapshot fact table** dengan grain **satu baris = satu transaksi peminjaman** (`id_pinjam` sebagai `PRIMARY KEY`). Jendela muat menggunakan interval *half-open* `[w_start, w_end)` pada kolom audit `updated_at` sehingga tanpa celah dan tanpa tumpang tindih (Modul P12 hal. 8–9). Pada data delta November (`data/03_delta_nov.sql`), terdapat **74 peminjaman baru** (`id_pinjam` 556–629) dan **70 peminjaman lama yang berubah** (64 dikembalikan dan 6 diperpanjang sementara status tetap `Dipinjam`). Karena ETL pada `sql/30_etl.sql` (TODO-C1) menggunakan operasi *upsert* (`INSERT ... ON DUPLICATE KEY UPDATE`), ke-70 peminjaman lama yang `id_pinjam`-nya sudah ada di DW **diperbarui langsung pada baris yang sama (*in-place update*)**, bukan disisipkan sebagai baris baru. Oleh karena itu jumlah baris fakta hanya bertambah sebanyak transaksi baru yaitu `555 + 74 = 629` tanpa baris ganda. Sementara 4 kolom dimensi historis saat peminjaman (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) sengaja tidak ditimpa agar fakta lama tetap mereferensikan versi `sk_anggota` pada tanggal peminjaman (*as it was*).

---

## 2. Penyelesaian Tiga TODO

- [x] **TODO-C1 (ETL — `sql/30_etl.sql`)**: perbarui baris peminjaman lama yang berubah (*upsert*), bukan diabaikan.  
  **Perubahan yang dibuat:** Mengubah `INSERT IGNORE INTO fact_peminjaman` menjadi `INSERT INTO fact_peminjaman` dan menambahkan `ON DUPLICATE KEY UPDATE` untuk 12 kolom yang dapat berubah selama siklus peminjaman: `sk_tgl_jatuh_tempo`, `sk_tgl_kembali`, `status_pinjam`, `jumlah_perpanjangan`, `lama_pinjam_hari`, `hari_terlambat`, `denda`, `is_kembali`, `is_terlambat`, `is_terbuka`, `is_hilang`, dan `batch_id`. Empat kolom kunci historis (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) tidak ditimpa agar riwayat SCD 2 *as it was* terjaga. Hasilnya, 4 baris `BEDA` berubah menjadi **6/6 `OK`** dan tetap konsisten saat `inc2` dijalankan ulang (*idempotent*).

- [x] **TODO-C2 (Cube — `cube/model/cubes/model.yml`)**: measure non-aditif `persen_terlambat`.  
  **Perubahan yang dibuat:** Menambahkan measure `persen_terlambat` pada cube `peminjaman`:
  ```yaml
  - name: persen_terlambat
    title: Pengembalian terlambat (%)
    sql: "100.0 * {jumlah_terlambat} / NULLIF({jumlah_kembali}, 0)"
    type: number
  ```
  **Mengapa harus `type: number`, bukan `avg` atau `sum`?**  
  Menurut klasifikasi tiga kelas agregat Jim Gray (Modul P13 hal. 10) dan sifat aditivitas Kimball (Modul P11 hal. 9 & P12 hal. 32), `persen_terlambat` adalah measure **Algebraic (non-aditif)**. Menggunakan `sum` keliru karena persentase antar kategori tidak boleh dijumlahkan (bisa > 100%). Menggunakan `avg` juga keliru karena rata-rata persentase memberi bobot yang sama pada kategori kecil dan besar (*unweighted average*), sehingga hasilnya berbeda dari `100 × Σterlambat ÷ Σkembali` (contohnya rata-rata persentase 5 subjek ≠ 32,77%). Dengan `type: number` berbasis dua measure distributif (`{jumlah_terlambat}` dan `{jumlah_kembali}`), Cube Core (mesin ROLAP) menjumlahkan pembilang dan penyebut dulu sesuai level agregasi/filter aktif, baru membagi keduanya dengan pengaman `NULLIF(..., 0)`.

- [x] **TODO-C3 (Dashboard — `web/config.js`)**: KPI "Pengembalian terlambat" dan grafik "Peminjaman per prodi (10 teratas)".  
  **Perubahan yang dibuat:** Mengikuti prinsip arsitektur P14 hal. 10 (*browser menggambar, Cube menghitung, DW menyimpan — metrik tidak pernah dihitung ulang di `app.js`*):
  1. Menambahkan kartu KPI ke-5 pada `DASH.kpis`: `{ label: 'Pengembalian terlambat', measure: 'peminjaman.persen_terlambat', fmt: 'pct', note: 'dari yang sudah kembali' }` → menampilkan **32,8 %**.
  2. Menambahkan grafik batang horizontal terurut `c4` pada `DASH.charts` (sesuai prinsip persepsi grafis Cleveland–McGill di P14 hal. 6–7, *sorted horizontal bar* dimulai dari nol): `{ id: 'c4', title: 'Peminjaman per prodi (10 teratas)', type: 'barh', wide: true, measure: 'peminjaman.jumlah_peminjaman', dimension: 'anggota.prodi', fmt: 'int', limit: 10 }`.

### Pemetaan Pertanyaan Bisnis → KPI → Measure Cube → Visual (Modul P14 hal. 5)

| Pertanyaan Bisnis | KPI / Analisis | Measure Cube | Visual di Dashboard |
|---|---|---|---|
| Berapa total volume peminjaman? | Jumlah peminjaman (`629`) | `peminjaman.jumlah_peminjaman` | Kartu KPI |
| Berapa buku yang belum kembali? | Masih dipinjam (`97`) | `peminjaman.masih_dipinjam` | Kartu KPI |
| Berapa lama rata-rata buku dipinjam? | Rata-rata lama pinjam (`16,6 hari`) | `peminjaman.rata_lama_pinjam` | Kartu KPI |
| Berapa total denda terkumpul? | Total denda (`Rp 3.069.000`) | `peminjaman.total_denda` | Kartu KPI |
| Berapa tingkat keterlambatan? | Pengembalian terlambat (`32,8 %`) | `peminjaman.persen_terlambat` | Kartu KPI *(TODO-C3a)* |
| Lokasi mana yang ramai & bagaimana trennya? | Tren per bulan per lokasi | `jumlah_peminjaman × lokasi × month` | Grafik garis (*line*, pivot di klien) |
| Subjek & judul apa yang paling laris? | Komposisi subjek → drill ke judul | `jumlah_peminjaman × subjek → judul` | Batang horizontal terurut + klik *drill-down* |
| Prodi mana yang paling aktif meminjam? | Top 10 prodi peminjam | `jumlah_peminjaman × prodi (limit 10)` | Batang horizontal terurut *(TODO-C3b)* |

---

## 3. Lima Operasi OLAP (Cube Playground `http://localhost:4000`)

| Operasi | Suntingan Query (Measure, Dimensi, Filter — P13 hal. 5 & 20) | Hasil Singkat (Terverifikasi Cube Core 1.6.77) | Screenshot |
|---|---|---|---|
| **Roll-up** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `buku.subjek` *(naik hierarki `judul → subjek`, `GROUP BY` lebih ringkas)* | 5 subjek aktif: **Karya Umum & Komputer** tertinggi (288 pinjam; 32,64%; Rp 1.435.000), diikuti Sains (102; 36,47%; Rp 410.000), Manajemen & Bisnis (89; tertinggi terlambat 41,10%; Rp 720.000), Teknologi (83; terendah terlambat 23,29%; Rp 221.000), Ilmu Sosial (67; 29,09%; Rp 283.000). Total = 629. | `screenshots/03_olap_rollup.png` |
| **Drill-down** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimensions:** `buku.subjek`, `buku.judul` · **Filter:** `buku.subjek = Karya Umum & Komputer` *(turun hierarki `subjek → judul`)* | 16 judul di bawah *Karya Umum & Komputer*: **Rekayasa Perangkat Lunak** tertinggi (37 pinjam; 27,27%; Rp 70.000), diikuti **Basis Data** (33; 28,57%; Rp 143.000), **Sistem Informasi Manajemen** (27), dan **Data Warehouse** (25). Keterlambatan tertinggi di subjek ini: *Jaringan Komputer (ed. 3)* 58,82%. | `screenshots/04_olap_drilldown.png` |
| **Slice** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.rata_lama_pinjam`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `anggota.prodi` · **Filter (1 dimensi):** `anggota.jenis_anggota = Mahasiswa` | Segmen Mahasiswa (571 peminjaman): **Manajemen** tertinggi (106 pinjam; 17,02 hari; 39,78%; Rp 650.000), diikuti **Sains Data** (100), **Informatika** (93), **Akuntansi** (89), **Sistem Informasi** (84), **Teknik Industri** (59), dan **Teknik Sipil** (40). | `screenshots/05_olap_slice.png` |
| **Dice** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `buku.subjek` · **Filter (3 dimensi):** `eksemplar.lokasi = Ruang Baca FIK` **×** `anggota.jenis_anggota = Mahasiswa` **×** `peminjaman.waktu_pinjam` `[2026-08-01, 2026-10-31]` | Sub-kubus menghasilkan 186 peminjaman: **Karya Umum & Komputer** mendominasi (80 pinjam; 31,08%; Rp 442.000), diikuti Ilmu Sosial (32; 23,33%; Rp 116.000), Manajemen & Bisnis (32; 33,33%; Rp 319.000), Sains (29; 25,00%; Rp 85.000), dan Teknologi (13; 41,67%; Rp 62.000). | `screenshots/06_olap_dice.png` |
| **Pivot** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat` · **Baris (X):** `buku.subjek` × **Kolom (Y):** `eksemplar.lokasi` *(query tetap, rotasi sumbu di viewer)* | Matriks silang 5 subjek × 2 lokasi: **Perpustakaan Pusat** unggul di hampir semua subjek (Karya Umum & Komputer 193 vs 95; Teknologi 66 vs 17; Sains 67 vs 35; Manajemen & Bisnis 45 vs 44), **kecuali Ilmu Sosial** di mana **Ruang Baca FIK lebih tinggi** (40 vs 27). | `screenshots/07_olap_pivot.png` |

---

## 4. Jawaban Pertanyaan Bisnis

### 1. Subjek dan judul apa yang paling sering dipinjam? (drill-down)
- **Subjek paling sering dipinjam:** **Karya Umum & Komputer** dengan **288 peminjaman** (45,8% dari 629 total peminjaman), diikuti *Sains* (102), *Manajemen & Bisnis* (89), *Teknologi* (83), dan *Ilmu Sosial* (67).
- **Judul terbanyak hasil drill-down pada subjek Karya Umum & Komputer:** **Rekayasa Perangkat Lunak** (**37 peminjaman**), diikuti **Basis Data** (**33**), **Sistem Informasi Manajemen** (**27**), **Data Warehouse** (**25**), serta **Pemrograman Python** dan **Struktur Data** (masing-masing **23**).
- *(Catatan lintas semua subjek: secara absolut di seluruh koleksi, judul dengan peminjaman tertinggi adalah **Manajemen Proyek TI** dari subjek **Teknologi** sebanyak **39 peminjaman** dari 5 eksemplar = 7,80 pinjam/eksemplar.)*
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` dan `screenshots/04_olap_drilldown.png`.

### 2. Berapa persen pengembalian terlambat, dan berapa total denda?
- **Persentase pengembalian terlambat:** **32,8%** (eksak: **32,77%**, yaitu **173** pengembalian terlambat dari **528** peminjaman yang sudah kembali).
- **Total denda keseluruhan (Agustus–15 November 2026):** **Rp 3.069.000** (terdiri atas 4 buku hilang di bulan Agustus senilai 4 × Rp 150.000 = Rp 600.000 dan denda keterlambatan Rp 1.000/hari sebesar Rp 2.469.000).
- **Rincian per bulan pinjam:**
  - Agustus 2026: 217 pinjam, 213 kembali, 80 terlambat (37,56%), 4 hilang, denda **Rp 1.770.000**
  - September 2026: 170 pinjam, 167 kembali, 70 terlambat (41,92%), 3 masih terbuka, denda **Rp 1.105.000**
  - Oktober 2026: 168 pinjam, 130 kembali, 23 terlambat (17,69%), 38 masih terbuka, denda **Rp 194.000**
  - November 2026 (1–15 Nov): 74 pinjam, 18 kembali, 0 terlambat (0,00%), 56 masih terbuka, denda **Rp 0**
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` dan `screenshots/02_cek_terakhir_semua_ok.png`.

### 3. Berapa peminjaman yang masih terbuka di akhir bulan dan per 15 November 2026?
- **Per akhir Oktober (31 Oktober 2026, pasca full load 555 transaksi):** tercatat **105 peminjaman** masih berstatus terbuka (dengan rata-rata lama pinjam `15,82 hari`).
- **Per 15 November 2026 (`status_pinjam = Dipinjam`, `sk_tgl_kembali = 99991231`):** tersisa **97 peminjaman terbuka** (60 di Perpustakaan Pusat dan 37 di Ruang Baca FIK; terdiri atas 3 pinjaman September, 38 pinjaman Oktober, dan 56 pinjaman November).
- **Analisis jatuh tempo per 15 November 2026:** Dari 97 peminjaman terbuka tersebut, **31 peminjaman sudah melewati tanggal jatuh tempo** (`tgl_jatuh_tempo < 2026-11-15`) dan **66 peminjaman masih dalam masa pinjam**.
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` dan `screenshots/02_cek_terakhir_semua_ok.png`.

### 4. Prodi mana yang paling aktif meminjam, dan lokasi mana yang paling ramai?
- **Prodi paling aktif meminjam:** **Manajemen** (**106 peminjaman**), diikuti **Sains Data** (**100**), **Informatika** (**93**), **Akuntansi** (**89**), **Sistem Informasi** (**84**), **Teknik Industri** (**59**), `(bukan mahasiswa)` / Dosen & Tendik (**58**), dan **Teknik Sipil** (**40**).
- **Lokasi paling ramai:** **Perpustakaan Pusat** dengan **398 peminjaman** (63,3% dari total; 60 terbuka; tingkat terlambat 34,23%; denda Rp 1.973.000), dibandingkan **Ruang Baca FIK** dengan **231 peminjaman** (36,7%; 37 terbuka; tingkat terlambat 30,21%; denda Rp 1.096.000).
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` dan `screenshots/07_olap_pivot.png`.

### Analisis Pelengkap (Menjawab Poin Tambahan Panduan Halaman 8)
- **Rata-rata lama pinjam (yang sudah kembali = 16,58 hari; per 31 Okt = 15,82 hari):** Mahasiswa **15,61 hari** (571 pinjam, 32,16% terlambat), Tendik **24,10 hari** (15 pinjam, 40,00% terlambat), dan Dosen **28,55 hari** (43 pinjam, 39,39% terlambat). Menurut subjek, terlama adalah *Manajemen & Bisnis* (18,01 hari) dan tersingkat *Teknologi* (14,44 hari). Menurut program studi mahasiswa (`05_olap_slice.png`), rata-rata lama pinjam tertinggi adalah **Manajemen** (`17,02 hari`), diikuti **Akuntansi** (`15,99 hari`), **Sistem Informasi** (`15,99 hari`), **Teknik Industri** (`15,70 hari`), **Sains Data** (`15,51 hari`), **Teknik Sipil** (`14,05 hari`), dan **Informatika** (`14,05 hari`).
- **Subjek & judul jarang dipinjam dibanding jumlah eksemplar:** Subjek **Sastra** memiliki **3 judul dengan total 13 eksemplar** (*Antologi Puisi Kampus* 4 eks, *Cerita Rakyat Jawa Timur* 4 eks, *Laskar Kata* 5 eks) dengan **0 peminjaman (rasio 0,00)**. Di luar Sastra, pemanfaatan terendah adalah *Manajemen Pemasaran* (5 pinjam / 2 eksemplar = 2,50).

---

## 5. Temuan dan Rekomendasi untuk Pengelola

Tingkat keterlambatan pengembalian buku tergolong tinggi (**32,8%** dari 528 pengembalian, total denda **Rp 3.069.000**, dengan **31 dari 97 peminjaman terbuka per 15 November sudah lewat jatuh tempo**), tertinggi pada subjek *Manajemen & Bisnis* (41,1%) dan segmen Dosen/Tendik (39–40%). Di sisi koleksi, terdapat ketimpangan utilisasi tajam antara buku inti TI/Komputer (*Manajemen Proyek TI* 7,8 pinjam/eksemplar dan *Rekayasa Perangkat Lunak* 7,4 pinjam/eksemplar) dibanding koleksi *Sastra* (13 eksemplar dengan **0 peminjaman**). Pengelola disarankan mengaktifkan pengingat otomatis H-2 sebelum jatuh tempo (email/WhatsApp kampus) untuk menekan keterlambatan, sekaligus memprioritaskan penambahan eksemplar pada judul inti TI/Manajemen serta mempromosikan koleksi *Sastra* melalui pojok baca atau kegiatan literasi kampus.

---

## 6. Daftar Uji Kualitas Dashboard (Test Checklist 6 Poin — Modul P14 hal. 19)

*Diperiksa secara independen oleh QA (**Dinda Aisa Selvira**) dan disetujui oleh Project Lead (**Wahyu Setiawan**):*

| No | Jenis Uji | Kriteria Lulus (P14 hal. 19) | Hasil Pengujian Kasus C | Status |
|---|---|---|---|---|
| 1 | **Rekonsiliasi KPI** | KPI Dashboard = total V2 / `40_cek.sql` | `629` pinjam, `97` terbuka, `16,6 hari`, `Rp 3.069.000`, `32,8 %` — 100% identik dengan DW | **LULUS** |
| 2 | **Konsistensi filter** | Total *slice* di Dashboard = query sama di Playground | Filter `Jenis anggota = Mahasiswa` menghasilkan `571` peminjaman di Dashboard maupun Playground | **LULUS** |
| 3 | **Total non-aditif** | `persen_terlambat` & `rata_lama_pinjam` berasal dari query total (bukan rata-rata per baris) | Keduanya bertipe `number` di `model.yml` (`100 × Σterlambat / Σkembali`), dihitung oleh Cube Core | **LULUS** |
| 4 | **Pilihan kosong (*Empty selection*)** | Tidak macet bila hasil filter kosong | `NULLIF(..., 0)` di model Cube & `fmt()` menampilkan `–` tanpa error | **LULUS** |
| 5 | **Keamanan (Mode Produksi)** | `403` tanpa token / token tidak sah, `200` dengan JWT sah | Terbukti melalui `npm run uji-token` → `403, 403, 403, 200`; `CUBEJS_API_SECRET` tidak ditaruh di `web/config.js` | **LULUS** |
| 6 | **Aksesibilitas & Kejujuran Data** | Palet aman buta warna, kontras ≥ 4,5:1, label data simulasi | Palet **Okabe–Ito** (`#0072B2`, `#E69F00`, dst.), batang horizontal mulai dari 0, lencana `DATA SIMULASI` tampil di header | **LULUS** |

---

## 7. Dokumentasi Fitur Bonus

### Bonus 1 — Keamanan Cube Core (Mode Produksi & Verifikasi JWT — Modul P14 hal. 17–18)
- `cube/.env` diuji pada mode produksi (`CUBEJS_DEV_MODE=false`, `NODE_ENV=production`, `CUBEJS_CACHE_AND_QUEUE_DRIVER=memory`) dengan `CUBEJS_API_SECRET` rahasia (hanya di sisi server, tidak pernah ditaruh di `web/config.js`), lalu diuji via `npm run uji-token`:
  - `tanpa token`: **403**
  - `token asal-asalan`: **403**
  - `JWT kunci salah`: **403**
  - `JWT sah` (HS256): **200**
- Query `POST /cubejs-api/v1/load` dengan JWT dari `npm run token` berhasil `200 OK` (`jumlah_peminjaman = 629`, `persen_terlambat = 32,77%`).
- **Screenshot bukti:** `screenshots/09_bonus_jwt_uji_token.png`. *(Konfigurasi lokal dikembalikan ke Dev Mode agar Cube Playground dan Dashboard Web tetap dapat diakses secara lokal untuk keperluan verifikasi.)*

### Bonus 2 — Workflow Apache Hop dengan *Least Privilege* & *Failure Path* (Modul P11 hal. 16–17, 34–36)
- Dibuat project Apache Hop 2.20.0 pada folder `hop/` yang mematuhi seluruh standar Modul P11:
  - **Least Privilege:** akun khusus **`etl_dwo`** (`hop/00_buat_akun_etl_dwo.sql`) hanya memiliki hak `SELECT` pada `perpus_oltp.*` dan `SELECT, INSERT, UPDATE, DELETE, DROP` pada `perpus_dw.*` (tidak memakai `root`, terpisah dari akun baca-saja `cube_ro`). Password koneksi `hop/metadata/rdbms/perpus_dw.json` memakai parameter `${ETL_DWO_PASS}` sehingga tidak ada sandi tersimpan polos di repositori/ZIP.
  - **Workflow `hop/etl_full_load.hwf`:**
    - Jalur sukses (*hijau ✓*): `Start` → `1. Set Jendela Full (20_jendela_full.sql)` → `2. Jalankan ETL (30_etl.sql)` → `3. Tulis log sukses` → `Success` (`exit code 0`).
    - Jalur gagal (*oranye ×*): dari setiap action SQL → `Tulis log gagal` (`Error`) → `Abort` (`exit code 1`).
- **Hasil Pengujian 3 Skenario via `hop-run.bat`:**
  1. **Uji jalur gagal** (`-p ETL_DWO_PASS=password_salah`): gagal di Action 1 → otomatis masuk `Tulis log gagal` → `Abort` → **`exit code 1`** (Action 2 tidak dijalankan).
  2. **Eksekusi #1 (Full Load):** selesai dalam `0,851` detik → `Success` → **`exit code 0`** → `jalankan.bat cek` **6/6 `OK`** (555 baris).
  3. **Eksekusi #2 (Uji Idempotent):** selesai dalam `0,864` detik → `Success` → **`exit code 0`** → `jalankan.bat cek` tetap **6/6 `OK`** (555 baris identik).
- **Screenshot bukti:** `screenshots/10_bonus_apache_hop.png`.
