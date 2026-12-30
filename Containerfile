# 旧実装(fore)の業務処理のイメージ。relay-gate は入れない(起動時に重ねる)
FROM docker.io/library/ubuntu:24.04
# postgresql-client は、relay-gate の完了通知が管理 DB に書くために要る
RUN apt-get update && apt-get install -y --no-install-recommends postgresql-client && rm -rf /var/lib/apt/lists/*
COPY bin /opt/sample-batch/fore/bin
COPY lib /opt/sample-batch/fore/lib
