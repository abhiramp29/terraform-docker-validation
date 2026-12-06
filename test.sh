#!/usr/bin/env sh
set -eu

client="test-client"
web="web"
success_path="/"
failure_path="/intentional-not-found"

if [ "${1:-}" = "--expect-failure" ]; then
  if docker exec "$client" wget -qO- "http://$web$failure_path" >/dev/null 2>&1; then
    echo "FAIL: expected HTTP validation to fail for $failure_path"
    exit 1
  fi
  echo "PASS: expected failure confirmed for $failure_path"
  exit 0
fi

response="$(docker exec "$client" wget -qO- "http://$web$success_path")"
printf '%s\n' "$response" | grep -Fq "Infrastructure validation passed"
echo "PASS: $client reached $web$success_path by container name and received expected content"
