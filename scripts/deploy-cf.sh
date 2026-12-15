#!/bin/bash
set -e
BASE=http://127.0.0.1:20128
JAR=/root/.9r-cookies
PW=${NINE_ROUTER_PASSWORD:?set NINE_ROUTER_PASSWORD}
ACCOUNT=${CF_ACCOUNT_ID:?set CF_ACCOUNT_ID}
TOKEN=${CF_API_TOKEN:?set CF_API_TOKEN}

curl -fsS -c "$JAR" -X POST "$BASE/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d "{\"password\":\"$PW\"}" > /tmp/9r-login4.json

python3 - "$ACCOUNT" "$TOKEN" > /tmp/9r-cf-payload.json <<'PY'
import json,sys
print(json.dumps({"accountId":sys.argv[1],"apiToken":sys.argv[2],"projectName":"9r-farm-1"}))
PY

curl -sS -b "$JAR" -X POST "$BASE/api/proxy-pools/cloudflare-deploy" \
  -H 'Content-Type: application/json' \
  -d @/tmp/9r-cf-payload.json > /tmp/9r-cf-deploy.json
chmod 600 /tmp/9r-login4.json /tmp/9r-cf-payload.json /tmp/9r-cf-deploy.json
python3 -c '
import json
d=json.load(open("/tmp/9r-cf-deploy.json"))
print("error=",d.get("error"))
p=d.get("proxyPool") or {}
print("pool_id=",p.get("id"),"name=",p.get("name"),"type=",p.get("type"),"active=",p.get("isActive"))
print("deploy_url=",d.get("deployUrl"))
'
