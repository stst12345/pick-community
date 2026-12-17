import json, os, sys, urllib.request

ACCT = "741aafc142846ed93fa0a233f2e398fb"
DB = "a2aec16e-e119-43c7-ab77-8f12f5d8fee3"
TOKEN = os.environ.get("CF_D1_TOKEN", "")
assert TOKEN, "no token"

def call(method, path, body=None):
    url = f"https://api.cloudflare.com/client/v4/accounts/{ACCT}/d1/database/{DB}{path}"
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": f"Bearer {TOKEN}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return r.status, json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode())

def main():
    cmd = sys.argv[1]
    if cmd == "query":
        sql = sys.stdin.read()
        st, res = call("POST", "/query", {"sql": sql})
        print("HTTP", st)
        print(json.dumps(res)[:2000])
    elif cmd == "file":
        sql = open(sys.argv[2], encoding="utf-8").read()
        st, res = call("POST", "/query", {"sql": sql})
        print("HTTP", st)
        print(json.dumps(res)[:3000])
    elif cmd == "info":
        st, res = call("GET", "", None)
        print("HTTP", st, json.dumps(res)[:1500])
    elif cmd == "raw":
        st, res = call("POST", "/raw", {"sql": sys.stdin.read()})
        print("HTTP", st, json.dumps(res)[:2000])

main()
