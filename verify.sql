-- Table row counts
SELECT 'skus' AS table_name, COUNT(*) AS row_count FROM skus;
-- 21

SELECT 'calendar_weeks' AS table_name, COUNT(*) AS row_count FROM calendar_weeks;
-- 92

SELECT 'weekly_sales' AS table_name, COUNT(*) AS row_count FROM weekly_sales;
-- 1760

SELECT 'committed_orders' AS table_name, COUNT(*) AS row_count FROM committed_orders;
-- 20

-- Calendar season breakdown
SELECT season, COUNT(*) AS week_count
FROM calendar_weeks
GROUP BY season
ORDER BY season ASC;
-- Festive: 8
-- Regular: 84
