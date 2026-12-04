#!/bin/sh
n=0
while true; do
  n=$((n + 1))
  echo "$(date -u +%H:%M:%S) $QUEUE: processed order $n" >> /var/log/worker.log
  sleep 2
done
