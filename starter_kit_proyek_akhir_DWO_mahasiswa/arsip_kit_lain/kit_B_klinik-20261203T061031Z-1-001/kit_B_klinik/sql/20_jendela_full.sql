-- Jendela FULL LOAD: semua data dengan updated_at sebelum 1 November 2026.
INSERT INTO etl_batch (jenis, w_start, w_end) VALUES ('FULL', '1900-01-01 00:00:00', '2026-11-01 00:00:00');
