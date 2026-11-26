import json
import urllib.request

GATEWAY = "http://127.0.0.1:48080"
login_req = urllib.request.Request(
    GATEWAY + "/admin-api/system/auth/login",
    data=json.dumps({"username": "admin", "password": "admin123"}).encode(),
    headers={"Content-Type": "application/json", "tenant-id": "1"},
    method="POST",
)
try:
    login = json.loads(urllib.request.urlopen(login_req, timeout=15).read())
except Exception as exc:
    print("LOGIN_FAIL", exc)
    raise SystemExit(1)
print("login_code", login.get("code"), login.get("msg"))
if login.get("code") != 0:
    print(json.dumps(login, ensure_ascii=False)[:400])
    raise SystemExit(1)
token = login["data"]["accessToken"]
for date in ("2026-09-02", "2026-09-03"):
    url = (
        f"{GATEWAY}/admin-api/match/jc-match/list-by-date"
        f"?date={date}&sportType=1&dataType=2"
    )
    req = urllib.request.Request(
        url, headers={"Authorization": f"Bearer {token}", "tenant-id": "1"}
    )
    body = json.loads(urllib.request.urlopen(req, timeout=15).read())
    rows = body.get("data") or []
    print(f"--- {date} code={body.get('code')} count={len(rows)} ---")
    for row in rows:
        plays = [p.get("name") for p in (row.get("playMethods") or [])]
        print(
            f"  {row.get('issueName')} {row.get('homeTeam')} VS {row.get('awayTeam')}"
            f" mt={row.get('matchTime')} display={row.get('matchTimeDisplay')} plays={plays}"
        )
