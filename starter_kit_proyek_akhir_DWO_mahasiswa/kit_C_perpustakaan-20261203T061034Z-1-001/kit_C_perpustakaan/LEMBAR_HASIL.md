# Lembar Hasil — Kasus C: Perpustakaan Kampus

> **CATATAN PENTING — DATA SIMULASI:** Seluruh data pada proyek ini merupakan **data simulasi** (nama anggota, buku, prodi, dan transaksi bersifat fiktif untuk keperluan pembelajaran Data Warehouse & OLAP).

**Kelompok:** Kelompok 5 (Studi Kasus C — Perpustakaan Kampus)  
**Anggota (Nama / NPM / Peran):**
1. **Wahyu Setiawan** (`23082010142`) — **Ketua Kelompok** · Arsitektur Star Schema, Integrasi & Bonus Keamanan JWT / Apache Hop
2. **Amriza Saskirana I. H. P** (`23082010096`) — Proses ETL, Jendela `etl_batch`, & TODO-C1 (`ON DUPLICATE KEY UPDATE`)
3. **Tahta Kharisma Tiwi S.P** (`23082010130`) — Rekonsiliasi OLTP vs DW, Uji Idempotent, & Riwayat SCD 2 `dim_anggota`
4. **Ahmad Fadhoil** (`23082010144`) — Model OLAP Cube Core (`model.yml`), TODO-C2 (`persen_terlambat`), & 5 Operasi OLAP
5. **Lingga Dwi Alfarizi** (`23082010146`) — Dashboard Chart.js (`web/config.js`), Filter, Drill-down, & TODO-C3
6. **M Ahnaf Zaki** (`23082010147`) — Analisis Pertanyaan Bisnis (Subjek, Judul, Keterlambatan, Denda, & Peminjaman Terbuka)
7. **Dinda Aisa Selvira** (`23082010149`) — Analisis Prodi & Lokasi, Temuan Strategis, Rekomendasi Pengelola, & QA Laporan/ZIP

---

## 1. Rekonsiliasi (hasil `jalankan.bat cek`)

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Full load awal (sebelum TODO-C1) | Ya (6/6 OK) | Khusus Kasus C, `full` load awal belum menimbulkan `BEDA` (555 peminjaman, 105 terbuka, 446 kembali, 144 terlambat, denda Rp 2.439.000, 220 anggota). |
| **Cek pertama yang BEDA (sebelum TODO-C1, setelah `delta → inc1 → inc2`)** | **Tidak (4 baris BEDA)** | Baris yang `BEDA`: (1) **Masih dipinjam (terbuka)**: OLTP `97` vs DW `161`; (2) **Sudah kembali**: OLTP `528` vs DW `464`; (3) **Kembali terlambat**: OLTP `173` vs DW `144`; (4) **Total denda (Rp)**: OLTP `3.069.000` vs DW `2.439.000`. Sementara `Jumlah peminjaman` (`629`) dan `Anggota current` (`220`) tetap `OK`. |
| Setelah full load, sesudah TODO-C1 | Ya (6/6 OK) | 555 peminjaman, 105 terbuka, 446 kembali, 144 terlambat, total denda Rp 2.439.000, 220 anggota current. (Juga lulus 6/6 OK saat dijalankan lewat Bonus Apache Hop `hop/etl_full_load.hwf`.) |
| Setelah Jendela II (`delta → inc1 → inc2`) | Ya (6/6 OK) | 629 peminjaman (555 + 74), 97 terbuka, 528 kembali, 173 terlambat, total denda Rp 3.069.000, 220 anggota current. Riwayat SCD 2 `dim_anggota` tercatat untuk 7 anggota (6 lulus per `2026-11-05 09:00:00`: ID 13, 15, 17, 26, 32, 46; dan 1 pindah prodi `Informatika → Sains Data` per `2026-11-03 10:00:00`: ID 76). |
| Setelah Jendela II dijalankan ulang (**uji idempotent**) | Ya (6/6 OK) | Seluruh angka identik (`629`, `97`, `528`, `173`, `Rp 3.069.000`, `220`) tanpa baris fakta ganda maupun versi SCD 2 ganda. |

### Bukti Output Rekonsiliasi
- **Sebelum TODO-C1 (BEDA setelah Jendela II):** `screenshots/01_cek_sebelum_todo_c1_beda.png`
- **Cek terakhir setelah TODO-C1 & Uji Idempotent (Semua OK + Riwayat SCD 2):** `screenshots/02_cek_terakhir_semua_ok.png`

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

### Pertanyaan Analisis
> **Pertanyaan:** Setelah Jendela II, jumlah baris fakta tetap 629 (555 + 74). Jelaskan kenapa tidak bertambah 70 baris lagi.

**Jawaban:**  
Tabel `fact_peminjaman` dirancang sebagai **accumulating snapshot fact table** dengan grain **satu baris = satu transaksi peminjaman** (`id_pinjam` sebagai `PRIMARY KEY`). Pada data delta November (`data/03_delta_nov.sql`), terdapat **74 peminjaman baru** (`id_pinjam` 556–629) dan **70 peminjaman lama yang mengalami perubahan status** (64 dikembalikan dan 6 diperpanjang sementara statusnya masih `Dipinjam`). Karena ETL pada `sql/30_etl.sql` (TODO-C1) menggunakan operasi *upsert* (`INSERT ... ON DUPLICATE KEY UPDATE`), ke-70 peminjaman lama yang `id_pinjam`-nya sudah ada di DW **diperbarui langsung pada baris yang sudah ada (*in-place update*)**, bukan disisipkan sebagai baris baru. Oleh karena itu, jumlah baris fakta bertambah hanya sebanyak transaksi baru yaitu `555 + 74 = 629` baris tanpa ada duplikasi. Selain itu, kolom dimensi historis saat meminjam (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) sengaja tidak di-update sehingga jejak profil anggota saat peminjaman terjadi tetap akurat meskipun anggota tersebut mengalami perubahan SCD 2 (lulus/pindah prodi) di kemudian hari.

---

## 2. Penyelesaian Tiga TODO

- [x] **TODO-C1 (ETL — `sql/30_etl.sql`)**: perbarui baris peminjaman lama yang berubah (*upsert*), bukan diabaikan.  
  **Perubahan yang dibuat:** Mengubah perintah `INSERT IGNORE INTO fact_peminjaman` menjadi `INSERT INTO fact_peminjaman` dan menambahkan klausa `ON DUPLICATE KEY UPDATE` untuk 12 kolom yang dapat berubah selama siklus peminjaman: `sk_tgl_jatuh_tempo`, `sk_tgl_kembali`, `status_pinjam`, `jumlah_perpanjangan`, `lama_pinjam_hari`, `hari_terlambat`, `denda`, `is_kembali`, `is_terlambat`, `is_terbuka`, `is_hilang`, dan `batch_id`. Empat kolom kunci historis (`sk_eksemplar`, `sk_buku`, `sk_anggota`, `sk_tgl_pinjam`) dipertahankan agar fakta tetap menunjuk versi dimensi pada tanggal peminjaman. Hasilnya, 4 baris `BEDA` berubah menjadi **6/6 `OK`** dan tetap konsisten saat `inc2` dijalankan ulang (*idempotent*).

- [x] **TODO-C2 (Cube — `cube/model/cubes/model.yml`)**: measure non-aditif `persen_terlambat`.  
  **Perubahan yang dibuat:** Menambahkan measure `persen_terlambat` pada cube `peminjaman`:
  ```yaml
  - name: persen_terlambat
    title: Pengembalian terlambat (%)
    sql: "100.0 * {jumlah_terlambat} / NULLIF({jumlah_kembali}, 0)"
    type: number
  ```
  **Mengapa harus `type: number`, bukan `avg` atau `sum`?**  
  Karena rasio/persentase adalah measure **non-aditif**. Menggunakan `sum` jelas keliru sebab persentase antar baris atau antar kategori tidak dapat dijumlahkan (bisa melebihi 100% dan kehilangan makna). Menggunakan `avg` juga keliru karena rata-rata aritmetika dari persentase tiap kelompok (*unweighted average*) tidak sama dengan `100 × total terlambat ÷ total sudah kembali` apabila jumlah buku yang kembali di setiap kelompok berbeda. Dengan `type: number` yang merujuk pada dua measure agregat (`{jumlah_terlambat}` dan `{jumlah_kembali}`), Cube Core terlebih dahulu menjumlahkan pembilang dan penyebut sesuai level agregasi/filter aktif, baru membagi keduanya (dengan `NULLIF(..., 0)` untuk mencegah pembagian nol).

- [x] **TODO-C3 (Dashboard — `web/config.js`)**: KPI "Pengembalian terlambat" dan grafik "Peminjaman per prodi (10 teratas)".  
  **Perubahan yang dibuat:**
  1. Menambahkan objek KPI baru pada `DASH.kpis`: `{ label: 'Pengembalian terlambat', measure: 'peminjaman.persen_terlambat', fmt: 'pct', note: 'dari yang sudah kembali' }` → menampilkan **32,8 %**.
  2. Menambahkan objek grafik baru `c4` pada `DASH.charts`: `{ id: 'c4', title: 'Peminjaman per prodi (10 teratas)', type: 'barh', wide: true, measure: 'peminjaman.jumlah_peminjaman', dimension: 'anggota.prodi', fmt: 'int', limit: 10 }` → menampilkan urutan prodi teraktif dari Manajemen (106) hingga Teknik Sipil (40).

---

## 3. Lima Operasi OLAP (Cube Playground `http://localhost:4000`)

| Operasi | Yang dilakukan (measure, dimensi, filter) | Hasil singkat | Screenshot |
|---|---|---|---|
| **Roll-up** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `buku.subjek` (menggulung 39 judul ke level atas hierarki `subjek › judul`) | Terlihat 5 subjek aktif: **Karya Umum & Komputer** tertinggi (288 pinjam; 32,64% terlambat; denda Rp 1.435.000), diikuti Sains (102), Manajemen & Bisnis (89; terlambat tertinggi 41,10%), Teknologi (83; terlambat terendah 23,29%), dan Ilmu Sosial (67). Total = 629 peminjaman. | `screenshots/03_olap_rollup.png` |
| **Drill-down** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimensions:** `buku.subjek`, `buku.judul` · **Filter:** `buku.subjek = Karya Umum & Komputer` | Menurunkan detail subjek teratas ke 16 judul di dalamnya: **Rekayasa Perangkat Lunak** tertinggi (37 pinjam; 27,27% terlambat; Rp 70.000), diikuti **Basis Data** (33; 28,57%; Rp 143.000), **Sistem Informasi Manajemen** (27), dan **Data Warehouse** (25). Keterlambatan tertinggi di subjek ini: *Jaringan Komputer (ed. 3)* sebesar 58,82%. | `screenshots/04_olap_drilldown.png` |
| **Slice** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.rata_lama_pinjam`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `anggota.prodi` · **Filter (1 dimensi):** `anggota.jenis_anggota = Mahasiswa` | Memotong kubus khusus segmen Mahasiswa (571 peminjaman): **Manajemen** tertinggi (106 pinjam; rata-rata 17,02 hari; 39,78% terlambat; denda Rp 650.000), diikuti **Sains Data** (100), **Informatika** (93), **Akuntansi** (89), **Sistem Informasi** (84), **Teknik Industri** (59), dan **Teknik Sipil** (40). | `screenshots/05_olap_slice.png` |
| **Dice** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat`, `peminjaman.total_denda` · **Dimension:** `buku.subjek` · **Filter (3 dimensi):** `eksemplar.lokasi = Ruang Baca FIK` **DAN** `anggota.jenis_anggota = Mahasiswa` **DAN** `peminjaman.waktu_pinjam` rentang `2026-08-01 s.d. 2026-10-31` | Sub-kubus menghasilkan 186 peminjaman: **Karya Umum & Komputer** mendominasi (80 pinjam; 31,08%; Rp 442.000), diikuti Ilmu Sosial (32; 23,33%; Rp 116.000), Manajemen & Bisnis (32; 33,33%; Rp 319.000), Sains (29; 25,00%; Rp 85.000), dan Teknologi (13; 41,67%; Rp 62.000). | `screenshots/06_olap_dice.png` |
| **Pivot** | **Measures:** `peminjaman.jumlah_peminjaman`, `peminjaman.persen_terlambat` · **Baris (X):** `buku.subjek` × **Kolom (Y):** `eksemplar.lokasi` (tampilan Table Pivot) | Matriks silang 5 subjek × 2 lokasi: **Perpustakaan Pusat** unggul di hampir semua subjek (mis. Karya Umum & Komputer 193 vs 95; Teknologi 66 vs 17; Sains 67 vs 35; Manajemen & Bisnis 45 vs 44), **kecuali Ilmu Sosial** di mana **Ruang Baca FIK lebih tinggi** (40 pinjam vs 27 di Pusat). | `screenshots/07_olap_pivot.png` |

---

## 4. Jawaban Pertanyaan Bisnis

### 1. Subjek dan judul apa yang paling sering dipinjam? (drill-down)
- **Subjek paling sering dipinjam:** **Karya Umum & Komputer** dengan **288 peminjaman** (45,8% dari 629 total peminjaman), disusul *Sains* (102), *Manajemen & Bisnis* (89), *Teknologi* (83), dan *Ilmu Sosial* (67).
- **Judul terbanyak hasil drill-down pada subjek Karya Umum & Komputer:** **Rekayasa Perangkat Lunak** (**37 peminjaman**), diikuti **Basis Data** (**33**), **Sistem Informasi Manajemen** (**27**), **Data Warehouse** (**25**), serta **Pemrograman Python** dan **Struktur Data** (masing-masing **23**).
- *(Catatan lintas semua subjek: secara keseluruhan di semua subjek, judul yang paling banyak dipinjam adalah **Manajemen Proyek TI** pada subjek **Teknologi** sebanyak **39 peminjaman** dari 5 eksemplar = 7,80 pinjam/eksemplar.)*
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` dan `screenshots/04_olap_drilldown.png`.

### 2. Berapa persen pengembalian terlambat, dan berapa total denda?
- **Persentase pengembalian terlambat:** **32,8%** (eksak: **32,77%**, yaitu **173** pengembalian terlambat dari **528** peminjaman yang sudah kembali).
- **Total denda keseluruhan (Agustus–15 November 2026):** **Rp 3.069.000** (termasuk 4 buku hilang di bulan Agustus senilai 4 × Rp 150.000 = Rp 600.000 dan denda keterlambatan Rp 1.000/hari sebesar Rp 2.469.000).
- **Rincian per bulan pinjam:**
  - Agustus 2026: 217 pinjam, 213 kembali, 80 terlambat (37,56%), 4 hilang, denda **Rp 1.770.000**
  - September 2026: 170 pinjam, 167 kembali, 70 terlambat (41,92%), 3 masih terbuka, denda **Rp 1.105.000**
  - Oktober 2026: 168 pinjam, 130 kembali, 23 terlambat (17,69%), 38 masih terbuka, denda **Rp 194.000**
  - November 2026 (1–15 Nov): 74 pinjam, 18 kembali, 0 terlambat (0,00%), 56 masih terbuka, denda **Rp 0**
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` (KPI *Pengembalian terlambat* & *Total denda*) dan `screenshots/02_cek_terakhir_semua_ok.png`.

### 3. Berapa peminjaman yang masih terbuka per 15 November 2026?
- **Total peminjaman masih terbuka (`status_pinjam = Dipinjam`):** **97 peminjaman** (tersebar di Perpustakaan Pusat **60** dan Ruang Baca FIK **37**; terdiri dari 3 pinjaman September, 38 pinjaman Oktober, dan 56 pinjaman November).
- **Analisis jatuh tempo per 15 November 2026:** Dari 97 peminjaman yang masih terbuka tersebut, **31 peminjaman sudah melewati tanggal jatuh tempo** (`tgl_jatuh_tempo < 2026-11-15`) dan **66 peminjaman masih dalam batas waktu**.
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` (KPI *Masih dipinjam = 97*) dan `screenshots/02_cek_terakhir_semua_ok.png`.

### 4. Prodi mana yang paling aktif meminjam, dan lokasi mana yang paling ramai?
- **Prodi paling aktif meminjam:** **Manajemen** (**106 peminjaman**), diikuti oleh **Sains Data** (**100**), **Informatika** (**93**), **Akuntansi** (**89**), **Sistem Informasi** (**84**), **Teknik Industri** (**59**), kategori `(bukan mahasiswa)` yaitu Dosen & Tendik (**58**), serta **Teknik Sipil** (**40**).
- **Lokasi paling ramai:** **Perpustakaan Pusat** dengan **398 peminjaman** (63,3% dari total; 60 terbuka; tingkat terlambat 34,23%; denda Rp 1.973.000), dibandingkan **Ruang Baca FIK** dengan **231 peminjaman** (36,7%; 37 terbuka; tingkat terlambat 30,21%; denda Rp 1.096.000).
- **Screenshot bukti:** `screenshots/08_dashboard_drilldown.png` (grafik *Peminjaman per bulan per lokasi* & *Peminjaman per prodi*) dan `screenshots/07_olap_pivot.png`.

### Catatan Analisis Pelengkap (Menjawab Poin Tambahan Panduan Halaman 8)
- **Rata-rata lama pinjam (yang sudah kembali = 16,58 hari):** menurut jenis anggota, **Mahasiswa** rata-rata **15,61 hari** (571 pinjam, 32,16% terlambat), **Tendik** **24,10 hari** (15 pinjam, 40,00% terlambat), dan **Dosen** **28,55 hari** (43 pinjam, 39,39% terlambat). Menurut subjek, terlama adalah *Manajemen & Bisnis* (18,01 hari) dan tersingkat *Teknologi* (14,44 hari).
- **Subjek dan judul jarang dipinjam dibanding jumlah eksemplarnya:** Subjek **Sastra** memiliki **3 judul dengan 13 eksemplar** (*Antologi Puisi Kampus* 4 eks, *Cerita Rakyat Jawa Timur* 4 eks, *Laskar Kata* 5 eks) yang **sama sekali belum pernah dipinjam (0 peminjaman; rasio 0,00)**. Di antara subjek yang pernah dipinjam, pemanfaatan terendah terdapat pada *Manajemen Pemasaran* (5 pinjam / 2 eksemplar = 2,50).

---

## 5. Temuan dan Rekomendasi untuk Pengelola

Tingkat keterlambatan pengembalian buku tergolong tinggi (**32,8%** dari 528 pengembalian, menghasilkan denda **Rp 3.069.000**, dengan **31 dari 97 peminjaman terbuka per 15 November sudah melewati jatuh tempo**), khususnya pada subjek *Manajemen & Bisnis* (41,1% terlambat) serta segmen Dosen/Tendik (39–40% terlambat). Di sisi koleksi, terdapat ketimpangan utilisasi yang tajam antara buku bertema TI/Komputer (*Manajemen Proyek TI* 7,8 pinjam/eksemplar dan *Rekayasa Perangkat Lunak* 7,4 pinjam/eksemplar) dibanding seluruh koleksi *Sastra* (13 eksemplar dengan **0 peminjaman**). Pengelola disarankan mengaktifkan notifikasi pengingat otomatis H-2 sebelum jatuh tempo (via email/WhatsApp kampus) untuk menekan keterlambatan, sekaligus memprioritaskan penambahan eksemplar pada judul-judul inti TI/Manajemen serta mengadakan program promosi/pojok baca agar koleksi *Sastra* termanfaatkan.

---

## 6. Dokumentasi Fitur Bonus

### Bonus 1 — Keamanan Cube Core (Mode Produksi & Verifikasi JWT)
- `cube/.env` diuji pada mode produksi (`CUBEJS_DEV_MODE=false`, `NODE_ENV=production`, `CUBEJS_CACHE_AND_QUEUE_DRIVER=memory`) dengan `CUBEJS_API_SECRET` khusus, lalu dijalankan `npm run uji-token`:
  - `tanpa token`: **403**
  - `token asal-asalan`: **403**
  - `JWT kunci salah`: **403**
  - `JWT sah`: **200**
- Pengujian query aktual ke `POST /cubejs-api/v1/load` menggunakan JWT hasil `npm run token` (`node tools/buat-token.mjs`) berhasil mengembalikan `200 OK` (`jumlah_peminjaman = 629`, `persen_terlambat = 32,77%`).
- **Screenshot bukti:** `screenshots/09_bonus_jwt_uji_token.png`. *(Catatan: setelah pengujian selesai, konfigurasi lokal dikembalikan ke mode dev agar Cube Playground dapat diperagakan pada sesi demo 10 menit.)*

### Bonus 2 — Workflow Apache Hop (`hop/etl_full_load.hwf`)
- Dibuat project Apache Hop 2.20.0 pada folder `hop/` dengan koneksi MySQL `perpus_dw` (`hop/metadata/rdbms/perpus_dw.json`) dan workflow `hop/etl_full_load.hwf` berisi action *SQL Script* berurutan:
  1. `Start`
  2. `1. Set Jendela Full (20_jendela_full.sql)` — membuka batch `FULL` pada `etl_batch`
  3. `2. Jalankan ETL (30_etl.sql)` — memuat `dim_buku`, `dim_eksemplar`, `dim_anggota` (SCD 2), dan `fact_peminjaman` (upsert)
  4. `3. Selesai` — mencatat log penyelesaian workflow
- Diuji langsung menggunakan `hop-run.bat -j kit_c_perpus -r local -f ...\hop\etl_full_load.hwf` sebagai pengganti `jalankan.bat full`: workflow selesai dengan `exit code 0` dalam **1,439 detik** dan hasil `jalankan.bat cek` menunjukkan **6/6 baris `OK`** (555 peminjaman, 105 terbuka, 446 kembali, 144 terlambat, denda Rp 2.439.000, 220 anggota).
- **Screenshot bukti:** `screenshots/10_bonus_apache_hop.png`.
