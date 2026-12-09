import sqlite3

def fetch_rows(sql):
    conn = sqlite3.connect("zepto_festive.db")
    conn.row_factory = sqlite3.Row
    rows = [dict(r) for r in conn.execute(sql).fetchall()]
    conn.close()
    return rows

# ---- write your code below this line ----

rows = fetch_rows("""
SELECT w.week_no, w.sku_id, s.category, w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
""")

def clean_values(rows, sku_id, first_week, last_week):
    return [
        r["units_sold"]
        for r in rows
        if r["sku_id"] == sku_id
        and first_week <= r["week_no"] <= last_week
        and r["stockout_days"] == 0
    ]

def mean_of(values):
    return sum(values) / len(values)

sku_ids = []
sku_to_cat = {}
for r in rows:
    sid = r["sku_id"]
    if sid not in sku_to_cat:
        sku_ids.append(sid)
        sku_to_cat[sid] = r["category"]
sku_ids.sort()

sql_baselines = {
    r["sku_id"]: r["b"]
    for r in fetch_rows("""
        SELECT sku_id, ROUND(AVG(units_sold), 2) AS b
        FROM weekly_sales
        WHERE week_no BETWEEN 77 AND 88 AND stockout_days = 0
        GROUP BY sku_id
    """)
}

failures = 0
lines = []

for sid in sku_ids:
    vals = clean_values(rows, sid, 77, 88)
    py_base = round(mean_of(vals), 2)
    sql_base = sql_baselines[sid]
    if py_base == sql_base:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(f"SKU {sid} | clean weeks {len(vals)} | baseline {py_base} | SQL {sql_base} | {status}")

season_total = {}
season_affected = {}
for r in rows:
    sn = r["season"]
    season_total[sn] = season_total.get(sn, 0) + 1
    if r["stockout_days"] > 0:
        season_affected[sn] = season_affected.get(sn, 0) + 1

expected_incidence = {"Festive": 22.5, "Regular": 6.01}
for sn in sorted(season_total.keys()):
    inc_pct = round(season_affected.get(sn, 0) * 100.0 / season_total[sn], 2)
    if inc_pct != expected_incidence[sn]:
        failures += 1
    lines.append(f"{sn} | stock-out incidence {inc_pct}%")

cat_uplifts_py = {}
for sid in sku_ids:
    pre_vals = clean_values(rows, sid, 25, 36)
    fest_vals = clean_values(rows, sid, 37, 40)
    if pre_vals and fest_vals:
        u = mean_of(fest_vals) / mean_of(pre_vals)
        cat = sku_to_cat[sid]
        if cat not in cat_uplifts_py:
            cat_uplifts_py[cat] = []
        cat_uplifts_py[cat].append(u)

sql_uplifts = {
    r["category"]: r["u"]
    for r in fetch_rows("""
        WITH bp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 25 AND 36 AND stockout_days = 0 GROUP BY sku_id),
        fp AS (SELECT sku_id, AVG(units_sold) AS a FROM weekly_sales WHERE week_no BETWEEN 37 AND 40 AND stockout_days = 0 GROUP BY sku_id)
        SELECT s.category, AVG(fp.a / bp.a) AS u
        FROM skus s
        JOIN bp ON s.sku_id = bp.sku_id
        JOIN fp ON s.sku_id = fp.sku_id
        GROUP BY s.category
    """)
}

for cat in sorted(cat_uplifts_py.keys()):
    py_u = round(mean_of(cat_uplifts_py[cat]), 4)
    sql_u = round(sql_uplifts[cat], 4)
    if abs(mean_of(cat_uplifts_py[cat]) - sql_uplifts[cat]) < 0.0001:
        status = "OK"
    else:
        status = "MISMATCH"
        failures += 1
    lines.append(f"{cat} | uplift {py_u} | SQL {sql_u} | {status}")

if failures == 0:
    lines.append("ALL CHECKS PASSED")
else:
    lines.append(f"CHECKS FAILED: {failures}")

print("\n".join(lines))
