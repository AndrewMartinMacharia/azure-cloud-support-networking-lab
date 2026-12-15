#!/usr/bin/env bash

# Manual application health check used during the Azure lab.
# Run from vm-client-01 while the app VM and server are active.
# This is the same logic that was successfully tested, not a scheduled service.

url="http://10.20.1.4:8080/"
expected="Azure Cloud Support Lab - Application Server Online"

body=$(mktemp)
trap 'rm -f "$body"' EXIT

status=$(curl --noproxy '*' --connect-timeout 3 --max-time 8 \
  -sS -o "$body" -w '%{http_code}' "$url")

if [ $? -ne 0 ]; then
    echo "UNHEALTHY: HTTP request could not complete"
    exit 1
fi

if [ "$status" != "200" ]; then
    echo "UNHEALTHY: HTTP status was $status"
    exit 1
fi

if ! grep -Fxq "$expected" "$body"; then
    echo "UNHEALTHY: Unexpected application response"
    exit 1
fi

echo "HEALTHY: HTTP 200 and expected application content"
