#!/bin/bash
set -e
BASE=http://127.0.0.1:20128
JAR=/root/.9r-cookies
PW=$(openssl rand -hex 16)

curl -fsS -c "$JAR" -X POST "$BASE/api/auth/login" \
  -H 'Content-Type: application/json' \
  -d '{"password":"123456"}' > /tmp/9r-login.json
chmod 600 "$JAR"
grep -q '"success":true' /tmp/9r-login.json || { cat /tmp/9r-login.json; exit 1; }

python3 - "$PW" <<'PY'
import json,sys
pw=sys.argv[1]
settings={
  "currentPassword":"123456",
  "newPassword":pw,
  "requireLogin":True,
  "requireApiKey":True,
  "cloudEnabled":False,
  "tunnelEnabled":False,
  "tunnelDashboardAccess":False,
  "fallbackStrategy":"round-robin",
  "stickyRoundRobinLimit":2,
  "comboStrategy":"fallback",
  "comboStickyRoundRobinLimit":1,
  "rtkEnabled":True,
  "enableObservability":False,
}
open('/tmp/9r-settings.json','w').write(json.dumps(settings))
PY

curl -fsS -b "$JAR" -X PATCH "$BASE/api/settings" \
  -H 'Content-Type: application/json' \
  -d @/tmp/9r-settings.json > /tmp/9r-settings-out.json

chmod 700 /root/.9router /root/.9router/db /root/.9router/auth
chmod 600 /root/.9router/db/data.sqlite* /root/.9router/jwt-secret /root/.9router/machine-id /tmp/9r-login.json /tmp/9r-settings.json /tmp/9r-settings-out.json
echo "PASSWORD=$PW"
python3 -c 'import json;d=json.load(open("/tmp/9r-settings-out.json"));print("hasPassword=",d.get("hasPassword"),"error=",d.get("error"))'
