#!/bin/bash
set -e
BASE=http://127.0.0.1:20128
JAR=/root/.9r-cookies
PW=${NINE_ROUTER_PASSWORD:?set NINE_ROUTER_PASSWORD}

curl -fsS -c "$JAR" -X POST "$BASE/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d "{\"password\":\"$PW\"}" > /tmp/9r-login3.json

curl -fsS -b "$JAR" -X PATCH "$BASE/api/settings" \
  -H 'Content-Type: application/json' \
  -d '{"fallbackStrategy":"fill-first","stickyRoundRobinLimit":5,"codexAutoPing":{"connections":{}}}' \
  > /tmp/9r-settings3.json

cat > /root/9router-unique-account.sh <<'EOS'
#!/bin/bash
# usage: ./9router-unique-account.sh <connectionId> <priority> "model1,model2,..." [proxyUrl] [label]
set -e
BASE=http://127.0.0.1:20128
JAR=/root/.9r-cookies
CID="$1"; PRIO="$2"; MODELS="$3"; PROXY="${4:-}"; LABEL="${5:-}"
[ -n "$CID" ] && [ -n "$PRIO" ] && [ -n "$MODELS" ] || { echo "usage: <id> <priority> <models> [proxyUrl] [label]"; exit 1; }

POOL_ID=""
if [ -n "$PROXY" ]; then
  SHORT=$(echo "$CID" | tr -d '-' | cut -c1-8)
  RESP=$(curl -fsS -b "$JAR" -X POST "$BASE/api/proxy-pools" -H 'Content-Type: application/json' \
    -d "{\"name\":\"acc-$SHORT\",\"proxyUrl\":\"$PROXY\",\"noProxy\":\"\",\"isActive\":true,\"strictProxy\":true,\"type\":\"http\"}")
  POOL_ID=$(python3 -c 'import json,sys;print(json.load(sys.stdin)["proxyPool"]["id"])' <<< "$RESP")
fi

python3 - "$PRIO" "$MODELS" "$LABEL" "$POOL_ID" > /tmp/9r-unique-payload.json <<'PY'
import json,sys
prio,models,label,pool=sys.argv[1:5]
data={"enabledModels":[m.split("/",1)[-1] for m in models.split(",") if m]}
if label: data["displayName"]=label
body={"priority":int(prio),"providerSpecificData":data}
if pool: body["proxyPoolId"]=pool
print(json.dumps(body))
PY

curl -fsS -b "$JAR" -X PUT "$BASE/api/providers/$CID" \
  -H 'Content-Type: application/json' \
  -d @/tmp/9r-unique-payload.json > /tmp/9r-unique-result.json
chmod 600 /tmp/9r-unique-payload.json /tmp/9r-unique-result.json
python3 -c 'import json;d=json.load(open("/tmp/9r-unique-result.json"));c=d.get("connection",{});print("ok",c.get("provider"),"priority",c.get("priority"),"models",(c.get("providerSpecificData") or {}).get("enabledModels"),"pool",(c.get("providerSpecificData") or {}).get("proxyPoolId"))'
EOS
chmod +x /root/9router-unique-account.sh
chmod 600 /tmp/9r-login3.json /tmp/9r-settings3.json

/root/9router-unique-account.sh "${CONNECTION_ID:?set CONNECTION_ID}" 1 "cx/gpt-6.1-sol,cx/gpt-6-sol,cx/gpt-6-astra,cx/gpt-6-luna,cx/gpt-5.6-sol" "" "corp-primary"

echo "=== settings ==="
curl -s -b "$JAR" "$BASE/api/settings" | python3 -c 'import json,sys;d=json.load(sys.stdin);print("fallback",d.get("fallbackStrategy"),"sticky",d.get("stickyRoundRobinLimit"),"autoping",d.get("codexAutoPing"))'
