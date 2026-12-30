#!/usr/bin/env bash
# 全ジョブ共通の引数の読み取りと、出力ファイルの確定

IN_DIR=""
OUT_DIR=""
IMPORT_DIR=""
BUSINESS_DATE=""
WAIT_SEC=0
DONE_DIR=""

die() {
  printf 'ERROR %s\n' "$2" >&2
  exit "$1"
}

# 引数: [--in DIR] [--out DIR] [--import-dir DIR] [--wait SEC] [--done-dir DIR] 業務日付(YYYYMMDD)
parse_args() {
  while [ $# -gt 0 ]; do
    case "$1" in
      --in | --out | --import-dir | --wait | --done-dir)
        [ $# -ge 2 ] || die 2 "value required: $1"
        case "$1" in
          --in) IN_DIR="$2" ;;
          --out) OUT_DIR="$2" ;;
          --import-dir) IMPORT_DIR="$2" ;;
          --wait) WAIT_SEC="$2" ;;
          --done-dir) DONE_DIR="$2" ;;
        esac
        shift 2
        ;;
      -*) die 2 "unknown option: $1" ;;
      *)
        [ -z "$BUSINESS_DATE" ] || die 2 "too many arguments: $1"
        BUSINESS_DATE="$1"
        shift
        ;;
    esac
  done
  [[ "$BUSINESS_DATE" =~ ^[0-9]{8}$ ]] || die 2 "business date (YYYYMMDD) required"
  [[ "$WAIT_SEC" =~ ^[0-9]+$ ]] || die 2 "invalid --wait: $WAIT_SEC"
  if [ -z "$IN_DIR" ] || [ -z "$OUT_DIR" ]; then
    die 2 "--in and --out are required"
  fi
  # 取込結果の場所。既定は自分の出力先(--import-dir で別の実装の取込結果を読める)
  IMPORT_DIR="${IMPORT_DIR:-$OUT_DIR}"
}

require_file() {
  [ -r "$1" ] || die 1 "input file not found: $1"
}

# ジョブの出力先を作り直す。確定(commit_output)までは .tmp に書き、途中の結果を後続に見せない
# 引数: JOB_ID
begin_output() {
  JOB_OUT="$OUT_DIR/$BUSINESS_DATE/$1"
  rm -rf -- "$JOB_OUT.tmp"
  mkdir -p -- "$JOB_OUT.tmp"
}

commit_output() {
  rm -rf -- "$JOB_OUT"
  mv -- "$JOB_OUT.tmp" "$JOB_OUT"
}
