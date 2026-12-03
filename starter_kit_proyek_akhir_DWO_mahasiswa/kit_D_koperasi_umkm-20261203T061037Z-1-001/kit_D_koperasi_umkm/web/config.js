// Konfigurasi dashboard Kasus D — Koperasi UMKM. Ubah file ini, bukan app.js.
window.DASH = {
  title: 'Dashboard Penjualan Koperasi UMKM Kriya',
  subtitle: 'Penjualan dan retur, Agustus–November 2026',
  apiUrl: 'http://localhost:4000/cubejs-api/v1',
  token: 'dev-mode-token',
  range: ['2026-08-01', '2026-11-15'],
  months: [['2026-08', 'Agustus'], ['2026-09', 'September'], ['2026-10', 'Oktober'], ['2026-11', 'November (1–15)']],
  time: { penjualan: 'penjualan.waktu', retur: 'retur.waktu' },
  filters: [
    { id: 'channel', label: 'Channel', member: 'channel.nama_channel' },
    { id: 'tipe', label: 'Tipe pelanggan', member: 'pelanggan.tipe_pelanggan' },
  ],
  kpis: [
    { label: 'Penjualan bersih', measure: 'penjualan.penjualan_bersih', fmt: 'rp', note: 'pesanan selesai' },
    { label: 'Pesanan selesai', measure: 'penjualan.jumlah_pesanan', fmt: 'int' },
    { label: 'Qty diretur', measure: 'retur.qty_retur', fmt: 'int', note: 'menurut tanggal retur' },
    // TODO-D3a (dashboard): setelah TODO-D2 selesai, tambahkan KPI "Margin" dengan measure
    //   'penjualan.margin_pct' dan fmt 'pct'.
  ],
  charts: [
    { id: 'c1', title: 'Penjualan bersih per bulan per channel', type: 'line', wide: true, granularity: 'month',
      measure: 'penjualan.penjualan_bersih', seriesBy: 'channel.nama_channel', fmt: 'rp', axisFmt: 'jt' },
    { id: 'c2', title: 'Penjualan per pengrajin', subtitle: 'klik batang untuk drill-down', type: 'barh',
      measure: 'penjualan.penjualan_bersih', dimension: 'produk.pengrajin', fmt: 'rp', axisFmt: 'jt', drillTo: 'c3' },
    { id: 'c3', title: 'Produk', type: 'barh', measure: 'penjualan.penjualan_bersih', dimension: 'produk.nama_produk',
      fmt: 'rp', axisFmt: 'jt', drillFrom: { chart: 'c2', member: 'produk.pengrajin' } },
    // TODO-D3b (dashboard, drill-across): tambahkan grafik batang "Tingkat retur per kategori" (wide: true)
    //   dengan dimension 'produk.kategori', compute: 'ratio', fmt: 'pct', dan dua seri:
    //   series: [{ measure: 'retur.qty_retur', label: 'Qty retur' }, { measure: 'penjualan.qty_terjual', label: 'Qty terjual' }]
    //   Dashboard menjalankan dua query terpisah (satu per fakta) lalu membagi hasilnya per kategori.
  ],
};
