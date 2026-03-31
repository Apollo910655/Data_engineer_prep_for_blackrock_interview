# Day 2 — SQL Concepts Cheat Sheet

Master these patterns. In a live coding session, you'll likely be asked to write queries using window functions, CTEs, and joins against a financial or general dataset.

---

## Window Functions

Window functions perform calculations across a set of rows related to the current row **without collapsing them** (unlike GROUP BY).

### Syntax

```sql
FUNCTION_NAME() OVER (
    [PARTITION BY column1, column2, ...]
    [ORDER BY column3, column4, ...]
    [ROWS BETWEEN ... AND ...]
)
```

### Ranking Functions

```sql
-- ROW_NUMBER: unique sequential number, no ties
SELECT name, department, salary,
       ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS row_num
FROM employees;

-- RANK: same rank for ties, skips next rank(s)
-- e.g., 1, 2, 2, 4
SELECT name, salary,
       RANK() OVER (ORDER BY salary DESC) AS rnk
FROM employees;

-- DENSE_RANK: same rank for ties, does NOT skip
-- e.g., 1, 2, 2, 3
SELECT name, salary,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rnk
FROM employees;

-- NTILE: divide rows into N roughly equal buckets
SELECT name, salary,
       NTILE(4) OVER (ORDER BY salary DESC) AS quartile
FROM employees;
```

### Offset Functions

```sql
-- LAG: access previous row's value
SELECT trade_date, closing_price,
       LAG(closing_price, 1) OVER (ORDER BY trade_date) AS prev_close,
       closing_price - LAG(closing_price, 1) OVER (ORDER BY trade_date) AS daily_change
FROM stock_prices;

-- LEAD: access next row's value
SELECT trade_date, closing_price,
       LEAD(closing_price, 1) OVER (ORDER BY trade_date) AS next_close
FROM stock_prices;

-- FIRST_VALUE / LAST_VALUE
SELECT trade_date, closing_price,
       FIRST_VALUE(closing_price) OVER (ORDER BY trade_date) AS first_price
FROM stock_prices;
```

### Aggregate Window Functions

```sql
-- Running total
SELECT trade_date, amount,
       SUM(amount) OVER (ORDER BY trade_date) AS running_total
FROM transactions;

-- Running total within partition
SELECT department, trade_date, amount,
       SUM(amount) OVER (PARTITION BY department ORDER BY trade_date) AS dept_running_total
FROM transactions;

-- Moving average (last 7 rows)
SELECT trade_date, closing_price,
       AVG(closing_price) OVER (
           ORDER BY trade_date
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ) AS moving_avg_7
FROM stock_prices;

-- COUNT, MIN, MAX work the same way
SELECT trade_date,
       COUNT(*) OVER (ORDER BY trade_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS count_7d
FROM stock_prices;
```

### Frame Specifications

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW    -- default for ORDER BY
ROWS BETWEEN 6 PRECEDING AND CURRENT ROW            -- last 7 rows including current
ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING     -- current to end
ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING             -- 3-row window
RANGE BETWEEN INTERVAL '7 days' PRECEDING AND CURRENT ROW  -- date-based range (Postgres)
```

---

## Common Table Expressions (CTEs)

CTEs make complex queries readable and composable. Think of them as named subqueries.

### Basic CTE

```sql
WITH high_earners AS (
    SELECT employee_id, name, salary, department
    FROM employees
    WHERE salary > 100000
)
SELECT department, COUNT(*) AS count, AVG(salary) AS avg_salary
FROM high_earners
GROUP BY department;
```

### Chained CTEs

```sql
WITH daily_totals AS (
    SELECT trade_date, SUM(amount) AS total_amount
    FROM transactions
    GROUP BY trade_date
),
with_running AS (
    SELECT trade_date, total_amount,
           SUM(total_amount) OVER (ORDER BY trade_date) AS cumulative
    FROM daily_totals
)
SELECT *
FROM with_running
WHERE cumulative > 1000000;
```

### Recursive CTE

```sql
-- Generate a date series (useful when you don't have generate_series)
WITH RECURSIVE dates AS (
    SELECT DATE '2025-01-01' AS dt
    UNION ALL
    SELECT dt + INTERVAL '1 day'
    FROM dates
    WHERE dt < DATE '2025-12-31'
)
SELECT dt FROM dates;

-- Org hierarchy traversal
WITH RECURSIVE org_tree AS (
    SELECT id, name, manager_id, 1 AS depth
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.id, e.name, e.manager_id, ot.depth + 1
    FROM employees e
    JOIN org_tree ot ON e.manager_id = ot.id
)
SELECT * FROM org_tree;
```

---

## JOIN Patterns

### Standard Joins

```sql
-- INNER JOIN: only matching rows from both tables
SELECT a.*, b.account_name
FROM transactions a
INNER JOIN accounts b ON a.account_id = b.id;

-- LEFT JOIN: all rows from left, NULLs where no match on right
SELECT a.*, b.account_name
FROM transactions a
LEFT JOIN accounts b ON a.account_id = b.id;

-- FULL OUTER JOIN: all rows from both, NULLs where no match
SELECT a.*, b.*
FROM table_a a
FULL OUTER JOIN table_b b ON a.id = b.id;

-- CROSS JOIN: cartesian product (every row paired with every row)
SELECT a.date, b.ticker
FROM dates a
CROSS JOIN tickers b;
```

### Anti-Join (find rows with NO match)

```sql
-- Find customers with no orders
SELECT c.*
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.customer_id IS NULL;

-- Equivalent using NOT EXISTS (often more readable)
SELECT c.*
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o WHERE o.customer_id = c.id
);

-- Equivalent using NOT IN (be careful with NULLs)
SELECT *
FROM customers
WHERE id NOT IN (SELECT customer_id FROM orders WHERE customer_id IS NOT NULL);
```

### Self-Join

```sql
-- Find employees who earn more than their manager
SELECT e.name AS employee, e.salary AS emp_salary,
       m.name AS manager, m.salary AS mgr_salary
FROM employees e
JOIN employees m ON e.manager_id = m.id
WHERE e.salary > m.salary;
```

---

## GROUP BY / HAVING / CASE WHEN

```sql
-- Basic aggregation
SELECT department, COUNT(*) AS emp_count, AVG(salary) AS avg_salary
FROM employees
GROUP BY department
HAVING COUNT(*) > 5;

-- CASE WHEN for conditional aggregation
SELECT
    department,
    COUNT(*) AS total,
    SUM(CASE WHEN salary > 100000 THEN 1 ELSE 0 END) AS high_earners,
    ROUND(100.0 * SUM(CASE WHEN salary > 100000 THEN 1 ELSE 0 END) / COUNT(*), 2) AS pct_high
FROM employees
GROUP BY department;

-- Pivot-style with CASE WHEN
SELECT
    product_id,
    SUM(CASE WHEN EXTRACT(QUARTER FROM sale_date) = 1 THEN amount ELSE 0 END) AS q1,
    SUM(CASE WHEN EXTRACT(QUARTER FROM sale_date) = 2 THEN amount ELSE 0 END) AS q2,
    SUM(CASE WHEN EXTRACT(QUARTER FROM sale_date) = 3 THEN amount ELSE 0 END) AS q3,
    SUM(CASE WHEN EXTRACT(QUARTER FROM sale_date) = 4 THEN amount ELSE 0 END) AS q4
FROM sales
GROUP BY product_id;
```

---

## UPSERT Patterns

### PostgreSQL: INSERT ... ON CONFLICT

```sql
-- Upsert: insert or update on conflict
INSERT INTO daily_metrics (metric_date, ticker, closing_price, volume)
VALUES ('2025-03-26', 'AAPL', 178.50, 52000000)
ON CONFLICT (metric_date, ticker)
DO UPDATE SET
    closing_price = EXCLUDED.closing_price,
    volume = EXCLUDED.volume,
    updated_at = NOW();

-- Upsert: insert or do nothing on conflict
INSERT INTO daily_metrics (metric_date, ticker, closing_price, volume)
VALUES ('2025-03-26', 'AAPL', 178.50, 52000000)
ON CONFLICT (metric_date, ticker)
DO NOTHING;
```

### MySQL: INSERT ... ON DUPLICATE KEY UPDATE

```sql
INSERT INTO daily_metrics (metric_date, ticker, closing_price, volume)
VALUES ('2025-03-26', 'AAPL', 178.50, 52000000)
ON DUPLICATE KEY UPDATE
    closing_price = VALUES(closing_price),
    volume = VALUES(volume);
```

### MERGE (Snowflake / SQL Server / Standard SQL)

```sql
MERGE INTO target_table t
USING source_table s
ON t.id = s.id
WHEN MATCHED THEN
    UPDATE SET t.value = s.value, t.updated_at = CURRENT_TIMESTAMP
WHEN NOT MATCHED THEN
    INSERT (id, value, created_at)
    VALUES (s.id, s.value, CURRENT_TIMESTAMP);
```

---

## Deduplication Patterns

```sql
-- Keep latest record per group using ROW_NUMBER
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY client_id, ticker ORDER BY trade_date DESC) AS rn
    FROM trades
)
SELECT * FROM ranked WHERE rn = 1;

-- Delete duplicates (keep the one with lowest id)
DELETE FROM trades
WHERE id NOT IN (
    SELECT MIN(id)
    FROM trades
    GROUP BY client_id, ticker, trade_date
);

-- Find duplicates
SELECT client_id, ticker, trade_date, COUNT(*) AS cnt
FROM trades
GROUP BY client_id, ticker, trade_date
HAVING COUNT(*) > 1;
```

---

## Date / Time Operations

```sql
-- PostgreSQL date functions
SELECT
    CURRENT_DATE,
    CURRENT_TIMESTAMP,
    DATE_TRUNC('month', trade_date) AS month_start,
    EXTRACT(YEAR FROM trade_date) AS yr,
    EXTRACT(DOW FROM trade_date) AS day_of_week,  -- 0=Sun, 6=Sat
    trade_date + INTERVAL '7 days' AS week_later,
    trade_date - INTERVAL '1 month' AS month_ago,
    AGE(CURRENT_DATE, trade_date) AS time_since
FROM trades;

-- Generate date series (Postgres)
SELECT generate_series(
    '2025-01-01'::date,
    '2025-12-31'::date,
    '1 day'::interval
)::date AS dt;
```

---

## Useful Patterns for Interviews

### Gaps and Islands

```sql
-- Find gaps in sequential IDs
WITH with_next AS (
    SELECT id, LEAD(id) OVER (ORDER BY id) AS next_id
    FROM records
)
SELECT id AS gap_start, next_id AS gap_end
FROM with_next
WHERE next_id - id > 1;
```

### Running Difference / Change Detection

```sql
SELECT trade_date, closing_price,
       closing_price - LAG(closing_price) OVER (ORDER BY trade_date) AS daily_change,
       ROUND(100.0 * (closing_price - LAG(closing_price) OVER (ORDER BY trade_date))
             / LAG(closing_price) OVER (ORDER BY trade_date), 2) AS pct_change
FROM stock_prices
WHERE ticker = 'AAPL';
```

### Top-N Per Group

```sql
-- Top 3 highest paid employees per department
WITH ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT * FROM ranked WHERE rnk <= 3;
```

---

## External Practice Links

- [DataLemur SQL Problems](https://datalemur.com/questions) — Free, data-engineer-focused, real company questions
- [LeetCode SQL 50 Study Plan](https://leetcode.com/studyplan/top-sql-50/) — Curated 50-problem set
- [LeetCode Database Problems](https://leetcode.com/problemset/database/) — Filter by Medium
- [HackerRank SQL](https://www.hackerrank.com/domains/sql) — Good for warm-up
- [StrataScratch](https://www.stratascratch.com/) — Real interview SQL questions from top companies
