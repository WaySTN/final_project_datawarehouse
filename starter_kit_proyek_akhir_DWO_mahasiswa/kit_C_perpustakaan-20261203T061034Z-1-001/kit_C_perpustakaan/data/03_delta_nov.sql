-- Studi Kasus C — Perpustakaan: siklus peminjaman (accumulating snapshot)
-- DATA SIMULASI / SIMULATED DATA — generated with a fixed seed; not real records.
-- Tested on MariaDB 10.x (MySQL-compatible) and PostgreSQL 18.

UPDATE anggota SET status_anggota = 'Lulus', updated_at = '2026-11-05 09:00:00' WHERE id_anggota IN (13, 15, 17, 26, 32, 46);
UPDATE anggota SET prodi = 'Sains Data', updated_at = '2026-11-03 10:00:00' WHERE id_anggota = 76;

-- existing loans that changed (returned, extended, lost)
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-17', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-01', denda = 45000.00, status_pinjam = 'Kembali', updated_at = '2026-11-01 14:50:00' WHERE id_pinjam = 127;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-21', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-05', denda = 45000.00, status_pinjam = 'Kembali', updated_at = '2026-11-05 14:50:00' WHERE id_pinjam = 242;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-25', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-06', denda = 42000.00, status_pinjam = 'Kembali', updated_at = '2026-11-06 14:49:00' WHERE id_pinjam = 284;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-28', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-07', denda = 40000.00, status_pinjam = 'Kembali', updated_at = '2026-11-07 14:10:00' WHERE id_pinjam = 290;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-28', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-03', denda = 36000.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:23:00' WHERE id_pinjam = 300;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-09-29', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-06', denda = 38000.00, status_pinjam = 'Kembali', updated_at = '2026-11-06 14:32:00' WHERE id_pinjam = 306;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-15', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-02', denda = 18000.00, status_pinjam = 'Kembali', updated_at = '2026-11-02 14:50:00' WHERE id_pinjam = 309;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-07', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-10', denda = 34000.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:41:00' WHERE id_pinjam = 320;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-01', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-14', denda = 44000.00, status_pinjam = 'Kembali', updated_at = '2026-11-14 14:41:00' WHERE id_pinjam = 323;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-23', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-12', denda = 20000.00, status_pinjam = 'Kembali', updated_at = '2026-11-12 14:46:00' WHERE id_pinjam = 353;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-25', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-02', denda = 8000.00, status_pinjam = 'Kembali', updated_at = '2026-11-02 14:27:00' WHERE id_pinjam = 368;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-07', denda = 26000.00, status_pinjam = 'Kembali', updated_at = '2026-11-07 14:27:00' WHERE id_pinjam = 373;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-20', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-15', denda = 26000.00, status_pinjam = 'Kembali', updated_at = '2026-11-15 14:18:00' WHERE id_pinjam = 379;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-09', denda = 27000.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:14:00' WHERE id_pinjam = 380;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-14', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-11', denda = 28000.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:13:00' WHERE id_pinjam = 383;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-15', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-04', denda = 20000.00, status_pinjam = 'Kembali', updated_at = '2026-11-04 14:56:00' WHERE id_pinjam = 388;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-19', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-11', denda = 23000.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:52:00' WHERE id_pinjam = 397;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-19', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-01', denda = 13000.00, status_pinjam = 'Kembali', updated_at = '2026-11-01 14:42:00' WHERE id_pinjam = 400;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-27', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-03', denda = 7000.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:04:00' WHERE id_pinjam = 417;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-28', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-11', denda = 14000.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:47:00' WHERE id_pinjam = 421;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-21', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-07', denda = 17000.00, status_pinjam = 'Kembali', updated_at = '2026-11-07 14:36:00' WHERE id_pinjam = 422;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-29', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-02', denda = 4000.00, status_pinjam = 'Kembali', updated_at = '2026-11-02 14:32:00' WHERE id_pinjam = 424;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-04', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-02', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-02 14:17:00' WHERE id_pinjam = 454;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-28', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-15', denda = 18000.00, status_pinjam = 'Kembali', updated_at = '2026-11-15 14:47:00' WHERE id_pinjam = 457;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-29', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-01', denda = 3000.00, status_pinjam = 'Kembali', updated_at = '2026-11-01 14:37:00' WHERE id_pinjam = 463;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-29', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-11', denda = 13000.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:49:00' WHERE id_pinjam = 465;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-10-30', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-03', denda = 4000.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:41:00' WHERE id_pinjam = 472;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-02', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-11', denda = 9000.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:50:00' WHERE id_pinjam = 478;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-10', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:08:00' WHERE id_pinjam = 491;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-02 10:00:00' WHERE id_pinjam = 493;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-03', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-01', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-01 14:27:00' WHERE id_pinjam = 494;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-03', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-09', denda = 6000.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:55:00' WHERE id_pinjam = 497;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-21', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-09', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:13:00' WHERE id_pinjam = 500;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-08', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-08 14:26:00' WHERE id_pinjam = 501;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-05', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-03', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:25:00' WHERE id_pinjam = 502;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-05', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-04', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-04 14:38:00' WHERE id_pinjam = 504;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-09', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:08:00' WHERE id_pinjam = 505;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-22', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-13', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-13 14:04:00' WHERE id_pinjam = 510;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-15', denda = 2000.00, status_pinjam = 'Kembali', updated_at = '2026-11-15 14:59:00' WHERE id_pinjam = 512;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-09', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-05', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-05 14:02:00' WHERE id_pinjam = 513;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-09', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-09', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:25:00' WHERE id_pinjam = 514;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-09', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-05', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-05 14:13:00' WHERE id_pinjam = 516;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-09', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-04', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-04 14:28:00' WHERE id_pinjam = 519;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-09', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-01', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-01 14:38:00' WHERE id_pinjam = 520;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-25', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-12', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-12 14:49:00' WHERE id_pinjam = 522;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-17', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-13', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-13 14:33:00' WHERE id_pinjam = 523;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-03', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:12:00' WHERE id_pinjam = 524;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-05', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-05 14:36:00' WHERE id_pinjam = 528;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-17', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-13', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-13 14:56:00' WHERE id_pinjam = 529;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-02', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-02 14:24:00' WHERE id_pinjam = 530;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-10', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-04', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-04 14:30:00' WHERE id_pinjam = 531;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-11', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-10', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:17:00' WHERE id_pinjam = 532;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-11', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-03', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-03 14:18:00' WHERE id_pinjam = 533;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-11', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-07', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-07 14:53:00' WHERE id_pinjam = 534;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-09', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-09 14:42:00' WHERE id_pinjam = 537;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-19', jumlah_perpanjangan = 1, tgl_kembali = '2026-11-14', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-14 14:09:00' WHERE id_pinjam = 539;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-11', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-11 14:17:00' WHERE id_pinjam = 540;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-19', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-11 10:00:00' WHERE id_pinjam = 541;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-12', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-12 14:05:00' WHERE id_pinjam = 542;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-10', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:00:00' WHERE id_pinjam = 543;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-12', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-10', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:11:00' WHERE id_pinjam = 544;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-19', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-11 10:00:00' WHERE id_pinjam = 545;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-20', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-12 10:00:00' WHERE id_pinjam = 547;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-12', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-12 14:42:00' WHERE id_pinjam = 548;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-04', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-04 14:33:00' WHERE id_pinjam = 549;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-20', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-12 10:00:00' WHERE id_pinjam = 550;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-20', jumlah_perpanjangan = 1, tgl_kembali = NULL, denda = 0.00, status_pinjam = 'Dipinjam', updated_at = '2026-11-12 10:00:00' WHERE id_pinjam = 551;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-13', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-13 14:36:00' WHERE id_pinjam = 552;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-10', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-10 14:37:00' WHERE id_pinjam = 553;
UPDATE peminjaman SET tgl_jatuh_tempo = '2026-11-13', jumlah_perpanjangan = 0, tgl_kembali = '2026-11-07', denda = 0.00, status_pinjam = 'Kembali', updated_at = '2026-11-07 14:49:00' WHERE id_pinjam = 554;

INSERT INTO peminjaman (id_pinjam, id_eksemplar, id_anggota, tgl_pinjam, tgl_jatuh_tempo, jumlah_perpanjangan, tgl_kembali, denda, status_pinjam, updated_at) VALUES
(556, 35, 106, '2026-11-02', '2026-11-16', 0, NULL, 0.00, 'Dipinjam', '2026-11-02 09:28:00'),
(557, 121, 152, '2026-11-02', '2026-11-16', 0, NULL, 0.00, 'Dipinjam', '2026-11-02 11:20:00'),
(558, 15, 206, '2026-11-02', '2026-11-16', 0, '2026-11-12', 0.00, 'Kembali', '2026-11-12 14:27:00'),
(559, 23, 116, '2026-11-02', '2026-11-16', 0, '2026-11-06', 0.00, 'Kembali', '2026-11-06 14:59:00'),
(560, 76, 131, '2026-11-02', '2026-11-16', 0, NULL, 0.00, 'Dipinjam', '2026-11-02 15:40:00'),
(561, 68, 162, '2026-11-02', '2026-11-16', 0, NULL, 0.00, 'Dipinjam', '2026-11-02 10:14:00'),
(562, 40, 86, '2026-11-02', '2026-11-16', 0, '2026-11-12', 0.00, 'Kembali', '2026-11-12 14:15:00'),
(563, 3, 198, '2026-11-02', '2026-11-16', 0, '2026-11-10', 0.00, 'Kembali', '2026-11-10 14:53:00'),
(564, 53, 187, '2026-11-02', '2026-11-16', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:35:00'),
(565, 33, 181, '2026-11-02', '2026-11-16', 0, '2026-11-07', 0.00, 'Kembali', '2026-11-07 14:54:00'),
(566, 64, 97, '2026-11-02', '2026-11-16', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:54:00'),
(567, 125, 55, '2026-11-02', '2026-11-23', 1, NULL, 0.00, 'Dipinjam', '2026-11-15 10:00:00'),
(568, 83, 117, '2026-11-03', '2026-11-17', 0, NULL, 0.00, 'Dipinjam', '2026-11-03 13:26:00'),
(569, 66, 80, '2026-11-03', '2026-11-17', 0, NULL, 0.00, 'Dipinjam', '2026-11-03 08:57:00'),
(570, 10, 42, '2026-11-03', '2026-11-17', 0, NULL, 0.00, 'Dipinjam', '2026-11-03 11:19:00'),
(571, 94, 37, '2026-11-03', '2026-11-17', 0, '2026-11-06', 0.00, 'Kembali', '2026-11-06 14:50:00'),
(572, 7, 172, '2026-11-03', '2026-11-17', 0, NULL, 0.00, 'Dipinjam', '2026-11-03 08:24:00'),
(573, 25, 136, '2026-11-03', '2026-11-17', 0, '2026-11-12', 0.00, 'Kembali', '2026-11-12 14:20:00'),
(574, 81, 33, '2026-11-03', '2026-11-17', 0, NULL, 0.00, 'Dipinjam', '2026-11-03 15:38:00'),
(575, 28, 170, '2026-11-04', '2026-11-18', 0, NULL, 0.00, 'Dipinjam', '2026-11-04 08:28:00'),
(576, 128, 211, '2026-11-04', '2026-11-18', 0, NULL, 0.00, 'Dipinjam', '2026-11-04 11:41:00'),
(577, 9, 156, '2026-11-04', '2026-11-18', 0, NULL, 0.00, 'Dipinjam', '2026-11-04 11:52:00'),
(578, 129, 196, '2026-11-04', '2026-11-18', 0, '2026-11-12', 0.00, 'Kembali', '2026-11-12 14:15:00'),
(579, 71, 198, '2026-11-04', '2026-11-18', 0, NULL, 0.00, 'Dipinjam', '2026-11-04 15:22:00'),
(580, 60, 34, '2026-11-04', '2026-11-18', 0, NULL, 0.00, 'Dipinjam', '2026-11-04 08:53:00'),
(581, 43, 110, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 08:05:00'),
(582, 77, 58, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 15:22:00'),
(583, 6, 172, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 13:49:00'),
(584, 87, 61, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 13:48:00'),
(585, 86, 182, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 08:42:00'),
(586, 57, 80, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 15:05:00'),
(587, 56, 31, '2026-11-05', '2026-11-19', 0, NULL, 0.00, 'Dipinjam', '2026-11-05 08:53:00'),
(588, 23, 43, '2026-11-06', '2026-11-20', 0, '2026-11-13', 0.00, 'Kembali', '2026-11-13 14:40:00'),
(589, 69, 89, '2026-11-06', '2026-11-20', 0, '2026-11-08', 0.00, 'Kembali', '2026-11-08 14:25:00'),
(590, 4, 43, '2026-11-06', '2026-11-20', 0, NULL, 0.00, 'Dipinjam', '2026-11-06 09:00:00'),
(591, 69, 106, '2026-11-09', '2026-11-23', 0, '2026-11-11', 0.00, 'Kembali', '2026-11-11 14:13:00'),
(592, 34, 38, '2026-11-09', '2026-11-23', 0, NULL, 0.00, 'Dipinjam', '2026-11-09 11:15:00'),
(593, 52, 210, '2026-11-09', '2026-11-23', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:59:00'),
(594, 127, 14, '2026-11-09', '2026-11-23', 0, '2026-11-13', 0.00, 'Kembali', '2026-11-13 14:41:00'),
(595, 12, 82, '2026-11-09', '2026-11-23', 0, NULL, 0.00, 'Dipinjam', '2026-11-09 10:20:00'),
(596, 89, 187, '2026-11-09', '2026-11-23', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:28:00'),
(597, 33, 68, '2026-11-09', '2026-11-23', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:54:00'),
(598, 113, 196, '2026-11-09', '2026-11-23', 0, NULL, 0.00, 'Dipinjam', '2026-11-09 08:51:00'),
(599, 61, 130, '2026-11-09', '2026-11-23', 0, NULL, 0.00, 'Dipinjam', '2026-11-09 14:49:00'),
(600, 3, 154, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 13:22:00'),
(601, 90, 201, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 11:46:00'),
(602, 2, 140, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 12:44:00'),
(603, 70, 219, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 15:34:00'),
(604, 51, 174, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 13:41:00'),
(605, 20, 93, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 12:02:00'),
(606, 5, 53, '2026-11-10', '2026-11-24', 0, NULL, 0.00, 'Dipinjam', '2026-11-10 10:30:00'),
(607, 93, 148, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 09:59:00'),
(608, 122, 79, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 13:51:00'),
(609, 48, 116, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 13:31:00'),
(610, 91, 176, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 13:32:00'),
(611, 21, 203, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 08:32:00'),
(612, 14, 103, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 13:47:00'),
(613, 116, 67, '2026-11-11', '2026-11-25', 0, NULL, 0.00, 'Dipinjam', '2026-11-11 10:54:00'),
(614, 74, 131, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 14:17:00'),
(615, 72, 108, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 10:09:00'),
(616, 40, 211, '2026-11-12', '2026-11-26', 0, '2026-11-15', 0.00, 'Kembali', '2026-11-15 14:24:00'),
(617, 69, 147, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 13:29:00'),
(618, 15, 153, '2026-11-12', '2026-12-12', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 15:30:00'),
(619, 25, 43, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 10:13:00'),
(620, 114, 31, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 09:23:00'),
(621, 37, 168, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 14:42:00'),
(622, 92, 114, '2026-11-12', '2026-12-12', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 15:15:00'),
(623, 79, 120, '2026-11-12', '2026-11-26', 0, NULL, 0.00, 'Dipinjam', '2026-11-12 09:43:00'),
(624, 23, 36, '2026-11-13', '2026-11-27', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 08:31:00'),
(625, 19, 45, '2026-11-13', '2026-11-27', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 10:19:00'),
(626, 95, 144, '2026-11-13', '2026-11-27', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 10:07:00'),
(627, 55, 85, '2026-11-13', '2026-12-13', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 08:58:00'),
(628, 62, 21, '2026-11-13', '2026-11-27', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 11:34:00'),
(629, 94, 205, '2026-11-13', '2026-11-27', 0, NULL, 0.00, 'Dipinjam', '2026-11-13 08:08:00');

UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 22;
UPDATE eksemplar SET status_eksemplar = 'Dipinjam', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 23;
UPDATE eksemplar SET status_eksemplar = 'Dipinjam', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 25;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 29;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 31;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 33;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 52;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 53;
UPDATE eksemplar SET status_eksemplar = 'Dipinjam', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 60;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 63;
UPDATE eksemplar SET status_eksemplar = 'Dipinjam', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 68;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 75;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 88;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 89;
UPDATE eksemplar SET status_eksemplar = 'Dipinjam', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 121;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 126;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 127;
UPDATE eksemplar SET status_eksemplar = 'Tersedia', updated_at = '2026-11-15 20:00:00' WHERE id_eksemplar = 129;
