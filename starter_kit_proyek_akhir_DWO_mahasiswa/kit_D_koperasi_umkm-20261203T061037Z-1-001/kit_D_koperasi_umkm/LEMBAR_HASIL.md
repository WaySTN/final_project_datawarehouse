# Lembar Hasil — Kasus D: Koperasi UMKM Kriya — penjualan dan retur

Kelompok: …………………… Anggota (nama/NPM/peran): ……………………………………………

## 1. Rekonsiliasi (tempel hasil `cek`)

| Tahap | Semua OK? | Catatan |
|---|---|---|
| Cek pertama yang BEDA (sebelum TODO-D1) | Ya / Tidak | baris yang BEDA dan angkanya: |
| Setelah full load, sesudah TODO-D1 | Ya / Tidak | |
| Setelah Jendela II | Ya / Tidak | |
| Setelah Jendela II dijalankan ulang (idempotent) | Ya / Tidak | |

Pertanyaan analisis: Setelah full load DW berisi 769 pesanan, padahal tabel pesanan Agustus–Oktober berisi 775. Cari 6 pesanan yang "hilang" dan jelaskan kapan mereka masuk DW.

Jawaban:

## 2. TODO

- [ ] TODO-D1 (ETL): diskon NULL harus dianggap 0 — jelaskan perubahan yang kalian buat:
- [ ] TODO-D2 (Cube): measure non-aditif `margin_pct` — mengapa harus `type: number`, bukan `avg` atau `sum`?
- [ ] TODO-D3 (dashboard): KPI "Margin" dan grafik drill-across "Tingkat retur per kategori"

## 3. Lima operasi OLAP (di Playground atau dashboard)

| Operasi | Yang kalian lakukan (measure, dimensi, filter) | Hasil singkat |
|---|---|---|
| Roll-up | | |
| Drill-down | | |
| Slice | | |
| Dice | | |
| Pivot | | |

## 4. Pertanyaan bisnis

1. Pengrajin dan produk mana yang paling laku? (drill-down)

   Jawaban (sertakan angka dan screenshot):

2. Channel mana yang penjualannya paling besar, dan bagaimana trennya per bulan?

   Jawaban (sertakan angka dan screenshot):

3. Berapa margin keseluruhan, dan kategori mana yang tingkat returnya paling tinggi?

   Jawaban (sertakan angka dan screenshot):

4. Apakah promo 10.10 terlihat di data? (filter Channel = Marketplace, bulan Oktober)

   Jawaban (sertakan angka dan screenshot):

## 5. Satu temuan atau rekomendasi untuk pengelola (2–3 kalimat)

