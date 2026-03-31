-- ============================================================================
-- DAY 2: SQL PRACTICE PROBLEMS (10 Problems)
-- ============================================================================
-- Each problem has: schema, sample data, problem prompt, and solution.
-- TRY TO SOLVE EACH PROBLEM BEFORE SCROLLING TO THE SOLUTION.
--
-- External practice links:
--   DataLemur:   https://datalemur.com/questions
--   LeetCode:    https://leetcode.com/studyplan/top-sql-50/
--   StrataScratch: https://www.stratascratch.com/
-- ============================================================================


-- ============================================================================
-- PROBLEM 1: Deduplication — Keep Latest Record
-- ============================================================================
-- Difficulty: Easy-Medium
-- Similar to: DataLemur "Duplicate Job Listings" (LinkedIn)
-- Link: https://datalemur.com/questions/duplicate-job-listings
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_logins (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    login_date DATE NOT NULL,
    device VARCHAR(50)
);

INSERT INTO user_logins (user_id, login_date, device) VALUES
(1, '2025-01-01', 'mobile'),
(1, '2025-01-01', 'desktop'),
(2, '2025-01-01', 'mobile'),
(1, '2025-01-02', 'mobile'),
(2, '2025-01-02', 'tablet'),
(2, '2025-01-02', 'mobile'),
(3, '2025-01-01', 'desktop'),
(3, '2025-01-03', 'mobile');

-- PROMPT: For each user, return only their MOST RECENT login record.
--         If there are ties on date, keep the one with the highest id.
-- Expected: user_id 1 → 2025-01-02, user_id 2 → 2025-01-02, user_id 3 → 2025-01-03

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date DESC, id DESC) AS rn
    FROM user_logins
)
SELECT user_id, login_date, device
FROM ranked
WHERE rn = 1;


-- ============================================================================
-- PROBLEM 2: Running Total
-- ============================================================================
-- Difficulty: Easy
-- Similar to: LeetCode 1204 "Last Person to Fit in the Bus"
-- Link: https://leetcode.com/problems/last-person-to-fit-in-the-bus/
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_sales (
    sale_date DATE NOT NULL,
    region VARCHAR(20) NOT NULL,
    amount DECIMAL(10,2) NOT NULL
);

INSERT INTO daily_sales (sale_date, region, amount) VALUES
('2025-01-01', 'East', 100.00),
('2025-01-01', 'West', 200.00),
('2025-01-02', 'East', 150.00),
('2025-01-02', 'West', 250.00),
('2025-01-03', 'East', 120.00),
('2025-01-03', 'West', 180.00),
('2025-01-04', 'East', 200.00),
('2025-01-04', 'West', 300.00);

-- PROMPT: For each region, calculate the running total of sales ordered by date.
-- Expected output columns: sale_date, region, amount, running_total

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
SELECT sale_date, region, amount,
       SUM(amount) OVER (PARTITION BY region ORDER BY sale_date) AS running_total
FROM daily_sales
ORDER BY region, sale_date;


-- ============================================================================
-- PROBLEM 3: Ranking Within Groups (Top-N per group)
-- ============================================================================
-- Difficulty: Medium
-- Similar to: LeetCode 185 "Department Top Three Salaries"
-- Link: https://leetcode.com/problems/department-top-three-salaries/
-- ============================================================================

CREATE TABLE IF NOT EXISTS employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    department VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL
);

INSERT INTO employees (name, department, salary) VALUES
('Alice',   'Engineering', 130000),
('Bob',     'Engineering', 120000),
('Charlie', 'Engineering', 120000),
('Diana',   'Engineering', 110000),
('Eve',     'Sales',       90000),
('Frank',   'Sales',       85000),
('Grace',   'Sales',       80000),
('Hank',    'Sales',       80000),
('Ivy',     'Marketing',   95000),
('Jack',    'Marketing',   88000);

-- PROMPT: Find the top 3 highest-paid employees in each department.
--         If there are salary ties, include all employees at that salary level.
-- Expected: Engineering gets Alice, Bob, Charlie, Diana (Bob & Charlie tie at #2)

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH ranked AS (
    SELECT name, department, salary,
           DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT department, name, salary, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY department, rnk;


-- ============================================================================
-- PROBLEM 4: Gap Detection in Sequential Data
-- ============================================================================
-- Difficulty: Medium
-- Similar to: LeetCode 1285 "Find the Start and End of Continuous Ranges"
-- Link: https://leetcode.com/problems/find-the-start-and-end-number-of-continuous-ranges/
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_reports (
    report_date DATE NOT NULL PRIMARY KEY
);

INSERT INTO daily_reports (report_date) VALUES
('2025-01-01'), ('2025-01-02'), ('2025-01-03'),
('2025-01-06'), ('2025-01-07'),
('2025-01-10'),
('2025-01-12'), ('2025-01-13'), ('2025-01-14'), ('2025-01-15');

-- PROMPT: Find all gaps in the report dates.
--         Return the start_gap date and end_gap date for each missing range.
-- Expected: gap from 2025-01-04 to 2025-01-05,
--           gap from 2025-01-08 to 2025-01-09,
--           gap on 2025-01-11

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH with_next AS (
    SELECT report_date,
           LEAD(report_date) OVER (ORDER BY report_date) AS next_date
    FROM daily_reports
)
SELECT report_date + INTERVAL '1 day' AS gap_start,
       next_date - INTERVAL '1 day' AS gap_end
FROM with_next
WHERE next_date - report_date > 1;


-- ============================================================================
-- PROBLEM 5: Year-over-Year Comparison
-- ============================================================================
-- Difficulty: Medium
-- Similar to: DataLemur "Y-on-Y Growth Rate" (Wayfair)
-- Link: https://datalemur.com/questions/yoy-growth-rate
-- ============================================================================

CREATE TABLE IF NOT EXISTS monthly_revenue (
    revenue_month DATE NOT NULL,
    product VARCHAR(50) NOT NULL,
    revenue DECIMAL(12,2) NOT NULL
);

INSERT INTO monthly_revenue (revenue_month, product, revenue) VALUES
('2024-01-01', 'Widget A', 10000),
('2024-02-01', 'Widget A', 12000),
('2024-03-01', 'Widget A', 11000),
('2025-01-01', 'Widget A', 13000),
('2025-02-01', 'Widget A', 14000),
('2025-03-01', 'Widget A', 10500),
('2024-01-01', 'Widget B', 5000),
('2024-02-01', 'Widget B', 5500),
('2025-01-01', 'Widget B', 6000),
('2025-02-01', 'Widget B', 7000);

-- PROMPT: For each product and month, calculate the year-over-year revenue growth
--         percentage compared to the same month in the previous year.
-- Expected columns: product, month_num, revenue_2024, revenue_2025, yoy_pct_change

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH pivoted AS (
    SELECT product,
           EXTRACT(MONTH FROM revenue_month) AS month_num,
           SUM(CASE WHEN EXTRACT(YEAR FROM revenue_month) = 2024 THEN revenue END) AS revenue_2024,
           SUM(CASE WHEN EXTRACT(YEAR FROM revenue_month) = 2025 THEN revenue END) AS revenue_2025
    FROM monthly_revenue
    GROUP BY product, EXTRACT(MONTH FROM revenue_month)
)
SELECT product, month_num, revenue_2024, revenue_2025,
       ROUND(100.0 * (revenue_2025 - revenue_2024) / revenue_2024, 2) AS yoy_pct_change
FROM pivoted
WHERE revenue_2024 IS NOT NULL AND revenue_2025 IS NOT NULL
ORDER BY product, month_num;


-- ============================================================================
-- PROBLEM 6: Self-Join — Employee vs Manager Salary
-- ============================================================================
-- Difficulty: Easy
-- Similar to: LeetCode 181 "Employees Earning More Than Their Managers"
-- Link: https://leetcode.com/problems/employees-earning-more-than-their-managers/
-- ============================================================================

CREATE TABLE IF NOT EXISTS staff (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    manager_id INT
);

INSERT INTO staff (id, name, salary, manager_id) VALUES
(1, 'Alice',   150000, NULL),
(2, 'Bob',     130000, 1),
(3, 'Charlie', 160000, 1),
(4, 'Diana',   90000,  2),
(5, 'Eve',     135000, 2),
(6, 'Frank',   70000,  3);

-- PROMPT: Find all employees who earn more than their direct manager.
-- Expected: Charlie (160k > Alice's 150k), Eve (135k > Bob's 130k)

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
SELECT e.name AS employee, e.salary AS employee_salary,
       m.name AS manager, m.salary AS manager_salary
FROM staff e
JOIN staff m ON e.manager_id = m.id
WHERE e.salary > m.salary;


-- ============================================================================
-- PROBLEM 7: Anti-Join — Find Missing Records
-- ============================================================================
-- Difficulty: Easy-Medium
-- Similar to: LeetCode 183 "Customers Who Never Order"
-- Link: https://leetcode.com/problems/customers-who-never-order/
-- ============================================================================

CREATE TABLE IF NOT EXISTS all_dates (
    dt DATE NOT NULL PRIMARY KEY
);

CREATE TABLE IF NOT EXISTS data_loads (
    load_id SERIAL PRIMARY KEY,
    load_date DATE NOT NULL,
    source_system VARCHAR(50) NOT NULL,
    record_count INT NOT NULL
);

INSERT INTO all_dates (dt)
SELECT generate_series('2025-01-01'::date, '2025-01-10'::date, '1 day')::date;

INSERT INTO data_loads (load_date, source_system, record_count) VALUES
('2025-01-01', 'SystemA', 500),
('2025-01-02', 'SystemA', 480),
('2025-01-03', 'SystemA', 510),
('2025-01-05', 'SystemA', 490),
('2025-01-06', 'SystemA', 520),
('2025-01-08', 'SystemA', 505),
('2025-01-10', 'SystemA', 530);

-- PROMPT: Find all dates where SystemA did NOT load any data.
--         Use the all_dates table as a calendar reference.
-- Expected: 2025-01-04, 2025-01-07, 2025-01-09

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION (LEFT JOIN approach):
SELECT d.dt AS missing_date
FROM all_dates d
LEFT JOIN data_loads dl ON d.dt = dl.load_date AND dl.source_system = 'SystemA'
WHERE dl.load_id IS NULL
ORDER BY d.dt;

-- SOLUTION (NOT EXISTS approach):
SELECT d.dt AS missing_date
FROM all_dates d
WHERE NOT EXISTS (
    SELECT 1 FROM data_loads dl
    WHERE dl.load_date = d.dt AND dl.source_system = 'SystemA'
)
ORDER BY d.dt;


-- ============================================================================
-- PROBLEM 8: Consecutive Days Problem
-- ============================================================================
-- Difficulty: Medium-Hard
-- Similar to: LeetCode 601 "Human Traffic of Stadium"
-- Link: https://leetcode.com/problems/human-traffic-of-stadium/
-- ============================================================================

CREATE TABLE IF NOT EXISTS user_activity (
    user_id INT NOT NULL,
    activity_date DATE NOT NULL,
    PRIMARY KEY (user_id, activity_date)
);

INSERT INTO user_activity (user_id, activity_date) VALUES
(1, '2025-01-01'), (1, '2025-01-02'), (1, '2025-01-03'),
(1, '2025-01-06'), (1, '2025-01-07'),
(1, '2025-01-10'),
(2, '2025-01-01'),
(2, '2025-01-03'), (2, '2025-01-04'), (2, '2025-01-05'), (2, '2025-01-06');

-- PROMPT: Find users who were active for 3 or more consecutive days.
--         Return user_id, streak_start, streak_end, streak_length.
-- Expected: user 1 has a 3-day streak (Jan 1-3), user 2 has a 4-day streak (Jan 3-6)

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION (gaps-and-islands technique):
WITH islands AS (
    SELECT user_id, activity_date,
           activity_date - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY activity_date) * INTERVAL '1 day') AS grp
    FROM user_activity
)
SELECT user_id,
       MIN(activity_date) AS streak_start,
       MAX(activity_date) AS streak_end,
       COUNT(*) AS streak_length
FROM islands
GROUP BY user_id, grp
HAVING COUNT(*) >= 3
ORDER BY user_id, streak_start;


-- ============================================================================
-- PROBLEM 9: Median Calculation
-- ============================================================================
-- Difficulty: Medium-Hard
-- Similar to: LeetCode 569 "Median Employee Salary"
-- Link: https://leetcode.com/problems/median-employee-salary/
-- ============================================================================

CREATE TABLE IF NOT EXISTS order_values (
    order_id SERIAL PRIMARY KEY,
    category VARCHAR(50) NOT NULL,
    amount DECIMAL(10,2) NOT NULL
);

INSERT INTO order_values (category, amount) VALUES
('Electronics', 100), ('Electronics', 200), ('Electronics', 300),
('Electronics', 400), ('Electronics', 500),
('Clothing', 50), ('Clothing', 75), ('Clothing', 100), ('Clothing', 150);

-- PROMPT: Calculate the median order amount for each category.
-- Expected: Electronics median = 300, Clothing median = 87.50

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION (using PERCENTILE_CONT — PostgreSQL):
SELECT category,
       PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY amount) AS median_amount
FROM order_values
GROUP BY category;

-- SOLUTION (manual approach — works on any DB):
WITH counted AS (
    SELECT category, amount,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY amount) AS rn,
           COUNT(*) OVER (PARTITION BY category) AS cnt
    FROM order_values
)
SELECT category,
       AVG(amount) AS median_amount
FROM counted
WHERE rn IN (FLOOR((cnt + 1) / 2.0), CEIL((cnt + 1) / 2.0))
GROUP BY category;


-- ============================================================================
-- PROBLEM 10: Pivot / Conditional Aggregation
-- ============================================================================
-- Difficulty: Medium
-- Similar to: LeetCode 1179 "Reformat Department Table"
-- Link: https://leetcode.com/problems/reformat-department-table/
-- ============================================================================

CREATE TABLE IF NOT EXISTS pipeline_metrics (
    metric_date DATE NOT NULL,
    pipeline_name VARCHAR(50) NOT NULL,
    status VARCHAR(20) NOT NULL,  -- 'success', 'failure', 'skipped'
    duration_seconds INT
);

INSERT INTO pipeline_metrics (metric_date, pipeline_name, status, duration_seconds) VALUES
('2025-01-01', 'ingest_trades',   'success', 120),
('2025-01-01', 'ingest_prices',   'success', 90),
('2025-01-01', 'transform_portfolio', 'failure', 45),
('2025-01-02', 'ingest_trades',   'success', 115),
('2025-01-02', 'ingest_prices',   'failure', 30),
('2025-01-02', 'transform_portfolio', 'success', 200),
('2025-01-03', 'ingest_trades',   'success', 125),
('2025-01-03', 'ingest_prices',   'success', 88),
('2025-01-03', 'transform_portfolio', 'success', 190),
('2025-01-03', 'ingest_trades',   'skipped', NULL),
('2025-01-04', 'ingest_trades',   'failure', 10),
('2025-01-04', 'ingest_prices',   'success', 95),
('2025-01-04', 'transform_portfolio', 'skipped', NULL);

-- PROMPT: Create a summary showing, for each pipeline:
--         total_runs, success_count, failure_count, skipped_count,
--         success_rate (as percentage), avg_duration_on_success
-- Expected columns: pipeline_name, total_runs, success_count, failure_count,
--                   skipped_count, success_rate, avg_success_duration

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
SELECT pipeline_name,
       COUNT(*) AS total_runs,
       SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) AS success_count,
       SUM(CASE WHEN status = 'failure' THEN 1 ELSE 0 END) AS failure_count,
       SUM(CASE WHEN status = 'skipped' THEN 1 ELSE 0 END) AS skipped_count,
       ROUND(100.0 * SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) / COUNT(*), 1) AS success_rate,
       ROUND(AVG(CASE WHEN status = 'success' THEN duration_seconds END), 1) AS avg_success_duration
FROM pipeline_metrics
GROUP BY pipeline_name
ORDER BY pipeline_name;
