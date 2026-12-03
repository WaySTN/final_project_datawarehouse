// Konfigurasi dashboard Kasus C — Perpustakaan. Ubah file ini, bukan app.js.
window.DASH = {
  title: 'Dashboard Layanan Sirkulasi Perpustakaan',
  subtitle: 'Peminjaman buku menurut tanggal pinjam, Agustus–November 2026',
  apiUrl: 'http://localhost:4000/cubejs-api/v1',
  token: 'dev-mode-token',
  range: ['2026-08-01', '2026-11-15'],
  months: [['2026-08', 'Agustus'], ['2026-09', 'September'], ['2026-10', 'Oktober'], ['2026-11', 'November (1–15)']],
  time: { peminjaman: 'peminjaman.waktu_pinjam' },
  filters: [
    { id: 'jenis', label: 'Jenis anggota', member: 'anggota.jenis_anggota' },
    { id: 'lokasi', label: 'Lokasi', member: 'eksemplar.lokasi' },
  ],
  kpis: [
    { label: 'Jumlah peminjaman', measure: 'peminjaman.jumlah_peminjaman', fmt: 'int' },
    { label: 'Masih dipinjam', measure: 'peminjaman.masih_dipinjam', fmt: 'int', note: 'belum kembali' },
    { label: 'Rata-rata lama pinjam', measure: 'peminjaman.rata_lama_pinjam', fmt: 'hari', note: 'yang sudah kembali' },
    { label: 'Total denda', measure: 'peminjaman.total_denda', fmt: 'rp' },
    // TODO-C3a (SELESAI): KPI Pengembalian terlambat memakai measure non-aditif persen_terlambat
    { label: 'Pengembalian terlambat', measure: 'peminjaman.persen_terlambat', fmt: 'pct', note: 'dari yang sudah kembali' },
  ],
  charts: [
    { id: 'c1', title: 'Peminjaman per bulan per lokasi', type: 'line', wide: true, granularity: 'month',
      measure: 'peminjaman.jumlah_peminjaman', seriesBy: 'eksemplar.lokasi', fmt: 'int' },
    { id: 'c2', title: 'Peminjaman per subjek', subtitle: 'klik batang untuk drill-down', type: 'barh',
      measure: 'peminjaman.jumlah_peminjaman', dimension: 'buku.subjek', fmt: 'int', drillTo: 'c3' },
    { id: 'c3', title: 'Judul', type: 'barh', measure: 'peminjaman.jumlah_peminjaman', dimension: 'buku.judul', fmt: 'int',
      limit: 10, drillFrom: { chart: 'c2', member: 'buku.subjek' } },
    // TODO-C3b (SELESAI): grafik batang Peminjaman per prodi (10 teratas)
    { id: 'c4', title: 'Peminjaman per prodi (10 teratas)', type: 'barh', wide: true,
      measure: 'peminjaman.jumlah_peminjaman', dimension: 'anggota.prodi', fmt: 'int', limit: 10 },
  ],
};
