#!/usr/bin/env bash
# SALES010 受注取込: 受注 CSV を検査し、正しい行と、はじいた行に分ける
set -euo pipefail
export LC_ALL=C
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
parse_args "$@"

orders="$IN_DIR/$BUSINESS_DATE/orders.csv"
require_file "$orders"
require_file "$IN_DIR/master/stores.csv"
require_file "$IN_DIR/master/products.csv"
begin_output SALES010
sleep "$WAIT_SEC"

awk -F, -v OFS=, -v dir="$JOB_OUT.tmp" '
  FILENAME == ARGV[1] { if (FNR > 1) store[$1] = 1; next }
  FILENAME == ARGV[2] { if (FNR > 1) product[$1] = 1; next }
  FNR == 1 { next }
  {
    reason = ""
    if (NF != 6) reason = "column count"
    else if (seen[$1]++) reason = "duplicate order_id"
    else if (!($2 in store)) reason = "unknown store"
    else if (!($3 in product)) reason = "unknown product"
    else if ($4 !~ /^[1-9][0-9]*$/) reason = "invalid quantity"
    else if ($5 !~ /^[0-9]+$/) reason = "invalid unit price"
    else if ($6 !~ /^([0-9]|[1-9][0-9]|100)$/) reason = "invalid discount"
    if (reason != "") print FNR, reason > (dir "/rejects.csv")
    else print > (dir "/orders.unsorted")
  }' "$IN_DIR/master/stores.csv" "$IN_DIR/master/products.csv" "$orders"
touch "$JOB_OUT.tmp/orders.unsorted" "$JOB_OUT.tmp/rejects.csv"
sort -t, -k1,1 "$JOB_OUT.tmp/orders.unsorted" >"$JOB_OUT.tmp/orders.csv"
rm -- "$JOB_OUT.tmp/orders.unsorted"
accepted="$(wc -l <"$JOB_OUT.tmp/orders.csv")"
rejected="$(wc -l <"$JOB_OUT.tmp/rejects.csv")"
commit_output
# --done-dir があれば、取り込んだ入力を片づける(入力の置き場には残さない)
if [ -n "$DONE_DIR" ]; then
  mkdir -p -- "$DONE_DIR/$BUSINESS_DATE"
  mv -- "$orders" "$DONE_DIR/$BUSINESS_DATE/"
fi

printf '受注取込 業務日付=%s 取込=%d件 除外=%d件\n' "$BUSINESS_DATE" "$accepted" "$rejected"
[ "$rejected" -eq 0 ] || printf 'WARN rejected=%d\n' "$rejected" >&2
