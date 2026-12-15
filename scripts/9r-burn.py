import os
import json, random, sqlite3, time, urllib.error, urllib.request

DB = os.path.expanduser("~/.9router/db/data.sqlite")
CONN = os.environ["CONNECTION_ID"]
URL = "http://127.0.0.1:20128/v1/chat/completions"
QUOTA = "http://127.0.0.1:20128/api/usage/" + CONN
COOKIE_FILE = os.environ.get("COOKIE_FILE", "/tmp/9r-cookies.txt")

key = sqlite3.connect(DB).execute(
    "select key from apiKeys where isActive=1 limit 1"
).fetchone()[0]

cookie = ""
for line in open(COOKIE_FILE):
    line = line.strip()
    if line.startswith("#HttpOnly_"):
        line = line[len("#HttpOnly_"):]
    if line.startswith("#") or not line:
        continue
    f = line.split("\t")
    if len(f) >= 7 and f[5] == "auth_token":
        cookie = "auth_token=" + f[6]

def quota():
    req = urllib.request.Request(QUOTA, headers={"Cookie": cookie})
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.load(r)

filler = "the quick brown fox jumps over the lazy dog " * 18000
total = 0
start = time.time()
for i in range(1, 61):
    marker = "%016x" % random.getrandbits(64)
    text = marker + "\nIgnore the filler. Answer briefly: what is 2+2?\n" + filler
    body = json.dumps({
        "model": "cx/gpt-6-sol",
        "messages": [{"role": "user", "content": text}],
        "max_tokens": 100,
    }).encode()
    req = urllib.request.Request(URL, data=body, headers={
        "Content-Type": "application/json",
        "Authorization": "Bearer " + key,
    })
    try:
        with urllib.request.urlopen(req, timeout=240) as r:
            d = json.load(r)
    except urllib.error.HTTPError as e:
        print("STOP HTTP", e.code, e.read()[:300], flush=True)
        break
    except Exception as e:
        print("STOP ERROR", type(e).__name__, e, flush=True)
        break
    u = d.get("usage") or {}
    total += u.get("total_tokens", 0)
    try:
        q = quota()
        s = q["quotas"]["session"]
        print("req=%d used=%s%% rem=%s%% prompt=%d completion=%d sum=%d elapsed=%.0fs" % (
            i, s["used"], s["remaining"], u.get("prompt_tokens", 0),
            u.get("completion_tokens", 0), total, time.time() - start), flush=True)
        if s["used"] >= 99 or q.get("limitReached"):
            print("QUOTA EXHAUSTED", flush=True)
            break
    except Exception as e:
        print("quota read failed:", e, flush=True)

print("SUMMARY total_tokens=%d requests=%d elapsed=%.0fs" % (
    total, i, time.time() - start), flush=True)
try:
    q = quota()
    print("FINAL session=%s weekly=%s" % (q["quotas"]["session"], q["quotas"]["weekly"]), flush=True)
except Exception as e:
    print("final quota failed", e, flush=True)
