#!/usr/bin/env bash
# 業務処理だけの確認(relay-gate は使わない)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
for job in import_orders daily_sales store_report; do
  "bin/$job.sh" --in test/data --out "$work" 20261228
done
diff -r test/expected "$work/20261228"
if bin/import_orders.sh --in test/data --out "$work" 20991231 2>/dev/null; then
  echo "NG: missing input must fail" >&2 && exit 1
fi
# --done-dir を付けると、取り込んだ入力を片づける
cp -r test/data "$work/in"
bin/import_orders.sh --in "$work/in" --out "$work/moved" --done-dir "$work/done" 20261228 2>/dev/null
[ ! -e "$work/in/20261228/orders.csv" ] && [ -e "$work/done/20261228/orders.csv" ] || { echo "NG: input must be moved" >&2 && exit 1; }
diff -r test/expected/SALES010 "$work/moved/20261228/SALES010"
echo "OK"
