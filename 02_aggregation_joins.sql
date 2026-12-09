-- (a) INNER JOIN weekly_sales to skus by category (HAVING SUM(units_sold) > 300000)
SELECT
    s.category,
    SUM(ws.units_sold) AS total_units,
    SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;

-- (b) LEFT JOIN skus to weekly_sales (sku_weeks ascending)
SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    COUNT(ws.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name, s.category
ORDER BY sku_weeks ASC, s.sku_id ASC;

-- (c) Stock-out incidence by season using two CTEs and JOIN to calendar_weeks
WITH total_by_season AS (
    SELECT
        c.season,
        COUNT(*) AS total_sku_weeks
    FROM weekly_sales ws
    INNER JOIN calendar_weeks c ON ws.week_no = c.week_no
    GROUP BY c.season
),
affected_by_season AS (
    SELECT
        c.season,
        COUNT(*) AS affected_sku_weeks
    FROM weekly_sales ws
    INNER JOIN calendar_weeks c ON ws.week_no = c.week_no
    WHERE ws.stockout_days > 0
    GROUP BY c.season
)
SELECT
    t.season,
    t.total_sku_weeks,
    a.affected_sku_weeks,
    ROUND(a.affected_sku_weeks * 100.0 / t.total_sku_weeks, 2) AS incidence_pct
FROM total_by_season t
INNER JOIN affected_by_season a ON t.season = a.season
ORDER BY t.season ASC;
