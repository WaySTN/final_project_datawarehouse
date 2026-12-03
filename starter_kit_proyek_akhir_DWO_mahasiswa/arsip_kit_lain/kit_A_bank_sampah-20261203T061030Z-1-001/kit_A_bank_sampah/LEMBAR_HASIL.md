# Lembar Hasil — Kasus A: Bank Sampah Induk

Kelompok: …………………… Anggota (nama/NPM/peran): ……………………………………………

## 1. Rekonsiliasi (tempel hasil `cek`)

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Cek pertama yang BEDA (sebelum TODO-A1) | Ya / Tidak | baris yang BEDA dan angkanya: |
| Setelah full load, sesudah TODO-A1 | Ya / Tidak | |
| Setelah Jendela II | Ya / Tidak | |
| Setelah Jendela II dijalankan ulang (idempotent) | Ya / Tidak | |

Pertanyaan analisis: Setelah Jendela I, baris "Inferred member yang belum lengkap" = 1. Setelah Jendela II kembali 0. Jelaskan kenapa.

Jawaban:

## 2. TODO

- [ ] TODO-A1 (ETL): buang data dobel (nomor setoran yang tersinkron dua kali) — jelaskan perubahan yang kalian buat:
- [ ] TODO-A2 (Cube): measure non-aditif `rata_kg_per_setoran` — mengapa harus `type: number`, bukan `avg` atau `sum`?
- [ ] TODO-A3 (dashboard): KPI "Rata-rata kg per setoran" dan grafik "Setoran vs penarikan per bulan" (dua fakta)

## 3. Lima operasi OLAP (di Playground atau dashboard)

| Operasi | Yang kalian lakukan (measure, dimensi, filter) | Hasil singkat |
|---|---|---|
| Roll-up | | |
| Drill-down | | |
| Slice | | |
| Dice | | |
| Pivot | | |

## 4. Pertanyaan bisnis

1. Berapa kg dan berapa rupiah sampah terkumpul per unit dan per bulan? Unit mana yang paling produktif?

   Jawaban (sertakan angka dan screenshot):

2. Apakah setoran botol PET naik setelah harga naik pada 1 Oktober 2026? (drill-down kategori Plastik, filter bulan)

   Jawaban (sertakan angka dan screenshot):

3. Berapa nasabah aktif tiap bulan?

   Jawaban (sertakan angka dan screenshot):

4. Berapa perbandingan saldo yang ditarik dengan nilai sampah yang disetor per bulan?

   Jawaban (sertakan angka dan screenshot):

## 5. Satu temuan atau rekomendasi untuk pengelola (2–3 kalimat)

