-- (a) Focus List: top 2 SKUs in each category by total units_sold across weeks 37-40
WITH festive_totals AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS festive_units,
        ROW_NUMBER() OVER (
            PARTITION BY s.category
            ORDER BY SUM(ws.units_sold) DESC
        ) AS cat_rank
    FROM weekly_sales ws
    INNER JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
)
SELECT
    sku_id,
    sku_name,
    category,
    festive_units,
    cat_rank
FROM festive_totals
WHERE cat_rank <= 2
ORDER BY category ASC, cat_rank ASC;

-- (b) Running total for Sweets & Mithai across weeks 33-40
WITH weekly_category AS (
    SELECT
        ws.week_no,
        SUM(ws.units_sold) AS units
    FROM weekly_sales ws
    INNER JOIN skus s ON ws.sku_id = s.sku_id
    WHERE s.category = 'Sweets & Mithai'
      AND ws.week_no BETWEEN 33 AND 40
    GROUP BY ws.week_no
)
SELECT
    week_no,
    units,
    SUM(units) OVER (ORDER BY week_no ASC) AS running_units
FROM weekly_category
ORDER BY week_no ASC;
