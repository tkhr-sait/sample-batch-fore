#!/usr/bin/env bash
# PROBE 動作確認用: 指定した秒数だけ待ち、指定した終了コードで終わる。業務データには触らない
# 使い方: probe.sh [--sleep SEC] [--exit CODE] [PARAM...]
set -euo pipefail
seconds=0
code=0
while [ $# -gt 0 ]; do
  case "$1" in
    --sleep) seconds="$2" && shift 2 ;;
    --exit) code="$2" && shift 2 ;;
    *) break ;;
  esac
done
printf 'fore probe start params=%s\n' "$*"
sleep "$seconds"
printf 'fore probe end exit=%s\n' "$code" >&2
exit "$code"
