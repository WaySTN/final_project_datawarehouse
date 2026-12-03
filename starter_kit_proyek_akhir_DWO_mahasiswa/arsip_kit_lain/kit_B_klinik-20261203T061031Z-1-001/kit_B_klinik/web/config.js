// Konfigurasi dashboard Kasus B — Klinik Pratama. Ubah file ini, bukan app.js.
window.DASH = {
  title: 'Dashboard Farmasi Klinik Pratama',
  subtitle: 'Pemakaian dan stok obat, Agustus–November 2026',
  apiUrl: 'http://localhost:4000/cubejs-api/v1',
  token: 'dev-mode-token',
  range: ['2026-08-01', '2026-11-15'],
  months: [['2026-08', 'Agustus'], ['2026-09', 'September'], ['2026-10', 'Oktober'], ['2026-11', 'November (1–15)']],
  time: { pemakaian: 'pemakaian.waktu', stok: 'stok.waktu' },
  filters: [
    { id: 'klinik', label: 'Klinik', member: 'klinik.nama_klinik' },
    { id: 'obat', label: 'Obat', member: 'obat.nama_obat' },
  ],
  kpis: [
    { label: 'Jumlah kunjungan', measure: 'pemakaian.jumlah_kunjungan', fmt: 'int', note: 'kunjungan dengan resep' },
    { label: 'Nilai obat keluar', measure: 'pemakaian.total_nilai', fmt: 'rp', note: 'qty × harga saat itu' },
    { label: 'Hari-obat di bawah minimum', measure: 'stok.kejadian_di_bawah_minimum', fmt: 'int', note: 'semakin kecil semakin baik' },
    // TODO-B3a (dashboard): setelah TODO-B2 selesai, tambahkan KPI "Rata-rata stok harian"
    //   dengan measure 'stok.rata_stok_harian' dan fmt 'int'.
  ],
  charts: [
    { id: 'c1', title: 'Stok akhir harian per klinik', subtitle: 'pilih satu obat di filter agar bermakna', type: 'line', wide: true,
      granularity: 'day', measure: 'stok.total_stok_akhir', seriesBy: 'klinik.nama_klinik', fmt: 'int' },
    { id: 'c2', title: 'Pemakaian per kelas terapi', subtitle: 'klik batang untuk drill-down', type: 'barh',
      measure: 'pemakaian.total_qty', dimension: 'obat.kelas_terapi', fmt: 'int', drillTo: 'c3' },
    { id: 'c3', title: 'Obat', type: 'barh', measure: 'pemakaian.total_qty', dimension: 'obat.nama_obat', fmt: 'int',
      drillFrom: { chart: 'c2', member: 'obat.kelas_terapi' } },
    // TODO-B3b (dashboard): tambahkan grafik batang "Pemakaian obat per kelompok umur" (wide: true)
    //   dengan measure 'pemakaian.total_qty' dan dimension 'pasien.kelompok_umur'.
    //   Grafik ini baru terisi benar setelah TODO-B1 (ETL kelompok umur) selesai.
  ],
};
