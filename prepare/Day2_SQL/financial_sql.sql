-- ============================================================================
-- DAY 2: FINANCIAL SQL PRACTICE (5 Problems)
-- ============================================================================
-- These problems use financial data scenarios relevant to BlackRock SMA Solutions.
-- Think: portfolio management, stock prices, client reporting, compliance.
--
-- Extra practice:
--   DataLemur:     https://datalemur.com/questions (filter: "Medium")
--   StrataScratch: https://www.stratascratch.com/ (search "finance" questions)
-- ============================================================================


-- ============================================================================
-- SHARED SCHEMA: These tables are used across multiple problems.
-- ============================================================================

CREATE TABLE IF NOT EXISTS stock_prices (
    ticker VARCHAR(10) NOT NULL,
    trade_date DATE NOT NULL,
    open_price DECIMAL(12,4),
    close_price DECIMAL(12,4),
    high_price DECIMAL(12,4),
    low_price DECIMAL(12,4),
    volume BIGINT,
    PRIMARY KEY (ticker, trade_date)
);

CREATE TABLE IF NOT EXISTS client_portfolios (
    client_id INT NOT NULL,
    ticker VARCHAR(10) NOT NULL,
    shares DECIMAL(12,4) NOT NULL,
    cost_basis DECIMAL(12,4) NOT NULL,
    acquisition_date DATE NOT NULL,
    PRIMARY KEY (client_id, ticker)
);

CREATE TABLE IF NOT EXISTS transactions (
    txn_id SERIAL PRIMARY KEY,
    client_id INT NOT NULL,
    ticker VARCHAR(10) NOT NULL,
    txn_type VARCHAR(4) NOT NULL,  -- 'BUY' or 'SELL'
    shares DECIMAL(12,4) NOT NULL,
    price_per_share DECIMAL(12,4) NOT NULL,
    txn_date DATE NOT NULL,
    txn_time TIMESTAMP NOT NULL
);

-- Sample stock prices (3 weeks of daily data for 3 tickers)
INSERT INTO stock_prices (ticker, trade_date, open_price, close_price, high_price, low_price, volume) VALUES
('AAPL', '2025-03-03', 175.00, 176.50, 177.20, 174.80, 52000000),
('AAPL', '2025-03-04', 176.50, 175.80, 177.00, 175.00, 48000000),
('AAPL', '2025-03-05', 175.80, 178.20, 178.50, 175.50, 55000000),
('AAPL', '2025-03-06', 178.20, 177.90, 179.00, 177.00, 50000000),
('AAPL', '2025-03-07', 177.90, 179.50, 180.00, 177.50, 60000000),
('AAPL', '2025-03-10', 179.50, 180.20, 181.00, 179.00, 53000000),
('AAPL', '2025-03-11', 180.20, 178.00, 180.50, 177.50, 62000000),
('AAPL', '2025-03-12', 178.00, 179.30, 179.80, 177.80, 49000000),
('AAPL', '2025-03-13', 179.30, 181.50, 182.00, 179.00, 58000000),
('AAPL', '2025-03-14', 181.50, 182.00, 183.00, 181.00, 51000000),
('MSFT', '2025-03-03', 410.00, 412.50, 414.00, 409.00, 25000000),
('MSFT', '2025-03-04', 412.50, 411.00, 413.50, 410.00, 22000000),
('MSFT', '2025-03-05', 411.00, 415.00, 416.00, 410.50, 28000000),
('MSFT', '2025-03-06', 415.00, 413.50, 416.00, 412.00, 24000000),
('MSFT', '2025-03-07', 413.50, 418.00, 419.00, 413.00, 30000000),
('MSFT', '2025-03-10', 418.00, 420.00, 421.00, 417.50, 27000000),
('MSFT', '2025-03-11', 420.00, 416.50, 421.00, 415.00, 32000000),
('MSFT', '2025-03-12', 416.50, 418.00, 419.00, 415.50, 23000000),
('MSFT', '2025-03-13', 418.00, 422.00, 423.00, 417.50, 29000000),
('MSFT', '2025-03-14', 422.00, 424.00, 425.00, 421.00, 26000000),
('GOOGL', '2025-03-03', 165.00, 166.20, 167.00, 164.50, 35000000),
('GOOGL', '2025-03-04', 166.20, 165.50, 167.00, 164.80, 32000000),
('GOOGL', '2025-03-05', 165.50, 168.00, 168.50, 165.00, 38000000),
('GOOGL', '2025-03-06', 168.00, 167.30, 169.00, 166.50, 33000000),
('GOOGL', '2025-03-07', 167.30, 170.00, 170.50, 167.00, 40000000),
('GOOGL', '2025-03-10', 170.00, 171.50, 172.00, 169.50, 36000000),
('GOOGL', '2025-03-11', 171.50, 169.00, 172.00, 168.00, 42000000),
('GOOGL', '2025-03-12', 169.00, 170.50, 171.00, 168.50, 34000000),
('GOOGL', '2025-03-13', 170.50, 173.00, 174.00, 170.00, 39000000),
('GOOGL', '2025-03-14', 173.00, 174.50, 175.00, 172.50, 37000000);

-- Sample client portfolios
INSERT INTO client_portfolios (client_id, ticker, shares, cost_basis, acquisition_date) VALUES
(101, 'AAPL',  500,  165.00, '2024-06-15'),
(101, 'MSFT',  200,  380.00, '2024-03-20'),
(101, 'GOOGL', 300,  155.00, '2024-09-10'),
(102, 'AAPL',  1000, 170.00, '2024-01-10'),
(102, 'MSFT',  150,  400.00, '2024-07-05'),
(103, 'GOOGL', 800,  160.00, '2024-04-22'),
(103, 'AAPL',  250,  172.00, '2024-11-01'),
(104, 'MSFT',  500,  395.00, '2024-02-15'),
(104, 'GOOGL', 400,  158.00, '2024-05-30'),
(104, 'AAPL',  350,  168.00, '2024-08-12');

-- Sample transactions
INSERT INTO transactions (client_id, ticker, txn_type, shares, price_per_share, txn_date, txn_time) VALUES
(101, 'AAPL',  'BUY',  100, 176.50, '2025-03-03', '2025-03-03 09:35:00'),
(101, 'AAPL',  'SELL', 50,  178.20, '2025-03-05', '2025-03-05 14:20:00'),
(101, 'MSFT',  'BUY',  30,  412.50, '2025-03-04', '2025-03-04 10:15:00'),
(102, 'AAPL',  'SELL', 200, 179.50, '2025-03-07', '2025-03-07 11:00:00'),
(102, 'AAPL',  'BUY',  150, 178.00, '2025-03-11', '2025-03-11 09:45:00'),
(102, 'AAPL',  'SELL', 100, 181.50, '2025-03-13', '2025-03-13 15:30:00'),
(102, 'MSFT',  'BUY',  50,  418.00, '2025-03-10', '2025-03-10 13:00:00'),
(103, 'GOOGL', 'SELL', 100, 170.00, '2025-03-07', '2025-03-07 10:30:00'),
(103, 'GOOGL', 'BUY',  200, 169.00, '2025-03-11', '2025-03-11 11:15:00'),
(104, 'MSFT',  'SELL', 100, 420.00, '2025-03-10', '2025-03-10 14:00:00'),
(104, 'AAPL',  'BUY',  75,  179.30, '2025-03-12', '2025-03-12 09:50:00'),
(101, 'AAPL',  'BUY',  200, 176.50, '2025-03-03', '2025-03-03 14:55:00'),
(101, 'GOOGL', 'BUY',  50,  166.20, '2025-03-04', '2025-03-04 15:30:00');


-- ============================================================================
-- PROBLEM 1: 5-Day Moving Average of Closing Prices
-- ============================================================================
-- Context: Moving averages are one of the most common financial calculations.
--          At BlackRock, you'd compute these for portfolio analytics and reporting.
-- ============================================================================

-- PROMPT: For each ticker, calculate the 5-day moving average of the closing price.
--         Only include rows where we have a full 5 days of data (no partial windows).
--         Return: ticker, trade_date, close_price, moving_avg_5d
--         Order by ticker, trade_date.

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH with_ma AS (
    SELECT ticker, trade_date, close_price,
           AVG(close_price) OVER (
               PARTITION BY ticker
               ORDER BY trade_date
               ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
           ) AS moving_avg_5d,
           COUNT(*) OVER (
               PARTITION BY ticker
               ORDER BY trade_date
               ROWS BETWEEN 4 PRECEDING AND CURRENT ROW
           ) AS window_size
    FROM stock_prices
)
SELECT ticker, trade_date, close_price,
       ROUND(moving_avg_5d, 4) AS moving_avg_5d
FROM with_ma
WHERE window_size = 5
ORDER BY ticker, trade_date;


-- ============================================================================
-- PROBLEM 2: Month-Over-Month Portfolio Value Change
-- ============================================================================
-- Context: SMA Solutions generates client reports. Tracking portfolio value
--          changes over time is fundamental to client communications.
-- ============================================================================

-- PROMPT: Using the client_portfolios and the latest available stock_prices (2025-03-14),
--         calculate each client's total portfolio value (shares * latest close_price),
--         total cost basis (shares * cost_basis), and overall unrealized gain/loss percentage.
--         Return: client_id, total_market_value, total_cost, unrealized_gain_loss,
--                 gain_loss_pct (rounded to 2 decimal places)
--         Order by gain_loss_pct descending.

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH latest_prices AS (
    SELECT ticker, close_price
    FROM stock_prices
    WHERE trade_date = '2025-03-14'
),
portfolio_valued AS (
    SELECT cp.client_id,
           cp.ticker,
           cp.shares,
           cp.shares * lp.close_price AS market_value,
           cp.shares * cp.cost_basis AS cost_value
    FROM client_portfolios cp
    JOIN latest_prices lp ON cp.ticker = lp.ticker
)
SELECT client_id,
       ROUND(SUM(market_value), 2) AS total_market_value,
       ROUND(SUM(cost_value), 2) AS total_cost,
       ROUND(SUM(market_value) - SUM(cost_value), 2) AS unrealized_gain_loss,
       ROUND(100.0 * (SUM(market_value) - SUM(cost_value)) / SUM(cost_value), 2) AS gain_loss_pct
FROM portfolio_valued
GROUP BY client_id
ORDER BY gain_loss_pct DESC;


-- ============================================================================
-- PROBLEM 3: Detect Anomalous Trading Activity
-- ============================================================================
-- Context: In financial services, detecting unusual trading patterns is critical
--          for compliance and risk management.
-- ============================================================================

-- PROMPT: Find clients who executed more than 3 transactions on the same ticker
--         within the same week (Mon-Sun), OR who had a single transaction where
--         (shares * price_per_share) exceeded $30,000.
--         Return: client_id, ticker, txn_week (Monday of that week), txn_count,
--                 max_single_txn_value, flag_reason ('high_frequency' or 'large_value' or 'both')

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH weekly_summary AS (
    SELECT client_id, ticker,
           DATE_TRUNC('week', txn_date)::date AS txn_week,
           COUNT(*) AS txn_count,
           MAX(shares * price_per_share) AS max_single_txn_value
    FROM transactions
    GROUP BY client_id, ticker, DATE_TRUNC('week', txn_date)
)
SELECT client_id, ticker, txn_week, txn_count, 
       ROUND(max_single_txn_value, 2) AS max_single_txn_value,
       CASE
           WHEN txn_count > 3 AND max_single_txn_value > 30000 THEN 'both'
           WHEN txn_count > 3 THEN 'high_frequency'
           WHEN max_single_txn_value > 30000 THEN 'large_value'
       END AS flag_reason
FROM weekly_summary
WHERE txn_count > 3 OR max_single_txn_value > 30000
ORDER BY client_id, txn_week;


-- ============================================================================
-- PROBLEM 4: Daily Trading Volume vs 10-Day Average (Spike Detection)
-- ============================================================================
-- Context: Volume spikes often indicate market-moving events. A data engineer
--          at BlackRock would build pipelines that flag these anomalies.
-- ============================================================================

-- PROMPT: For each ticker and trade day, compare the day's volume against
--         the trailing 10-day average volume (using all available prior days).
--         Flag days where volume is more than 1.2x the trailing average.
--         Return: ticker, trade_date, volume, trailing_avg_volume (rounded),
--                 volume_ratio (rounded to 2 decimals), is_spike (boolean)
--         Only include rows where we have at least 3 prior days of data.

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH with_trailing AS (
    SELECT ticker, trade_date, volume,
           AVG(volume) OVER (
               PARTITION BY ticker
               ORDER BY trade_date
               ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING
           ) AS trailing_avg_volume,
           COUNT(*) OVER (
               PARTITION BY ticker
               ORDER BY trade_date
               ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING
           ) AS prior_days
    FROM stock_prices
)
SELECT ticker, trade_date, volume,
       ROUND(trailing_avg_volume) AS trailing_avg_volume,
       ROUND(volume / trailing_avg_volume, 2) AS volume_ratio,
       volume > trailing_avg_volume * 1.2 AS is_spike
FROM with_trailing
WHERE prior_days >= 3
ORDER BY ticker, trade_date;


-- ============================================================================
-- PROBLEM 5: Client Transaction Summary with Realized Gains
-- ============================================================================
-- Context: Calculating realized gains/losses is core to SMA Solutions' reporting.
--          This combines joins, aggregation, and financial logic.
-- ============================================================================

-- PROMPT: For each client, calculate:
--         1. Total number of BUY and SELL transactions
--         2. Total dollar amount spent on BUYs (shares * price_per_share)
--         3. Total dollar amount received from SELLs
--         4. Net cash flow (sells - buys, positive means net seller)
--         5. Most-traded ticker (the one with the most total transactions)
--
--         Return: client_id, buy_count, sell_count, total_bought, total_sold,
--                 net_cash_flow, most_traded_ticker
--         Order by client_id.

-- ~~~~~~~~~ TRY IT YOURSELF ABOVE THIS LINE ~~~~~~~~~

-- SOLUTION:
WITH txn_summary AS (
    SELECT client_id,
           SUM(CASE WHEN txn_type = 'BUY' THEN 1 ELSE 0 END) AS buy_count,
           SUM(CASE WHEN txn_type = 'SELL' THEN 1 ELSE 0 END) AS sell_count,
           SUM(CASE WHEN txn_type = 'BUY' THEN shares * price_per_share ELSE 0 END) AS total_bought,
           SUM(CASE WHEN txn_type = 'SELL' THEN shares * price_per_share ELSE 0 END) AS total_sold
    FROM transactions
    GROUP BY client_id
),
ticker_counts AS (
    SELECT client_id, ticker, COUNT(*) AS ticker_txn_count,
           ROW_NUMBER() OVER (PARTITION BY client_id ORDER BY COUNT(*) DESC, ticker) AS rn
    FROM transactions
    GROUP BY client_id, ticker
)
SELECT ts.client_id,
       ts.buy_count,
       ts.sell_count,
       ROUND(ts.total_bought, 2) AS total_bought,
       ROUND(ts.total_sold, 2) AS total_sold,
       ROUND(ts.total_sold - ts.total_bought, 2) AS net_cash_flow,
       tc.ticker AS most_traded_ticker
FROM txn_summary ts
JOIN ticker_counts tc ON ts.client_id = tc.client_id AND tc.rn = 1
ORDER BY ts.client_id;
