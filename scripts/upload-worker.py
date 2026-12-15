import os
import json, sys, urllib.request

TOKEN = sys.argv[1]
ACC = sys.argv[2]
NAME = "9r-farm-1"
script = sys.stdin.read()

boundary = "----9routerBoundary" + str(uuid := __import__("uuid").uuid4().hex)
metadata = json.dumps({"main_module": "index.js", "compatibility_date": "2024-03-20", "observability": {"enabled": True}})
parts = []
for label, filename, ctype, value in [
    ("metadata", None, "application/json", metadata),
    ("index.js", "index.js", "application/javascript+module", script),
]:
    parts.append("--%s\r\n" % boundary)
    disp = 'form-data; name="%s"' % label
    if filename:
        disp += '; filename="%s"' % filename
    parts.append("Content-Disposition: %s\r\n" % disp)
    parts.append("Content-Type: %s\r\n\r\n" % ctype)
    parts.append(value + "\r\n")
parts.append("--%s--\r\n" % boundary)
body = "".join(parts).encode()

url = "https://api.cloudflare.com/client/v4/accounts/%s/workers/scripts/%s" % (ACC, NAME)
req = urllib.request.Request(url, data=body, method="PUT", headers={
    "Authorization": "Bearer " + TOKEN,
    "Content-Type": "multipart/form-data; boundary=%s" % boundary,
})
with urllib.request.urlopen(req, timeout=60) as r:
    d = json.load(r)
print("success=", d.get("success"), "errors=", d.get("errors"))
