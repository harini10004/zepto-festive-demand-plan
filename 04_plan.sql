-- (a) SKU Festive Demand Plan (exported to sku_plan.csv)
WITH pre_festive AS (
    SELECT
        sku_id,
        AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive_clean AS (
    SELECT
        sku_id,
        AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplifts AS (
    SELECT
        s.sku_id,
        s.category,
        f.fest_avg / p.pre_avg AS sku_uplift
    FROM skus s
    INNER JOIN pre_festive p ON s.sku_id = p.sku_id
    INNER JOIN festive_clean f ON s.sku_id = f.sku_id
),
cat_uplifts AS (
    SELECT
        category,
        AVG(sku_uplift) AS raw_cat_uplift
    FROM sku_uplifts
    GROUP BY category
),
current_baseline AS (
    SELECT
        sku_id,
        COUNT(*) AS clean_weeks,
        AVG(units_sold) AS raw_baseline
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    cb.clean_weeks,
    ROUND(cb.raw_baseline, 2) AS baseline_units,
    ROUND(cu.raw_cat_uplift, 4) AS category_uplift,
    ROUND(cb.raw_baseline * cu.raw_cat_uplift, 0) AS planned_weekly_units,
    co.committed_weekly_units
FROM skus s
INNER JOIN current_baseline cb ON s.sku_id = cb.sku_id
INNER JOIN cat_uplifts cu ON s.category = cu.category
INNER JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id ASC;

-- (b) Focus-List clean rows in weeks 77-88 (exported to focus_weeks.csv)
WITH focus_skus AS (
    SELECT sku_id
    FROM (
        SELECT
            s.sku_id,
            ROW_NUMBER() OVER (
                PARTITION BY s.category
                ORDER BY SUM(ws.units_sold) DESC
            ) AS rnk
        FROM weekly_sales ws
        INNER JOIN skus s ON ws.sku_id = s.sku_id
        WHERE ws.week_no BETWEEN 37 AND 40
        GROUP BY s.sku_id, s.category
    )
    WHERE rnk <= 2
)
SELECT
    ws.week_no,
    ws.sku_id,
    s.sku_name,
    s.category,
    ws.units_sold
FROM weekly_sales ws
INNER JOIN skus s ON ws.sku_id = s.sku_id
INNER JOIN focus_skus f ON ws.sku_id = f.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY ws.sku_id ASC, ws.week_no ASC;

-- (c) All-weeks category uplift (without stockout_days = 0 filter)
WITH pre_all AS (
    SELECT sku_id, AVG(units_sold) AS pre_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
fest_all AS (
    SELECT sku_id, AVG(units_sold) AS fest_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
)
SELECT
    s.category,
    ROUND(AVG(f.fest_avg / p.pre_avg), 4) AS category_uplift_all_weeks
FROM skus s
INNER JOIN pre_all p ON s.sku_id = p.sku_id
INNER JOIN fest_all f ON s.sku_id = f.sku_id
GROUP BY s.category
ORDER BY s.category ASC;

-- Comparison Comment:
-- Clean-week category_uplift values are 2.0771 (Dry Fruits & Gifting), 3.0651 (Pooja & Decor),
-- 1.4270 (Snacks & Beverages), and 2.4028 (Sweets & Mithai).
-- Including stock-out weeks depresses all-weeks uplifts to 2.0073, 2.8552, 1.3723, and 2.2939
-- because 22.5% of festive SKU-weeks experienced stock-outs (vs 6.01% in regular weeks),
-- artificially understating true festive demand.

