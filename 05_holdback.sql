WITH train_baseline AS (
    SELECT
        sku_id,
        AVG(units_sold) AS baseline
    FROM weekly_sales
    WHERE week_no BETWEEN 73 AND 84
      AND stockout_days = 0
    GROUP BY sku_id
),
holdback_actual AS (
    SELECT
        sku_id,
        AVG(units_sold) AS actual
    FROM weekly_sales
    WHERE week_no BETWEEN 85 AND 88
    GROUP BY sku_id
)
SELECT
    s.category,
    COUNT(*) AS sku_count,
    ROUND(AVG((h.actual - t.baseline) * 100.0 / t.baseline), 2) AS avg_gap_pct
FROM skus s
INNER JOIN train_baseline t ON s.sku_id = t.sku_id
INNER JOIN holdback_actual h ON s.sku_id = h.sku_id
GROUP BY s.category
ORDER BY s.category ASC;
