# Day 4 — Data Engineering Concepts

Core concepts you should be able to explain clearly in an interview. For each topic, be ready to give a real example from your own experience.

---

## Data Modeling

### Star Schema vs Snowflake Schema

**Star Schema:**
- One central **fact table** (measurable events: trades, transactions, page views)
- Surrounded by **dimension tables** (descriptive attributes: clients, products, dates)
- Dimensions are denormalized (flat, no sub-tables)
- Faster queries, simpler joins
- More storage due to redundancy

```
           ┌──────────────┐
           │  dim_client   │
           └──────┬───────┘
                  │
┌─────────────┐   │   ┌──────────────┐
│  dim_date   ├───┼───┤  fact_trades  │
└─────────────┘   │   └──────┬───────┘
                  │          │
           ┌──────┴───────┐  │
           │  dim_ticker   │──┘
           └──────────────┘
```

**Snowflake Schema:**
- Same as star, but dimensions are **normalized** (broken into sub-tables)
- e.g., `dim_ticker` links to `dim_sector` links to `dim_industry`
- Less storage, more joins
- Harder to query, but better for data integrity

**When to use which:**
- Star: analytics, dashboards, OLAP queries (read-heavy)
- Snowflake: when storage cost matters or data integrity is critical
- At BlackRock: likely star/denormalized for reporting, more normalized upstream

### Fact Tables vs Dimension Tables

| Aspect      | Fact Table                | Dimension Table           |
|-------------|---------------------------|---------------------------|
| Contains    | Measurable events/metrics | Descriptive attributes    |
| Examples    | Trades, returns, flows    | Clients, tickers, dates   |
| Size        | Very large (millions+)    | Relatively small          |
| Changes     | Append-only (immutable)   | Slowly changing           |
| Keys        | Foreign keys to dims      | Primary/surrogate keys    |
| Grain       | One row per event         | One row per entity        |

### Slowly Changing Dimensions (SCD)

When a dimension attribute changes over time (e.g., client changes address, ticker changes sector):

**Type 1 — Overwrite:**
- Simply update the old value with the new one
- No history preserved
- Use when: history doesn't matter (e.g., fixing a typo)

**Type 2 — Add New Row:**
- Add a new row with the new value
- Old row marked with `effective_end_date`, new row has `effective_start_date`
- Often uses `is_current` flag
- Preserves full history
- Use when: you need audit trail (common in finance)

```
| client_id | name  | address    | eff_start  | eff_end    | is_current |
|-----------|-------|------------|------------|------------|------------|
| 101       | Alice | 123 Main   | 2024-01-01 | 2025-06-15 | false      |
| 101       | Alice | 456 Oak    | 2025-06-15 | 9999-12-31 | true       |
```

**Type 3 — Add New Column:**
- Add `previous_address` and `current_address` columns
- Only tracks one level of history
- Use when: you only need current and previous values

---

## OLTP vs OLAP

| Aspect            | OLTP                        | OLAP                         |
|-------------------|-----------------------------|------------------------------|
| Purpose           | Operational transactions    | Analytical queries           |
| Operations        | INSERT, UPDATE, DELETE      | SELECT (read-heavy)          |
| Data model        | Normalized (3NF)            | Denormalized (star/snowflake)|
| Query complexity  | Simple, targeted            | Complex, aggregations        |
| Response time     | Milliseconds                | Seconds to minutes           |
| Data volume       | Current data                | Historical data              |
| Users             | Application users           | Analysts, data scientists    |
| Examples          | PostgreSQL, MySQL           | Snowflake, Redshift, BigQuery|

**Key insight for interview:** Your ETL pipelines move data FROM OLTP systems TO OLAP systems. The source databases are OLTP (operational), and you transform + load into OLAP (analytical).

---

## Columnar vs Row-Based Storage

**Row-based (PostgreSQL, MySQL):**
- Stores data row by row on disk
- Great for: reading/writing full rows (OLTP)
- Bad for: scanning a single column across millions of rows

**Columnar (Snowflake, Redshift, Parquet):**
- Stores data column by column on disk
- Great for: analytical queries that scan specific columns
- Enables extreme compression (similar values in a column compress well)
- Bad for: single-row lookups, frequent updates

**Why this matters at BlackRock:** Portfolio reporting queries like "sum of all client holdings by ticker" scan one or two columns across millions of rows — columnar storage makes this orders of magnitude faster.

---

## Partitioning and Clustering

### Partitioning
- Divides a table into smaller physical segments
- Common partition keys: date, region, ticker
- Queries that filter on the partition key only scan relevant partitions

```sql
-- Postgres partitioning by date
CREATE TABLE trades (
    trade_id BIGINT,
    ticker VARCHAR(10),
    trade_date DATE,
    amount DECIMAL
) PARTITION BY RANGE (trade_date);

CREATE TABLE trades_2025_q1 PARTITION OF trades
    FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');
```

### Clustering
- Physical ordering of data within a table/partition
- In Snowflake: `CLUSTER BY (trade_date, ticker)`
- Improves query performance when filtering on clustered columns

**Interview tip:** "We partitioned by date because 90% of our queries filter on date range. This reduced scan time from minutes to seconds."

---

## Batch vs Streaming

| Aspect         | Batch                        | Streaming                     |
|----------------|------------------------------|-------------------------------|
| Latency        | Minutes to hours             | Seconds to milliseconds       |
| Processing     | Scheduled intervals          | Continuous                    |
| Volume          | Large chunks                 | One record at a time          |
| Complexity     | Simpler                      | More complex                  |
| Tools          | Airflow, Spark, dbt          | Kafka, Flink, Spark Streaming |
| Use case       | Daily reports, batch loads   | Real-time alerts, live feeds  |
| Error handling | Rerun the batch              | Dead letter queue, replay     |
| Idempotency    | Easier to achieve            | Harder (exactly-once)         |

### Delivery Guarantees (Streaming)
- **At-most-once:** May lose messages (fastest, no retries)
- **At-least-once:** May duplicate messages (common, handle with dedup)
- **Exactly-once:** No loss, no duplication (hardest, Kafka supports with transactions)

### When to use which
- **Batch:** End-of-day portfolio calculations, daily reports, bulk data loads
- **Streaming:** Market data feeds, real-time risk monitoring, trade execution alerts
- **Hybrid (Lambda architecture):** Both — batch for accuracy, stream for speed

**Connect to your experience:** "At Booz Allen, we used Airflow for batch processing of daily data feeds and Kafka for streaming use cases that needed near-real-time processing."

---

## Data Quality Patterns

### The Six Dimensions of Data Quality
1. **Completeness** — Are all expected records present?
2. **Accuracy** — Do values reflect reality?
3. **Consistency** — Do related records agree?
4. **Timeliness** — Is data arriving on schedule?
5. **Uniqueness** — Are there duplicates?
6. **Validity** — Do values conform to rules/constraints?

### Implementation Patterns

**Schema validation:** Check column types, required fields, value ranges
```python
assert all(col in df.columns for col in REQUIRED_COLUMNS)
assert df["price"].dtype == "float64"
assert (df["price"] > 0).all()
```

**Row count checks:** Compare expected vs actual counts
```python
expected = get_source_count(source_table)
actual = len(loaded_df)
assert abs(expected - actual) / expected < 0.01  # within 1%
```

**Freshness checks:** Ensure data isn't stale
```python
max_date = df["trade_date"].max()
assert (datetime.today().date() - max_date).days <= 1
```

**Referential integrity:** Foreign keys exist in parent table
```sql
SELECT t.ticker FROM trades t
LEFT JOIN tickers tk ON t.ticker = tk.ticker
WHERE tk.ticker IS NULL;  -- should return 0 rows
```

**Data contracts:** Schema agreements between producer and consumer teams

**Monitoring and alerting:** Track metrics over time, alert on anomalies

---

## Data Lake vs Data Warehouse vs Data Lakehouse

| Aspect        | Data Lake               | Data Warehouse          | Lakehouse               |
|---------------|-------------------------|-------------------------|-------------------------|
| Storage       | Raw files (any format)  | Structured tables       | Structured + raw        |
| Schema        | Schema-on-read          | Schema-on-write         | Both                    |
| Data types    | Any (structured, unstructured) | Structured only  | Any                     |
| Query engine  | Spark, Presto           | Snowflake, Redshift     | Databricks, Snowflake   |
| Cost          | Cheap storage           | Expensive compute       | Moderate                |
| Governance    | Hard to enforce         | Strong                  | Strong                  |
| Examples      | S3 + Spark              | Snowflake, Redshift     | Databricks, Delta Lake  |

### Bronze-Silver-Gold (Medallion Architecture)

You used this in your Space Weather project — be ready to explain it in detail.

- **Bronze (Raw):** Exact copy of source data, no transformations, full history
- **Silver (Cleaned):** Validated, deduplicated, standardized, typed correctly
- **Gold (Business):** Aggregated, enriched, ready for business consumption

```
Source APIs ──> Bronze (raw JSON) ──> Silver (clean tables) ──> Gold (reports/aggregates)
                 │                      │                        │
                 └─ Debugging           └─ Ad-hoc queries        └─ Dashboards, APIs
```

---

## ETL vs ELT

| Aspect     | ETL                          | ELT                          |
|------------|------------------------------|------------------------------|
| Transform  | Before loading               | After loading                |
| Where      | In pipeline code (Python)    | In the warehouse (SQL/dbt)   |
| Raw data   | Only transformed data stored | Raw data preserved           |
| Flexibility| Harder to change transforms  | Easy to re-transform         |
| Tools      | Airflow + Python             | Snowflake + dbt              |
| Trend      | Traditional                  | Modern (cheaper storage)     |

**Modern approach:** ELT is winning because storage is cheap (store everything raw) and warehouse compute is powerful (transform with SQL in Snowflake/BigQuery).

---

## Key Vocabulary Quick Reference

| Term                    | Definition                                                    |
|-------------------------|---------------------------------------------------------------|
| Idempotent              | Running the same operation multiple times produces same result|
| Backfill                | Re-processing historical data through a pipeline              |
| Data lineage            | Tracking where data came from and how it was transformed      |
| Data contract           | Agreement on schema/format between producer and consumer      |
| Dead letter queue       | Storage for messages that failed processing                   |
| Watermark               | Tracking point for how far processing has progressed          |
| Tombstone               | Marker indicating a record has been deleted                   |
| Surrogate key           | System-generated unique ID (vs natural/business key)          |
| Grain                   | The level of detail in a fact table (one row = one what?)     |
| Fanout                  | One input producing multiple outputs                          |
