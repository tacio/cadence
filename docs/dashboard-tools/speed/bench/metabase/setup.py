"""Create the Metabase test dashboard through its API and print the public link id."""
import json, time, urllib.request
BASE = "http://localhost:8106/api"
session = None
def call(method, path, body=None):
    req = urllib.request.Request(BASE + path, method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Content-Type": "application/json", **({"X-Metabase-Session": session} if session else {})})
    with urllib.request.build_opener(urllib.request.ProxyHandler({})).open(req) as r:
        text = r.read().decode()
    return json.loads(text) if text else None
for _ in range(60):
    try:
        props = call("GET", "/session/properties"); break
    except Exception:
        time.sleep(2)
user = {"email": "bench@example.com", "password": "Bench-pass-2026", "first_name": "Bench", "last_name": "Mark"}
session = call("POST", "/setup", {"token": props["setup-token"], "user": user, "prefs": {"site_name": "Bench"}})["id"]
db = call("POST", "/database", {"engine": "postgres", "name": "warehouse", "details": {"host": "pg", "port": 5432, "dbname": "postgres", "user": "postgres", "password": "bench"}})["id"]
tag = {"month": {"id": "m1", "name": "month", "display-name": "Month", "type": "text", "required": True, "default": "2026-06"}}
def card(name, sql, display, viz):
    return call("POST", "/card", {"name": name, "display": display, "visualization_settings": viz,
        "dataset_query": {"type": "native", "database": db, "native": {"query": sql, "template-tags": tag}}})["id"]
kpi = card("Average DAU", "select round(avg(dau)) as dau from daily where month = {{month}}", "scalar", {})
line = card("Trend", "select event_date, dau, wau, mau from daily where month = {{month}} order by 1", "line",
            {"graph.dimensions": ["event_date"], "graph.metrics": ["dau", "wau", "mau"]})
dash = call("POST", "/dashboard", {"name": "Bench"})["id"]
param = {"id": "p1", "name": "Month", "slug": "month", "type": "string/=", "sectionId": "string", "default": ["2026-06"], "isMultiSelect": False,
         "values_source_type": "static-list", "values_source_config": {"values": ["2026-06", "2026-05", "2026-03", "2025-09"]}, "values_query_type": "list"}
def place(i, c, row, h):
    return {"id": -i, "card_id": c, "row": row, "col": 0, "size_x": 24, "size_y": h, "parameter_mappings": [
        {"parameter_id": "p1", "card_id": c, "target": ["variable", ["template-tag", "month"]]}]}
call("PUT", f"/dashboard/{dash}", {"parameters": [param], "dashcards": [place(1, kpi, 0, 3), place(2, line, 3, 8)]})
call("PUT", "/setting/enable-public-sharing", {"value": True})
print(call("POST", f"/dashboard/{dash}/public_link")["uuid"])
