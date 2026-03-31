# Day 4 — Apache Airflow Deep Dive

Airflow is core to your experience (resume mentions it multiple times) and DAG-based scheduling is a desirable qualification on the job posting. Expect questions here.

---

## What is Airflow?

Apache Airflow is a **workflow orchestration platform**. It lets you define, schedule, and monitor data pipelines as **DAGs** (Directed Acyclic Graphs). Think of it as a sophisticated cron that understands task dependencies, has a web UI, handles retries, and tracks execution history.

### Key Point for Interviews
Airflow is an **orchestrator**, not a data processing engine. It tells other systems **when** and **in what order** to run tasks. The actual processing happens in Spark, Python scripts, SQL engines, etc.

---

## Core Concepts

### DAG (Directed Acyclic Graph)
- A collection of tasks with defined dependencies
- "Directed" = tasks have an order
- "Acyclic" = no circular dependencies (A -> B -> A is illegal)
- Defined in Python files in the `dags/` folder

```python
from airflow import DAG
from airflow.operators.python import PythonOperator
from datetime import datetime, timedelta

default_args = {
    "owner": "data-team",
    "depends_on_past": False,
    "email_on_failure": True,
    "email": ["team@company.com"],
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="daily_portfolio_pipeline",
    default_args=default_args,
    description="Daily portfolio data ingestion and transformation",
    schedule_interval="0 6 * * *",  # 6 AM daily
    start_date=datetime(2025, 1, 1),
    catchup=False,
    tags=["portfolio", "daily"],
) as dag:

    extract = PythonOperator(
        task_id="extract_trades",
        python_callable=extract_trades_func,
    )

    validate = PythonOperator(
        task_id="validate_data",
        python_callable=validate_data_func,
    )

    transform = PythonOperator(
        task_id="transform_to_silver",
        python_callable=transform_func,
    )

    load = PythonOperator(
        task_id="load_to_gold",
        python_callable=load_func,
    )

    notify = PythonOperator(
        task_id="send_notification",
        python_callable=notify_func,
        trigger_rule="all_done",  # runs even if upstream fails
    )

    extract >> validate >> transform >> load >> notify
```

### Task
- A single unit of work within a DAG
- Defined using **Operators**
- Has a state: `queued`, `running`, `success`, `failed`, `skipped`, `up_for_retry`

### Operator Types

| Operator             | Purpose                                    | Example Use                    |
|---------------------|--------------------------------------------|--------------------------------|
| `PythonOperator`    | Run a Python function                      | ETL logic, API calls           |
| `BashOperator`      | Run a bash command                         | Run scripts, dbt commands      |
| `SqlOperator`       | Execute SQL                                | Transform data in warehouse    |
| `S3ToSnowflake`     | Load files from S3 to Snowflake            | Bulk data loading              |
| `DummyOperator`     | No-op placeholder                          | Branching, grouping            |
| `BranchPythonOperator`| Choose which downstream path to run     | Conditional logic              |
| `TriggerDagRunOperator`| Trigger another DAG                    | Pipeline chaining              |

### Sensors
Operators that **wait** for a condition to be met before proceeding.

```python
from airflow.sensors.s3_key_sensor import S3KeySensor

wait_for_file = S3KeySensor(
    task_id="wait_for_trades_file",
    bucket_name="data-lake",
    bucket_key="raw/trades/{{ ds }}/trades.parquet",
    timeout=3600,          # wait up to 1 hour
    poke_interval=60,      # check every 60 seconds
    mode="reschedule",     # free up worker slot while waiting
)
```

---

## Task Dependencies

```python
# Linear chain
extract >> validate >> transform >> load

# Fan-out (parallel)
extract >> [validate_trades, validate_prices, validate_clients]

# Fan-in (join)
[validate_trades, validate_prices, validate_clients] >> transform

# Complex dependency
extract >> [validate_trades, validate_prices]
validate_trades >> transform_trades
validate_prices >> transform_prices
[transform_trades, transform_prices] >> load_to_warehouse
```

---

## XCom (Cross-Communication)

Mechanism for tasks to pass small pieces of data between each other.

```python
def extract_task(**context):
    record_count = run_extraction()
    context["ti"].xcom_push(key="record_count", value=record_count)
    return record_count  # return value is auto-pushed as XCom

def validate_task(**context):
    count = context["ti"].xcom_pull(task_ids="extract_task", key="record_count")
    if count == 0:
        raise ValueError("No records extracted")
```

**Important caveat:** XCom stores data in the Airflow metadata database. Only use it for small values (counts, file paths, status flags). Never pass dataframes or large payloads through XCom.

---

## Idempotency — The Most Important Pattern

**An idempotent pipeline produces the same result regardless of how many times you run it.**

This is critical because pipelines fail and need to be re-run. If re-running a pipeline doubles the data, you have a problem.

### How to Achieve Idempotency

**1. Use upserts instead of inserts:**
```sql
INSERT INTO silver.trades (trade_id, ticker, price, trade_date)
VALUES (%(trade_id)s, %(ticker)s, %(price)s, %(trade_date)s)
ON CONFLICT (trade_id)
DO UPDATE SET price = EXCLUDED.price, updated_at = NOW();
```

**2. Delete-then-insert (partition replacement):**
```sql
DELETE FROM silver.trades WHERE trade_date = '{{ ds }}';
INSERT INTO silver.trades SELECT * FROM staging.trades WHERE trade_date = '{{ ds }}';
```

**3. Use execution date for partitioning:**
```python
# Process only data for the DAG's logical execution date, not "today"
def extract(**context):
    execution_date = context["ds"]  # "2025-03-26" — the logical date
    query = f"SELECT * FROM source WHERE trade_date = '{execution_date}'"
```

**Interview answer:** "All my pipelines are designed to be idempotent. I use upsert patterns with ON CONFLICT clauses, and I partition work by the Airflow execution date so re-runs process the exact same date range."

---

## Error Handling

### Retries
```python
PythonOperator(
    task_id="load_data",
    python_callable=load_func,
    retries=3,
    retry_delay=timedelta(minutes=5),
    retry_exponential_backoff=True,
    max_retry_delay=timedelta(minutes=30),
)
```

### Callbacks
```python
def failure_callback(context):
    task_id = context["task_instance"].task_id
    dag_id = context["dag"].dag_id
    execution_date = context["ds"]
    send_slack_alert(f"FAILED: {dag_id}.{task_id} for {execution_date}")

PythonOperator(
    task_id="critical_task",
    python_callable=critical_func,
    on_failure_callback=failure_callback,
    on_success_callback=success_callback,
)
```

### SLAs (Service Level Agreements)
```python
PythonOperator(
    task_id="must_finish_by_8am",
    python_callable=transform_func,
    sla=timedelta(hours=2),  # alert if task hasn't finished within 2 hours of DAG start
)
```

### Trigger Rules

| Rule              | When task runs                                  |
|-------------------|-------------------------------------------------|
| `all_success`     | Default. All upstream tasks succeeded           |
| `all_failed`      | All upstream tasks failed                       |
| `all_done`        | All upstream tasks completed (any state)        |
| `one_success`     | At least one upstream succeeded                 |
| `one_failed`      | At least one upstream failed                    |
| `none_failed`     | No upstream task failed (success or skipped)    |

---

## Connections and Hooks

Airflow manages connections to external systems through the UI or environment variables.

```python
from airflow.hooks.postgres_hook import PostgresHook

def load_to_postgres(**context):
    hook = PostgresHook(postgres_conn_id="warehouse_conn")
    hook.run("INSERT INTO target SELECT * FROM staging")

    # Or get a connection object
    conn = hook.get_conn()
    cursor = conn.cursor()
    cursor.execute("SELECT COUNT(*) FROM target")
```

---

## Templating (Jinja)

Airflow uses Jinja templating to inject runtime variables into tasks.

```python
BashOperator(
    task_id="run_query",
    bash_command="python etl.py --date {{ ds }} --env {{ var.value.environment }}",
)

# Common template variables:
# {{ ds }}                  — execution date as YYYY-MM-DD
# {{ ds_nodash }}           — execution date as YYYYMMDD
# {{ execution_date }}      — full datetime object
# {{ prev_ds }}             — previous execution date
# {{ next_ds }}             — next execution date
# {{ dag.dag_id }}          — DAG name
# {{ task.task_id }}        — task name
# {{ var.value.my_var }}    — Airflow variable
```

---

## DAG Design Best Practices

1. **Keep DAGs simple.** One DAG per logical pipeline. Don't cram everything into one mega-DAG.

2. **Use meaningful task IDs.** `extract_trades` not `task_1`.

3. **No heavy computation in the DAG file itself.** DAG files are parsed frequently. Keep them lightweight — put logic in separate Python modules.

4. **Set `catchup=False` for daily pipelines** unless you specifically need to backfill.

5. **Use pools to limit concurrency** for resource-constrained systems (database connections, API rate limits).
```python
PythonOperator(
    task_id="call_api",
    python_callable=fetch_from_api,
    pool="api_rate_limited",  # only N tasks from this pool run simultaneously
)
```

6. **Use TaskGroups for organization** (Airflow 2.x):
```python
from airflow.utils.task_group import TaskGroup

with TaskGroup("validation") as validate:
    check_schema = PythonOperator(...)
    check_counts = PythonOperator(...)
    check_freshness = PythonOperator(...)

extract >> validate >> transform
```

7. **Externalize configuration.** Use Airflow Variables or environment variables for connection strings, thresholds, file paths.

---

## Airflow 2.x Features Worth Mentioning

- **TaskFlow API**: Decorator-based DAG definition (cleaner syntax)
```python
from airflow.decorators import dag, task

@dag(schedule_interval="@daily", start_date=datetime(2025, 1, 1))
def portfolio_pipeline():

    @task
    def extract():
        return {"count": 1000}

    @task
    def transform(data: dict):
        return data["count"] * 2

    @task
    def load(count: int):
        print(f"Loading {count} records")

    data = extract()
    transformed = transform(data)
    load(transformed)

portfolio_pipeline()
```

- **Dynamic Task Mapping**: Generate tasks dynamically at runtime
- **Deferrable Operators**: Free up worker slots while waiting (replaces sensors in some cases)
- **Dataset-aware scheduling**: Trigger DAGs based on dataset updates, not just time

---

## Common Interview Questions About Airflow

1. **"What is the difference between `schedule_interval` and `execution_date`?"**
   - `schedule_interval` is how often the DAG runs. `execution_date` is the logical date the run is processing (usually the start of the interval, not when it actually runs).

2. **"How do you handle late-arriving data?"**
   - Use sensors to wait for data. Set appropriate timeouts. Design pipelines to be re-runnable. Consider separate "catch-up" DAGs for late data.

3. **"What happens if an Airflow task fails at 2 AM?"**
   - Retries kick in (if configured). On final failure, the failure callback fires (Slack/email alert). The task is marked as failed. On-call engineer investigates and manually re-triggers once fixed.

4. **"How do you test Airflow DAGs?"**
   - Unit test the Python functions independently. DAG validation tests (check for cycles, missing connections). Integration tests with test data. Use `dag.test()` in Airflow 2.x.

5. **"How do you backfill historical data?"**
   - Set `catchup=True` and adjust `start_date`. Or use the CLI: `airflow dags backfill -s 2025-01-01 -e 2025-03-01 my_dag`. Ensure idempotency before backfilling.
