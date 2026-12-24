-- Restaurant sales and stock report: main questions (MySQL 8)
-- Data is fictional. Tables: branches, items, sales, stock_counts

-- 1. Which branches bring in the most revenue and gross profit?
SELECT b.branch_name,
       ROUND(SUM(s.quantity * i.unit_price), 0) AS revenue,
       ROUND(SUM(s.quantity * (i.unit_price - i.unit_cost)), 0) AS gross_profit
FROM sales s
JOIN branches b ON b.branch_id = s.branch_id
JOIN items i ON i.item_id = s.item_id
GROUP BY b.branch_name
ORDER BY revenue DESC;

-- 2. Is each branch growing? Average daily revenue, first quarter (90 days) compared with last quarter (92 days)
WITH q AS (
  SELECT s.branch_id,
         SUM(CASE WHEN s.sale_date <= '2025-03-31' THEN s.quantity * i.unit_price ELSE 0 END) / 90.0 AS q1,
         SUM(CASE WHEN s.sale_date >= '2025-10-01' THEN s.quantity * i.unit_price ELSE 0 END) / 92.0 AS q4
  FROM sales s
  JOIN items i ON i.item_id = s.item_id
  GROUP BY s.branch_id
)
SELECT b.branch_name, ROUND(q.q1, 0) AS q1_per_day, ROUND(q.q4, 0) AS q4_per_day,
       ROUND(100.0 * (q.q4 - q.q1) / q.q1, 1) AS change_pct
FROM q
JOIN branches b ON b.branch_id = q.branch_id
ORDER BY change_pct DESC;

-- 3. How much stock went missing at each branch, and what did it cost?
-- Missing = opening stock + received - closing stock - sold
WITH sold AS (
  SELECT c.count_id, SUM(s.quantity) AS units_sold
  FROM stock_counts c
  JOIN sales s ON s.branch_id = c.branch_id AND s.item_id = c.item_id
   AND s.sale_date <= c.week_ending
   AND s.sale_date > COALESCE((SELECT MAX(p.week_ending) FROM stock_counts p
                               WHERE p.branch_id = c.branch_id AND p.item_id = c.item_id
                                 AND p.week_ending < c.week_ending), '2024-12-31')
  GROUP BY c.count_id
),
missing AS (
  SELECT c.branch_id, c.item_id,
         c.opening_stock + c.units_received - c.closing_stock - sold.units_sold AS units_missing
  FROM stock_counts c
  JOIN sold ON sold.count_id = c.count_id
)
SELECT b.branch_name, SUM(m.units_missing) AS units_missing,
       ROUND(SUM(m.units_missing * i.unit_cost), 0) AS cost_missing
FROM missing m
JOIN branches b ON b.branch_id = m.branch_id
JOIN items i ON i.item_id = m.item_id
GROUP BY b.branch_name
ORDER BY cost_missing DESC;

-- 4. Which branch and item combinations lose the most?
WITH sold AS (
  SELECT branch_id, item_id, SUM(quantity) AS units_sold
  FROM sales GROUP BY branch_id, item_id
),
ordered AS (
  SELECT branch_id, item_id, opening_stock, closing_stock, units_received,
         ROW_NUMBER() OVER (PARTITION BY branch_id, item_id ORDER BY week_ending) AS first_week,
         ROW_NUMBER() OVER (PARTITION BY branch_id, item_id ORDER BY week_ending DESC) AS last_week
  FROM stock_counts
),
used AS (
  SELECT branch_id, item_id,
         SUM(units_received)
         + SUM(CASE WHEN first_week = 1 THEN opening_stock ELSE 0 END)
         - SUM(CASE WHEN last_week = 1 THEN closing_stock ELSE 0 END) AS units_used
  FROM ordered GROUP BY branch_id, item_id
)
SELECT b.branch_name, i.item_name, u.units_used - s.units_sold AS units_missing,
       ROUND((u.units_used - s.units_sold) * i.unit_cost, 0) AS cost_missing,
       ROUND(100.0 * (u.units_used - s.units_sold) / s.units_sold, 1) AS pct_of_sales
FROM used u
JOIN sold s ON s.branch_id = u.branch_id AND s.item_id = u.item_id
JOIN branches b ON b.branch_id = u.branch_id
JOIN items i ON i.item_id = u.item_id
ORDER BY cost_missing DESC
LIMIT 5;
