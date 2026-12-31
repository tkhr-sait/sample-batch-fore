# sample-batch-fore

relay-gate を試すためのサンプル業務の、旧実装(fore)です。bash と awk で書いてあります。架空の業務で、実データは含みません。

| JOB_ID | コマンド | 内容 |
|---|---|---|
| SALES010 | `bin/import_orders.sh` | 受注 CSV を検査して取り込む |
| SALES020 | `bin/daily_sales.sh` | 店舗と商品分類ごとに売上を集計する |
| SALES030 | `bin/store_report.sh` | 店舗ごとの帳票を作る(CP932・CRLF) |
| PROBE_* | `bin/probe.sh` | 待ち時間と終了コードを指定できる動作確認用 |

引数は `--in <入力> --out <出力> [--import-dir <取込結果>] 業務日付` です。受注取込に `--done-dir <片づけ先>` を付けると、取り込んだ入力を片づけ先へ移します(入力の置き場には残りません)。業務処理だけの確認は `test/run.sh` です。

新実装と、relay-gate で並べて動かす検証の手順は [sample-batch-back](https://github.com/tkhr-sait/sample-batch-back) にあります。

## ライセンス

MIT License([LICENSE](LICENSE))
