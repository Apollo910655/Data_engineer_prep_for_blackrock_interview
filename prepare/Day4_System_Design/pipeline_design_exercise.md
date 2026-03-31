# Day 4 — Pipeline Design Exercise

Practice designing a data pipeline end-to-end. This is the type of question you might get in the interview: "How would you design a system that does X?"

---

## The Prompt

> **Design a daily portfolio data ingestion and reporting pipeline for BlackRock SMA Solutions.**
>
> Requirements:
> - Ingest daily trade data from 3 different source systems (broker feeds, market data provider, internal order management system)
> - Each source delivers data in different formats (CSV, JSON API, database)
> - Data must be validated for quality before being used in reports
> - Generate daily client portfolio valuation reports
> - Reports must be available by 8 AM ET
> - Handle late-arriving data and source system outages gracefully
> - Data must be auditable (regulators may ask "where did this number come from?")

---

## Step 1: Identify the Data Sources

Before drawing anything, list what you're working with:

| Source                  | Format    | Delivery Method       | Frequency     | Volume        |
|-------------------------|-----------|-----------------------|---------------|---------------|
| Broker Trade Feeds      | CSV files | Dropped to S3 bucket  | Daily, 2-4 AM | ~500K rows    |
| Market Data API         | JSON API  | Pull via REST API     | Available 6 PM| ~10K tickers  |
| Order Management System | Database  | Read from PostgreSQL  | Real-time     | ~100K orders  |

---

## Step 2: Architecture Diagram

```mermaid
flowchart TD
    subgraph sources [Data Sources]
        BrokerCSV["Broker Trade Feeds (CSV/S3)"]
        MarketAPI["Market Data API (JSON)"]
        OrderDB["Order Management System (Postgres)"]
    end

    subgraph ingestion [Ingestion Layer - Airflow DAG]
        SensorS3["S3 Sensor: Wait for broker files"]
        ExtractAPI["Extract: Pull market data API"]
        ExtractDB["Extract: Query OMS database"]
    end

    subgraph bronze [Bronze Layer - Raw Storage]
        BronzeTrades["bronze.broker_trades (raw CSV as-is)"]
        BronzePrices["bronze.market_prices (raw JSON)"]
        BronzeOrders["bronze.oms_orders (raw snapshot)"]
    end

    subgraph silver [Silver Layer - Cleaned]
        SilverTrades["silver.trades (validated, deduped)"]
        SilverPrices["silver.prices (standardized)"]
        SilverOrders["silver.orders (normalized)"]
        DQChecks["Data Quality Checks"]
    end

    subgraph gold [Gold Layer - Business Ready]
        GoldPortfolio["gold.portfolio_valuations"]
        GoldReport["gold.client_daily_reports"]
    end

    subgraph delivery [Delivery]
        ReportAPI["Reporting API"]
        EmailReports["Email/PDF Reports"]
        Dashboard["BI Dashboard"]
    end

    BrokerCSV --> SensorS3
    MarketAPI --> ExtractAPI
    OrderDB --> ExtractDB

    SensorS3 --> BronzeTrades
    ExtractAPI --> BronzePrices
    ExtractDB --> BronzeOrders

    BronzeTrades --> DQChecks
    BronzePrices --> DQChecks
    BronzeOrders --> DQChecks

    DQChecks --> SilverTrades
    DQChecks --> SilverPrices
    DQChecks --> SilverOrders

    SilverTrades --> GoldPortfolio
    SilverPrices --> GoldPortfolio
    SilverOrders --> GoldPortfolio

    GoldPortfolio --> GoldReport
    GoldReport --> ReportAPI
    GoldReport --> EmailReports
    GoldReport --> Dashboard
```

---

## Step 3: Walk Through Each Layer

### Ingestion Layer

**Broker Trade Feeds (CSV):**
- Airflow S3 sensor waits for files to land in `s3://data-lake/broker-feeds/{date}/`
- Once detected, COPY INTO bronze table (Snowflake) or load with Python
- Keep raw CSV as-is — no transformations

**Market Data API (JSON):**
- PythonOperator calls market data REST API
- Paginate through results, handle rate limits
- Store raw JSON response in bronze layer
- Retry logic with exponential backoff (API might be slow after market close)

**Order Management System (Database):**
- Query OMS PostgreSQL using a date filter for the execution date
- Extract orders for that business day
- Load into bronze as a snapshot

```python
# Airflow DAG structure
with DAG("daily_portfolio_pipeline", schedule="0 5 * * 1-5"):

    wait_broker = S3KeySensor(task_id="wait_broker_files", ...)
    extract_market = PythonOperator(task_id="extract_market_data", ...)
    extract_oms = PythonOperator(task_id="extract_oms_orders", ...)

    load_bronze_trades = PythonOperator(task_id="load_bronze_trades", ...)
    load_bronze_prices = PythonOperator(task_id="load_bronze_prices", ...)
    load_bronze_orders = PythonOperator(task_id="load_bronze_orders", ...)

    validate = PythonOperator(task_id="run_dq_checks", ...)

    transform_silver = PythonOperator(task_id="transform_to_silver", ...)
    build_gold = PythonOperator(task_id="build_portfolio_valuations", ...)
    generate_reports = PythonOperator(task_id="generate_reports", ...)
    notify = PythonOperator(task_id="notify_stakeholders", trigger_rule="all_done", ...)

    # Dependencies
    wait_broker >> load_bronze_trades
    extract_market >> load_bronze_prices
    extract_oms >> load_bronze_orders

    [load_bronze_trades, load_bronze_prices, load_bronze_orders] >> validate
    validate >> transform_silver >> build_gold >> generate_reports >> notify
```

### Bronze Layer (Raw)

Store exact copies of source data:
- `bronze.broker_trades` — raw CSV rows with a `_loaded_at` timestamp
- `bronze.market_prices` — raw JSON stored in a VARIANT column (Snowflake) or as JSON text
- `bronze.oms_orders` — raw snapshot of the source table

**Key principle:** Never modify bronze data. It's your audit trail. If something goes wrong downstream, you can always trace back to what the source actually sent.

### Data Quality Checks

Run between bronze and silver. Fail the pipeline (or alert) if critical checks fail.

| Check                  | Rule                                          | Severity |
|------------------------|-----------------------------------------------|----------|
| Row count              | Broker file has > 0 rows                      | Critical |
| Schema validation      | All required columns present                  | Critical |
| Price range            | All prices > 0 and < $100,000                 | Critical |
| Ticker validity        | All tickers exist in reference table           | Warning  |
| Duplicate check        | No duplicate trade IDs within same source      | Critical |
| Freshness              | Market prices are from today (not stale)       | Critical |
| Completeness           | All expected tickers present in market data     | Warning  |
| Cross-source consistency| Trade counts roughly match OMS order counts   | Warning  |

```python
def run_dq_checks(**context):
    checks = [
        check_row_count(min_rows=100),
        check_schema(required_cols=["trade_id", "ticker", "price", "shares"]),
        check_price_range(min_val=0, max_val=100000),
        check_no_duplicates(key_cols=["trade_id"]),
        check_freshness(date_col="trade_date", expected_date=context["ds"]),
    ]

    failures = [c for c in checks if not c.passed]
    critical = [c for c in failures if c.severity == "critical"]

    if critical:
        raise ValueError(f"Critical DQ failures: {critical}")

    for warning in [c for c in failures if c.severity == "warning"]:
        logger.warning("DQ Warning: %s", warning.message)
```

### Silver Layer (Cleaned)

Transformations from bronze to silver:
1. **Parse and type-cast:** Convert strings to proper types (dates, numbers)
2. **Standardize:** Uppercase tickers, normalize date formats, unify schemas across sources
3. **Deduplicate:** Remove duplicate records (by trade_id + source)
4. **Validate foreign keys:** Ensure tickers exist in reference data
5. **Add metadata:** `_source_system`, `_processed_at`, `_batch_id`

```sql
-- Silver transformation (idempotent: delete then insert)
DELETE FROM silver.trades WHERE trade_date = '{{ ds }}';

INSERT INTO silver.trades
SELECT DISTINCT
    trade_id,
    UPPER(ticker) AS ticker,
    price::DECIMAL(12,4),
    shares::INT,
    side,
    trade_date::DATE,
    'broker_feed' AS _source_system,
    CURRENT_TIMESTAMP AS _processed_at
FROM bronze.broker_trades
WHERE trade_date = '{{ ds }}'
  AND price > 0
  AND trade_id IS NOT NULL;
```

### Gold Layer (Business Ready)

Combine silver tables into business-level aggregates:

```sql
-- Portfolio valuations: join trades with market prices
CREATE OR REPLACE TABLE gold.portfolio_valuations AS
SELECT
    t.client_id,
    t.ticker,
    SUM(CASE WHEN t.side = 'BUY' THEN t.shares ELSE -t.shares END) AS net_shares,
    p.close_price AS current_price,
    net_shares * p.close_price AS market_value,
    SUM(CASE WHEN t.side = 'BUY' THEN t.shares * t.price ELSE 0 END) AS total_cost_basis,
    market_value - total_cost_basis AS unrealized_gain_loss,
    '{{ ds }}' AS valuation_date
FROM silver.trades t
JOIN silver.prices p ON t.ticker = p.ticker AND p.price_date = '{{ ds }}'
GROUP BY t.client_id, t.ticker, p.close_price;
```

---

## Step 4: Handling Edge Cases

### Late-Arriving Data
- Broker files sometimes arrive late (after 5 AM instead of 2-4 AM)
- S3 sensor has a timeout of 3 hours
- If timeout: send alert, mark pipeline as "incomplete"
- Separate "late data catch-up" DAG runs at noon to pick up stragglers
- Gold layer recomputed after catch-up

### Source System Outage
- If market data API is down: use previous day's closing prices with a stale-data flag
- If OMS database is unreachable: retry 3 times with backoff, then fail with alert
- All failures trigger PagerDuty/Slack notifications

### Idempotency
- All silver/gold transformations use DELETE-then-INSERT for the execution date
- Re-running the DAG for any date produces identical results
- Bronze layer uses INSERT with dedup (ON CONFLICT DO NOTHING)

### Data Lineage / Auditability
- Every record carries `_source_system`, `_batch_id`, `_processed_at` metadata
- Bronze layer preserves raw data (audit trail)
- Snowflake time travel enables "what did this table look like yesterday?"
- Pipeline execution logs in Airflow provide full processing history

---

## Step 5: Technology Choices (Justify Each One)

| Component          | Technology   | Why                                                            |
|--------------------|-------------|----------------------------------------------------------------|
| Orchestration      | Airflow     | DAG-based, mature, team already knows it, good for batch       |
| Storage            | Snowflake   | Columnar, scales compute independently, good for analytics     |
| Raw file storage   | S3          | Cheap, durable, integrates with Snowflake stages               |
| Data quality       | Custom + Great Expectations | Flexible checks, integrates with Airflow     |
| Monitoring         | Datadog + Airflow UI | Pipeline metrics, alerting, dashboards              |
| Reporting          | BI tool (Tableau/Looker) | Client-facing dashboards, scheduled reports   |

---

## Step 6: How to Present This in an Interview

1. **Start with clarifying questions** (shows you think before building):
   - "What's the SLA for report delivery?"
   - "How many clients are we serving?"
   - "What's the expected data volume?"
   - "Are there existing systems I need to integrate with?"

2. **Draw the high-level architecture** (sources -> ingestion -> bronze -> silver -> gold -> delivery)

3. **Walk through the data flow** for one source end-to-end

4. **Discuss data quality** — this is critical in finance

5. **Address failure modes** — what breaks, how you handle it

6. **Mention tradeoffs** — "I chose batch over streaming because daily reports don't need real-time data, and batch is simpler to maintain and debug"

---

## Practice Exercise

On a blank piece of paper or whiteboard, try designing this pipeline from memory:

1. Draw the architecture diagram with all layers
2. List the Airflow DAG tasks and dependencies
3. Write out 5 data quality checks you'd implement
4. Explain how you'd handle the broker file arriving 2 hours late
5. Explain how you'd reprocess data for the last 30 days if you discovered a bug in the silver transformation

Time yourself: you should be able to walk through this in 10-15 minutes.
