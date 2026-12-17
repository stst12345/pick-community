import json, os, sys, urllib.request

ACCT = "741aafc142846ed93fa0a233f2e398fb"
DB = "a2aec16e-e119-43c7-ab77-8f12f5d8fee3"
TOKEN = os.environ.get("CF_D1_TOKEN", "")
assert TOKEN

def call(sql):
    url = f"https://api.cloudflare.com/client/v4/accounts/{ACCT}/d1/database/{DB}/query"
    data = json.dumps({"sql": sql}).encode()
    req = urllib.request.Request(url, data=data, method="POST", headers={
        "Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=180) as r:
            return r.status, json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode())

sql = open(sys.argv[1], encoding="utf-8").read()
st, res = call(sql)
results = res.get("result") or []
bad = [x for x in results if not x.get("success")]
print("HTTP", st, "success", res.get("success"), "statements", len(results), "failed", len(bad))
if res.get("errors"): print("top errors", json.dumps(res.get("errors"))[:1000])
for b in bad[:10]:
    print("FAIL:", json.dumps(b)[:500])
if results:
    print("last meta:", json.dumps(results[-1].get("meta"))[:300])
    print("example results:", json.dumps(results[-1].get("results"))[:500])
