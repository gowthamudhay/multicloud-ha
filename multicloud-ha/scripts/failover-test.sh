#!/usr/bin/env bash
# Usage: ./scripts/failover-test.sh http://app.example.com
URL="${1:?Usage: $0 <app-url>}"
while true; do
  printf '%s  ' "$(date +%T)"
  curl -s --max-time 3 "$URL/" || printf 'REQUEST FAILED'
  echo
  sleep 5
done
