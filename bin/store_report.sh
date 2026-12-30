#!/usr/bin/env bash
# SALES030 店舗別帳票: 日次売上から、店舗ごとの帳票(CP932・CRLF)を作る。後続の帳票システムへ渡す想定
set -euo pipefail
export LC_ALL=C
source "$(dirname "${BASH_SOURCE[0]}")/../lib/common.sh"
parse_args "$@"

sales="$OUT_DIR/$BUSINESS_DATE/SALES020/daily_sales.csv"
require_file "$sales"
require_file "$IN_DIR/master/stores.csv"
begin_output SALES030
sleep "$WAIT_SEC"

count=0
while IFS=, read -r code name; do
  rows="$(awk -F, -v code="$code" 'NR > 1 && $1 == code' "$sales")"
  [ -n "$rows" ] || continue
  {
    printf '日次売上報告\r\n業務日付 %s\r\n店舗 %s %s\r\n' "$BUSINESS_DATE" "$code" "$name"
    awk -F, '{ printf "%s,%d,%d\r\n", $2, $3, $4; q += $3; a += $4 } END { printf "合計,%d,%d\r\n", q, a }' <<<"$rows"
  } | iconv -f UTF-8 -t CP932 >"$JOB_OUT.tmp/report_$code.txt"
  count=$((count + 1))
done < <(tail -n +2 "$IN_DIR/master/stores.csv")
commit_output

printf '店舗別帳票 業務日付=%s 帳票=%d件\n' "$BUSINESS_DATE" "$count"
