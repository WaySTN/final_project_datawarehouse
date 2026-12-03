# Lembar Hasil — Kasus B: Klinik Pratama — pemakaian dan stok obat

Kelompok: …………………… Anggota (nama/NPM/peran): ……………………………………………

## 1. Rekonsiliasi (tempel hasil `cek`)

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Cek pertama yang BEDA (sebelum TODO-B1) | Ya / Tidak | baris yang BEDA dan angkanya: |
| Setelah full load, sesudah TODO-B1 | Ya / Tidak | |
| Setelah Jendela II | Ya / Tidak | |
| Setelah Jendela II dijalankan ulang (idempotent) | Ya / Tidak | |

Pertanyaan analisis: Setelah Jendela I, stok Parasetamol klinik 2 per 31 Okt masih 1.171; setelah Jendela II menjadi 1.146. Jelaskan kenapa snapshot lama ikut berubah.

Jawaban:

## 2. TODO

- [ ] TODO-B1 (ETL): ubah tahun lahir menjadi kelompok umur (privasi pasien) — jelaskan perubahan yang kalian buat:
- [ ] TODO-B2 (Cube): measure semi-aditif `rata_stok_harian` — mengapa harus `type: number`, bukan `avg` atau `sum`?
- [ ] TODO-B3 (dashboard): KPI "Rata-rata stok harian" dan grafik "Pemakaian obat per kelompok umur"

## 3. Lima operasi OLAP (di Playground atau dashboard)

| Operasi | Yang kalian lakukan (measure, dimensi, filter) | Hasil singkat |
|---|---|---|
| Roll-up | | |
| Drill-down | | |
| Slice | | |
| Dice | | |
| Pivot | | |

## 4. Pertanyaan bisnis

1. Kelas terapi dan obat apa yang paling banyak dipakai? (drill-down)

   Jawaban (sertakan angka dan screenshot):

2. Kelompok umur mana yang paling banyak memakai obat?

   Jawaban (sertakan angka dan screenshot):

3. Pilih Parasetamol 500 mg di filter Obat: kapan stok paling rendah, dan apakah pernah di bawah stok minimum?

   Jawaban (sertakan angka dan screenshot):

4. Mengapa stok akhir tidak boleh dijumlah antar hari? Bandingkan "Rata-rata stok harian" bulan Oktober dengan jumlah stok akhir 31 hari.

   Jawaban (sertakan angka dan screenshot):

## 5. Satu temuan atau rekomendasi untuk pengelola (2–3 kalimat)

