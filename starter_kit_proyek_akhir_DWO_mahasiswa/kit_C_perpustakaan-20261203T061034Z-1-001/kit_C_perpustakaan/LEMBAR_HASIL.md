# Lembar Hasil — Kasus C: Perpustakaan kampus

Kelompok: …………………… Anggota (nama/NPM/peran): ……………………………………………

## 1. Rekonsiliasi (tempel hasil `cek`)

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Cek pertama yang BEDA (sebelum TODO-C1) | Ya / Tidak | baris yang BEDA dan angkanya: |
| Setelah full load, sesudah TODO-C1 | Ya / Tidak | |
| Setelah Jendela II | Ya / Tidak | |
| Setelah Jendela II dijalankan ulang (idempotent) | Ya / Tidak | |

Pertanyaan analisis: Setelah Jendela II, jumlah baris fakta tetap 629 (555 + 74). Jelaskan kenapa tidak bertambah 70 baris lagi.

Jawaban:

## 2. TODO

- [ ] TODO-C1 (ETL): perbarui baris peminjaman lama yang berubah (upsert), bukan diabaikan — jelaskan perubahan yang kalian buat:
- [ ] TODO-C2 (Cube): measure non-aditif `persen_terlambat` — mengapa harus `type: number`, bukan `avg` atau `sum`?
- [ ] TODO-C3 (dashboard): KPI "Pengembalian terlambat" dan grafik "Peminjaman per prodi (10 teratas)"

## 3. Lima operasi OLAP (di Playground atau dashboard)

| Operasi | Yang kalian lakukan (measure, dimensi, filter) | Hasil singkat |
|---|---|---|
| Roll-up | | |
| Drill-down | | |
| Slice | | |
| Dice | | |
| Pivot | | |

## 4. Pertanyaan bisnis

1. Subjek dan judul apa yang paling sering dipinjam? (drill-down)

   Jawaban (sertakan angka dan screenshot):

2. Berapa persen pengembalian terlambat, dan berapa total denda?

   Jawaban (sertakan angka dan screenshot):

3. Berapa peminjaman yang masih terbuka per 15 November 2026?

   Jawaban (sertakan angka dan screenshot):

4. Prodi mana yang paling aktif meminjam, dan lokasi mana yang paling ramai?

   Jawaban (sertakan angka dan screenshot):

## 5. Satu temuan atau rekomendasi untuk pengelola (2–3 kalimat)

