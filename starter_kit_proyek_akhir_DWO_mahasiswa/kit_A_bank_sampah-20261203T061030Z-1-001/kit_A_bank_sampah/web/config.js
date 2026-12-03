// Konfigurasi dashboard Kasus A — Bank Sampah. Ubah file ini, bukan app.js.
window.DASH = {
  title: 'Dashboard Bank Sampah Induk',
  subtitle: 'Setoran dan penarikan, Agustus–November 2026',
  apiUrl: 'http://localhost:4000/cubejs-api/v1',
  token: 'dev-mode-token',            // mode produksi: ganti dengan JWT dari tools/buat-token.mjs
  range: ['2026-08-01', '2026-11-15'],
  months: [['2026-08', 'Agustus'], ['2026-09', 'September'], ['2026-10', 'Oktober'], ['2026-11', 'November (1–15)']],
  time: { setoran: 'setoran.waktu', penarikan: 'penarikan.waktu' },   // dimensi waktu tiap cube fakta
  filters: [
    { id: 'unit', label: 'Unit', member: 'unit.nama_unit', cubes: ['setoran'] },
    { id: 'jenis', label: 'Jenis nasabah', member: 'nasabah.jenis_nasabah', cubes: ['setoran', 'penarikan'] },
  ],
  kpis: [
    { label: 'Total nilai setoran', measure: 'setoran.total_nilai', fmt: 'rp', note: 'Σ nilai (Rp)' },
    { label: 'Total berat', measure: 'setoran.total_berat_kg', fmt: 'kg', note: 'hanya jenis bersatuan kg' },
    { label: 'Nasabah aktif', measure: 'setoran.nasabah_aktif', fmt: 'int', note: 'nasabah unik yang menyetor' },
    { label: 'Jumlah setoran', measure: 'setoran.jumlah_setoran', fmt: 'int', note: 'nota unik' },
    // TODO-A3a (dashboard): setelah TODO-A2 selesai, tambahkan KPI "Rata-rata kg per setoran"
    //   dengan measure 'setoran.rata_kg_per_setoran' dan fmt 'kg'. Contoh format: lihat baris KPI di atas.
  ],
  charts: [
    { id: 'c1', title: 'Nilai setoran per bulan per unit', type: 'line', wide: true, granularity: 'month',
      measure: 'setoran.total_nilai', seriesBy: 'unit.nama_unit', fmt: 'rp', axisFmt: 'jt' },
    { id: 'c2', title: 'Nilai per kategori sampah', subtitle: 'klik batang untuk drill-down', type: 'barh',
      measure: 'setoran.total_nilai', dimension: 'jenis_sampah.kategori', fmt: 'rp', axisFmt: 'jt', drillTo: 'c3' },
    { id: 'c3', title: 'Jenis sampah', type: 'barh', measure: 'setoran.total_nilai', dimension: 'jenis_sampah.nama_jenis',
      fmt: 'rp', axisFmt: 'jt', drillFrom: { chart: 'c2', member: 'jenis_sampah.kategori' } },
    // TODO-A3b (dashboard): tambahkan grafik batang "Setoran vs penarikan per bulan" (wide: true,
    //   granularity: 'month') dengan dua seri: 'setoran.total_nilai' dan 'penarikan.total_penarikan'.
    //   Format seri: series: [{ measure: '...', label: '...' }, { measure: '...', label: '...' }]
  ],
};
