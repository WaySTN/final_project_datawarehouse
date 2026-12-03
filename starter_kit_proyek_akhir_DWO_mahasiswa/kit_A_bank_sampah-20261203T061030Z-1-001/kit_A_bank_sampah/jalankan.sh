#!/usr/bin/env bash
# Pemakaian: ./jalankan.sh [siapkan | full | delta | inc1 | inc2 | cek | semua]
set -e
cd "$(dirname "$0")"
MYSQL=${MYSQL:-mysql}
MYSQL_USER=${MYSQL_USER:-root}
MYSQL_PASS=${MYSQL_PASS:-}
OLTP=banksampah_oltp
DW=banksampah_dw
M=("$MYSQL" -u"$MYSQL_USER" --default-character-set=utf8mb4)
[ -n "$MYSQL_PASS" ] && M+=(-p"$MYSQL_PASS")
case "$1" in
  siapkan)
    echo "[siapkan] membuat ulang $OLTP dan $DW, memuat data Agustus-Oktober..."
    "${M[@]}" < sql/00_buat_database.sql
    "${M[@]}" $OLTP < data/01_schema.sql
    "${M[@]}" $OLTP < data/02_seed_aug_oct.sql
    "${M[@]}" $DW < sql/10_dw_schema.sql
    "${M[@]}" $DW < sql/11_dim_tanggal.sql
    "${M[@]}" $DW < sql/12_etl_batch.sql
    echo "[siapkan] selesai." ;;
  full)  "${M[@]}" $DW < sql/20_jendela_full.sql; "${M[@]}" -t $DW < sql/30_etl.sql ;;
  delta) echo "[delta] memuat data 1-15 November..."; "${M[@]}" $OLTP < data/03_delta_nov.sql ;;
  inc1)  "${M[@]}" $DW < sql/21_jendela_inc1.sql; "${M[@]}" -t $DW < sql/30_etl.sql ;;
  inc2)  "${M[@]}" $DW < sql/22_jendela_inc2.sql; "${M[@]}" -t $DW < sql/30_etl.sql ;;
  cek)   "${M[@]}" -t $DW < sql/40_cek.sql ;;
  semua) "$0" siapkan; "$0" full; "$0" cek; "$0" delta; "$0" inc1; "$0" inc2; "$0" cek ;;
  *) echo "Pemakaian: ./jalankan.sh [siapkan | full | delta | inc1 | inc2 | cek | semua]" ;;
esac
