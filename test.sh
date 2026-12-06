#!/usr/bin/env sh
set -eu

client="test-client"
web="web"
success_path="${1:-/}"

if ! response="$(docker exec "$client" wget -qO- "http://$web$success_path")"; then
  echo "FAIL: HTTP request to $web$success_path failed" >&2
  exit 1
fi
if ! printf '%s\n' "$response" | grep -Fq "Infrastructure validation passed"; then
  echo "FAIL: expected content missing" >&2
  exit 1
fi
echo "PASS: $client reached $web$success_path by container name and received expected content"
