#!/bin/sh
set -e

mkdir -p /data

while true; do
  rm -f /data/mum-server.db

  if litestream restore -if-replica-exists -config /etc/litestream.yml /data/mum-server.db \
      && [ -f /data/mum-server.db ]; then
    datasette /data/mum-server.db --host 0.0.0.0 --port 8001 &
    DATASETTE_PID=$!
    sleep 60
    kill $DATASETTE_PID 2>/dev/null || true
    wait $DATASETTE_PID 2>/dev/null || true
  else
    echo "No replica found yet, retrying in 10s..."
    sleep 10
  fi
done
