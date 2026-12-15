import os
import json, sqlite3, sys

row = json.load(sys.stdin)
db = "/root/.9router/db/data.sqlite"
c = sqlite3.connect(db)
cols = [r[1] for r in c.execute("PRAGMA table_info(providerConnections)")]

if c.execute("select 1 from providerConnections where id=?", (row["id"],)).fetchone():
    print("already_exists")
    sys.exit(0)

d = json.loads(row["data"])
d["testStatus"] = "active"
for k in ["lastError", "lastErrorAt", "rateLimitedUntil", "errorCode", "backoffLevel", "consecutiveUseCount"]:
    d.pop(k, None)
row["data"] = json.dumps(d)

keys = [k for k in cols if k in row]
vals = [row[k] for k in keys]
c.execute(
    "insert into providerConnections (%s) values (%s)" % (",".join(keys), ",".join("?" * len(keys))),
    vals,
)
c.commit()
print("imported", row["provider"], row["id"][:8], "cols", len(keys))
