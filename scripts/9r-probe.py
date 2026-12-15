import os
import json, sqlite3, urllib.request

DB = os.path.expanduser("~/.9router/db/data.sqlite")
CONN = os.environ["CONNECTION_ID"]
URL = "http://127.0.0.1:20128/v1/chat/completions"

key = sqlite3.connect(DB).execute(
    "select key from apiKeys where isActive=1 limit 1"
).fetchone()[0]

body = json.dumps({
    "model": "cx/gpt-6-sol",
    "messages": [{"role": "user", "content": "Write a long, detailed essay about the history of Rome."}],
    "max_tokens": 20000,
}).encode()

req = urllib.request.Request(URL, data=body, headers={
    "Content-Type": "application/json",
    "Authorization": "Bearer " + key,
})
with urllib.request.urlopen(req, timeout=180) as r:
    d = json.load(r)

print("status", r.status)
print("usage", d.get("usage"))
print("model", d.get("model"))
print("finish", d.get("choices", [{}])[0].get("finish_reason"))
print("chars", len(d.get("choices", [{}])[0].get("message", {}).get("content") or ""))
