#!/usr/bin/env bash
# SALES020 日次売上集計: 店舗と商品分類ごとに、数量と値引後の金額を集計する
# 値引後の金額は明細ごとに円未満を四捨五入する
set -euo pipefail
export LC_ALL=C
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
parse_args "$@"

orders="$IMPORT_DIR/$BUSINESS_DATE/SALES010/orders.csv"
require_file "$orders"
require_file "$IN_DIR/master/products.csv"
begin_output SALES020
sleep "$WAIT_SEC"

{
  echo 'store_code,category,quantity,amount'
  awk -F, -v OFS=, '
    FILENAME == ARGV[1] { category[$1] = $3; next }
    {
      key = $2 OFS category[$3]
      quantity[key] += $4
      amount[key] += int(($4 * $5 * (100 - $6) + 50) / 100)
    }
    END { for (key in quantity) printf "%s,%d,%d\n", key, quantity[key], amount[key] }
  ' "$IN_DIR/master/products.csv" "$orders" | sort
} >"$JOB_OUT.tmp/daily_sales.csv"
total="$(awk -F, 'NR > 1 { sum += $4 } END { printf "%d", sum }' "$JOB_OUT.tmp/daily_sales.csv")"
commit_output

printf '日次売上集計 業務日付=%s 売上合計=%d円\n' "$BUSINESS_DATE" "$total"
