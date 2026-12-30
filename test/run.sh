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
echo "OK"
