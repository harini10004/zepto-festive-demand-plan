-- Query plan BEFORE creating index:
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;
-- Result: SCAN weekly_sales

CREATE INDEX idx_ws_sku ON weekly_sales(sku_id);

-- Query plan AFTER creating index:
EXPLAIN QUERY PLAN SELECT * FROM weekly_sales WHERE sku_id = 13;
-- Result: SEARCH weekly_sales USING INDEX idx_ws_sku (sku_id=?)

-- Explanation:
-- sku_id suits an index because it is the second column of the composite primary key (week_no, sku_id),
-- so filtering by sku_id alone forces a full table scan unless indexed separately.
