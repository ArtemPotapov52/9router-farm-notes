#!/bin/bash
set -e
BASE=http://127.0.0.1:20128
JAR=/root/.9r-cookies
PW=${NINE_ROUTER_PASSWORD:?set NINE_ROUTER_PASSWORD}

curl -fsS -c "$JAR" -X POST "$BASE/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d "{\"password\":\"$PW\"}" > /tmp/9r-login2.json

curl -fsS -b "$JAR" -X POST "$BASE/api/combos" \
  -H 'Content-Type: application/json' \
  -d '{"name":"office","models":["cx/gpt-6.1-sol","cx/gpt-6-sol","cx/gpt-6-astra","cx/gpt-6-luna","cx/gpt-5.6-sol"],"kind":null}' \
  > /tmp/9r-combo.json

curl -fsS -b "$JAR" -X PATCH "$BASE/api/settings" \
  -H 'Content-Type: application/json' \
  -d "{\"codexAutoPing\":{\"connections\":{\"${CONNECTION_ID:?set CONNECTION_ID}\":true}}}" \
  > /tmp/9r-settings2.json

chmod 600 /tmp/9r-login2.json /tmp/9r-combo.json /tmp/9r-settings2.json
echo "=== combo ==="
python3 -c 'import json;d=json.load(open("/tmp/9r-combo.json"));print(d.get("name"), d.get("models"), d.get("error"))'
echo "=== settings ==="
curl -s -b "$JAR" "$BASE/api/settings" | python3 -c 'import json,sys;d=json.load(sys.stdin);print("fallback",d.get("fallbackStrategy"),"sticky",d.get("stickyRoundRobinLimit"),"autoping",d.get("codexAutoPing"))'
