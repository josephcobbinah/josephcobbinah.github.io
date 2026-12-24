# Restaurant sales and stock report

A sales and stock analysis for a fictional five-branch restaurant group, covering January to December 2025.

**All data is made up.** It does not come from any real business or employer.

![Power BI dashboard](dashboard.png)

## The question

Which branches are doing well, which are slipping, and where is stock going missing?

## What the data shows

1. **Riverside sells the most.** It made about $617,000 of the group's $2.33 million revenue.
2. **Market Square is falling.** Its average daily revenue was 14.9% lower in the last quarter than in the first. Every other branch grew slightly.
3. **Station Road loses the most stock.** It accounts for about $4,700 of the $8,100 cost of missing stock, or 58%.
4. **Fish Tacos at Station Road stand out.** Missing units equal 7.1% of units sold, against 1.9% for that branch's next items.

## What I would do next

- Check how Fish Tacos are received, portioned and recorded at Station Road.
- Find out what changed at Market Square during the year, such as opening hours, prices or nearby competition.

## How missing stock is worked out

`missing = opening stock + received - closing stock - sold`

For example, if a branch opens with 40, receives 100, closes with 30 and sells 108, then 2 units are missing.

## Files

| File | What it holds |
|---|---|
| `data/branches.csv` | 5 branches |
| `data/items.csv` | 8 menu items with price and cost |
| `data/sales.csv` | 14,600 rows of daily sales |
| `data/stock_counts.csv` | 2,120 weekly stock counts |
| `queries.sql` | The SQL behind each finding |
| `dashboard.png` | Picture of the Power BI dashboard |
