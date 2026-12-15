import os
import json, sqlite3, time, urllib.request

DB = os.path.expanduser("~/.9router/db/data.sqlite")
URL = "http://127.0.0.1:20128/v1/chat/completions"
key = sqlite3.connect(DB).execute(
    "select key from apiKeys where isActive=1 limit 1"
).fetchone()[0]

filler = "the quick brown fox jumps over the lazy dog " * 18000
text = "Ignore the filler and answer briefly: what is 2+2?\n" + filler

body = json.dumps({
    "model": "cx/gpt-6-sol",
    "messages": [{"role": "user", "content": text}],
    "max_tokens": 100,
}).encode()

req = urllib.request.Request(URL, data=body, headers={
    "Content-Type": "application/json",
    "Authorization": "Bearer " + key,
})
t = time.time()
try:
    with urllib.request.urlopen(req, timeout=240) as r:
        d = json.load(r)
    print("elapsed", round(time.time() - t, 1))
    print("usage", d.get("usage"))
    print("answer", (d.get("choices", [{}])[0].get("message", {}).get("content") or "")[:200])
except Exception as e:
    print("elapsed", round(time.time() - t, 1))
    print("ERROR", type(e).__name__, e)
    if hasattr(e, "read"):
        print(e.read()[:400])
