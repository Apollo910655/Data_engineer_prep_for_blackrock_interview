# Day 4 — Snowflake Crash Course

Snowflake is listed as a desirable qualification on the job posting. You don't need to be an expert, but demonstrating awareness of how it works and why companies choose it will set you apart. BlackRock's SMA Solutions team likely uses Snowflake or a similar analytics engine.

---

## What is Snowflake?

Snowflake is a cloud-native **data warehouse** (now calling itself a "Data Cloud"). It runs on AWS, Azure, or GCP — you don't manage any infrastructure.

### Why Companies Choose Snowflake
- **Separation of storage and compute** — scale them independently
- **Near-zero maintenance** — no indexes to tune, no vacuuming, no partitioning to manage
- **Concurrency** — multiple teams can query without competing for resources
- **Semi-structured data support** — natively handles JSON, Avro, Parquet
- **Time travel and cloning** — powerful for debugging and testing

---

## Architecture: Three Layers

```
┌─────────────────────────────────────────────────┐
│            Cloud Services Layer                  │
│  (authentication, metadata, query optimization,  │
│   access control, infrastructure management)     │
└─────────────────────┬───────────────────────────┘
                      │
┌─────────────────────┴───────────────────────────┐
│            Compute Layer (Virtual Warehouses)     │
│                                                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐       │
│  │ WH: ETL  │  │ WH: BI   │  │ WH: DS   │       │
│  │ (X-Large)│  │ (Medium) │  │ (Large)  │       │
│  └──────────┘  └──────────┘  └──────────┘       │
└─────────────────────┬───────────────────────────┘
                      │
┌─────────────────────┴───────────────────────────┐
│            Storage Layer                          │
│  (Columnar, compressed, stored in cloud blob     │
│   storage — S3/Azure Blob/GCS)                   │
└─────────────────────────────────────────────────┘
```

### Key Insight
Each **virtual warehouse** is an independent compute cluster. Your ETL warehouse can process heavy loads without slowing down the BI team's queries. This is a major advantage over traditional databases where everyone shares one compute pool.

---

## Core Concepts

### Databases, Schemas, Tables
Same hierarchy as PostgreSQL:
```sql
CREATE DATABASE analytics;
CREATE SCHEMA analytics.raw;
CREATE TABLE analytics.raw.trades (
    trade_id STRING,
    ticker STRING,
    price NUMBER(12,4),
    shares INT,
    trade_date DATE
);
```

### Virtual Warehouses
- Named compute clusters (XS, S, M, L, XL, 2XL, etc.)
- Auto-suspend after idle period (saves money)
- Auto-resume when a query arrives
- Can scale up (bigger) or scale out (more clusters for concurrency)

```sql
CREATE WAREHOUSE etl_wh
    WAREHOUSE_SIZE = 'LARGE'
    AUTO_SUSPEND = 300        -- suspend after 5 min idle
    AUTO_RESUME = TRUE
    MIN_CLUSTER_COUNT = 1
    MAX_CLUSTER_COUNT = 3;    -- auto-scale for concurrency

USE WAREHOUSE etl_wh;
```

### Data Types
- Standard: `STRING`, `NUMBER`, `INT`, `FLOAT`, `DATE`, `TIMESTAMP`, `BOOLEAN`
- Semi-structured: `VARIANT` (holds JSON, Avro, etc.), `ARRAY`, `OBJECT`

---

## Loading Data

### Stages (Landing Zone for Files)
A **stage** is where you put files before loading them into tables.

```sql
-- Internal stage (managed by Snowflake)
CREATE STAGE my_stage;

-- External stage (points to S3/Azure Blob/GCS)
CREATE STAGE s3_stage
    URL = 's3://my-bucket/data/'
    CREDENTIALS = (AWS_KEY_ID='...' AWS_SECRET_KEY='...');

-- List files in a stage
LIST @s3_stage;
```

### COPY INTO (Bulk Loading)
The primary way to load data into Snowflake.

```sql
-- Load CSV from stage into table
COPY INTO raw.trades
FROM @s3_stage/trades/
FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"')
ON_ERROR = 'CONTINUE';     -- skip bad rows (or ABORT_STATEMENT)

-- Load JSON
COPY INTO raw.events
FROM @s3_stage/events/
FILE_FORMAT = (TYPE = 'JSON')
MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;

-- Load Parquet
COPY INTO raw.prices
FROM @s3_stage/prices/
FILE_FORMAT = (TYPE = 'PARQUET');
```

### Snowpipe (Continuous / Streaming Load)
- Automatically loads files as they arrive in the stage
- Event-driven (triggered by S3 notifications)
- Near-real-time ingestion without scheduling

```sql
CREATE PIPE my_pipe
    AUTO_INGEST = TRUE
AS
    COPY INTO raw.trades
    FROM @s3_stage/trades/
    FILE_FORMAT = (TYPE = 'PARQUET');
```

---

## Querying Semi-Structured Data

Snowflake can query JSON directly — very relevant for API data.

```sql
-- If you loaded raw JSON into a VARIANT column
SELECT
    raw:trade_id::STRING AS trade_id,
    raw:ticker::STRING AS ticker,
    raw:metrics.price::FLOAT AS price,
    raw:metrics.volume::INT AS volume,
    raw:timestamp::TIMESTAMP AS trade_ts
FROM raw.events;

-- FLATTEN: explode nested arrays
SELECT
    f.value:id::STRING AS item_id,
    f.value:amount::FLOAT AS amount
FROM raw.orders,
LATERAL FLATTEN(input => raw.orders.line_items) f;
```

---

## Time Travel

Query data as it existed at a previous point in time. Incredibly useful for debugging and auditing — especially important in finance.

```sql
-- Query table as of 1 hour ago
SELECT * FROM trades AT (OFFSET => -3600);

-- Query table as of a specific timestamp
SELECT * FROM trades AT (TIMESTAMP => '2025-03-25 14:00:00'::TIMESTAMP);

-- Query table before a specific statement ran
SELECT * FROM trades BEFORE (STATEMENT => '<query_id>');

-- Restore a dropped table
UNDROP TABLE trades;
```

Default retention: 1 day (Enterprise: up to 90 days).

---

## Zero-Copy Cloning

Create an instant copy of a table, schema, or database without duplicating storage. Only stores the differences (copy-on-write).

```sql
-- Clone a table (instant, zero additional storage)
CREATE TABLE trades_backup CLONE trades;

-- Clone an entire schema for testing
CREATE SCHEMA staging CLONE production;

-- Clone a database
CREATE DATABASE dev CLONE prod;
```

**Use case:** "Before running a migration, we clone the production database to dev, test the migration there, then apply to production."

---

## Tasks and Streams (Scheduling + CDC)

### Tasks (Scheduled Jobs)
Snowflake's built-in scheduler — similar to cron or Airflow for simple cases.

```sql
CREATE TASK daily_transform
    WAREHOUSE = etl_wh
    SCHEDULE = 'USING CRON 0 6 * * * America/New_York'  -- 6 AM ET daily
AS
    INSERT INTO gold.daily_summary
    SELECT ticker, trade_date, SUM(amount) AS total_volume
    FROM silver.trades
    WHERE trade_date = CURRENT_DATE - 1
    GROUP BY ticker, trade_date;
```

### Streams (Change Data Capture)
Track changes (inserts, updates, deletes) on a table.

```sql
CREATE STREAM trades_stream ON TABLE raw.trades;

-- See what changed since last consumption
SELECT * FROM trades_stream;
-- Returns rows with METADATA$ACTION ('INSERT', 'DELETE')
-- and METADATA$ISUPDATE (TRUE if part of an update)

-- Consume changes (process and move forward)
INSERT INTO silver.trades
SELECT trade_id, ticker, price, shares, trade_date
FROM trades_stream
WHERE METADATA$ACTION = 'INSERT';
```

---

## Key Snowflake Features for Interviews

| Feature                | What to Say                                                   |
|------------------------|---------------------------------------------------------------|
| Storage/compute split  | "Scale compute without moving data. Pay for what you use."    |
| Virtual warehouses     | "Isolated compute for different workloads. No resource contention." |
| VARIANT type           | "Natively query JSON without pre-defining a schema."          |
| Time travel            | "Query historical data states for debugging and auditing."    |
| Zero-copy clone        | "Instant dev/test environments without duplicating data."     |
| Snowpipe               | "Near-real-time ingestion triggered by file arrival events."  |
| COPY INTO              | "Bulk load from S3/Azure Blob with format handling built in." |
| FLATTEN                | "Explode nested JSON arrays into rows for querying."          |
| Streams + Tasks        | "Built-in CDC and scheduling for simple ELT patterns."        |

---

## Snowflake vs Other Warehouses

| Feature          | Snowflake          | Redshift            | BigQuery            | Databricks          |
|------------------|--------------------|---------------------|---------------------|---------------------|
| Storage/compute  | Separated           | Coupled (RA3 separated) | Separated       | Separated           |
| Scaling          | Instant             | Minutes (resize)    | Automatic           | Auto-scale          |
| Semi-structured  | VARIANT (native)   | SUPER type          | Nested/repeated     | JSON support         |
| Serverless       | Yes (Snowpipe)     | Serverless option   | Fully serverless    | SQL Serverless       |
| Pricing          | Per-second compute  | Per-node-hour       | Per-query (bytes)   | DBU-based            |

---

## How to Talk About Snowflake If You Haven't Used It

If the interviewer asks about Snowflake and you don't have hands-on experience, say something like:

> "I haven't used Snowflake in production, but I'm familiar with its architecture — the separation of storage and compute is the key differentiator. In my current role I've used PostgreSQL and Redshift, which share many SQL concepts. I've also worked with the bronze-silver-gold pattern that maps well to Snowflake's database/schema hierarchy. The VARIANT type for semi-structured data and time travel for debugging are features I'd be excited to leverage."

This shows you did your homework without pretending to have experience you don't.
