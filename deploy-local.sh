#!/usr/bin/env bash
set -euo pipefail
APP_JAR=$(ls target/ci-demo-*.jar | head -n1)
PID_FILE=.app.pid
PORT=8080

if [ -f "$PID_FILE" ]; then
  if ps -p $(cat "$PID_FILE") > /dev/null 2>&1; then
    echo "Stopping existing app (PID $(cat "$PID_FILE"))"
    kill $(cat "$PID_FILE") || true
    sleep 2
  fi
  rm -f "$PID_FILE"
fi

nohup java -jar "$APP_JAR" > app.log 2>&1 & echo $! > "$PID_FILE"

# Simple smoke check
sleep 4
curl -fsS http://localhost:${PORT}/api/hello | tee smoke.txt
