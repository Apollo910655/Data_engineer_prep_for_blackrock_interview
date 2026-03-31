# Day 3 — Python Concepts Cheat Sheet

This covers the Python patterns most likely to appear in a data engineering live coding session. Focus on writing clean, readable code with type hints and proper error handling.

---

## Collections Module

The `collections` module has several data structures that make data engineering code cleaner and faster.

### defaultdict

```python
from collections import defaultdict

# Instead of checking if key exists, defaultdict auto-initializes
word_count: dict[str, int] = defaultdict(int)
for word in ["apple", "banana", "apple", "cherry", "banana", "apple"]:
    word_count[word] += 1
# {'apple': 3, 'banana': 2, 'cherry': 1}

# Group items by key
records = [
    {"ticker": "AAPL", "price": 175.0},
    {"ticker": "MSFT", "price": 410.0},
    {"ticker": "AAPL", "price": 178.0},
]
by_ticker: dict[str, list] = defaultdict(list)
for rec in records:
    by_ticker[rec["ticker"]].append(rec["price"])
# {'AAPL': [175.0, 178.0], 'MSFT': [410.0]}
```

### Counter

```python
from collections import Counter

# Count occurrences
data = ["error", "warning", "error", "info", "error", "warning"]
counts = Counter(data)
# Counter({'error': 3, 'warning': 2, 'info': 1})

counts.most_common(2)  # [('error', 3), ('warning', 2)]
```

### deque

```python
from collections import deque

# Efficient append/pop from both ends — great for sliding windows
buffer: deque[float] = deque(maxlen=5)
for price in [100, 101, 102, 103, 104, 105, 106]:
    buffer.append(price)
    if len(buffer) == 5:
        moving_avg = sum(buffer) / len(buffer)
```

### namedtuple

```python
from collections import namedtuple

Trade = namedtuple("Trade", ["ticker", "price", "shares", "side"])
t = Trade(ticker="AAPL", price=175.50, shares=100, side="BUY")
print(t.ticker, t.price * t.shares)  # AAPL 17550.0
```

---

## Comprehensions

```python
# List comprehension
prices = [175.0, 178.5, 180.2, 172.0, 185.0]
above_avg = [p for p in prices if p > sum(prices) / len(prices)]

# Dict comprehension
raw = {"AAPL": "175.50", "MSFT": "410.25", "GOOGL": "166.80"}
parsed = {ticker: float(price) for ticker, price in raw.items()}

# Set comprehension
tickers = {trade["ticker"] for trade in trades}

# Nested comprehension (flatten)
nested = [[1, 2, 3], [4, 5], [6, 7, 8, 9]]
flat = [x for sublist in nested for x in sublist]

# Dict comprehension with condition
high_value = {k: v for k, v in portfolio.items() if v > 10000}
```

---

## Working with JSON / Nested Data

This is core to data engineering — you did this heavily in your Space Weather project.

```python
import json
from typing import Any

# Parse JSON string
raw_json = '{"ticker": "AAPL", "data": {"price": 175.5, "volume": 52000000}}'
data: dict = json.loads(raw_json)

# Safe nested access (no KeyError)
price = data.get("data", {}).get("price")  # 175.5
missing = data.get("data", {}).get("missing_key")  # None (not KeyError)

# Flatten nested JSON
def flatten_dict(d: dict, parent_key: str = "", sep: str = ".") -> dict:
    items: list[tuple[str, Any]] = []
    for k, v in d.items():
        new_key = f"{parent_key}{sep}{k}" if parent_key else k
        if isinstance(v, dict):
            items.extend(flatten_dict(v, new_key, sep).items())
        else:
            items.append((new_key, v))
    return dict(items)

flat = flatten_dict({"a": 1, "b": {"c": 2, "d": {"e": 3}}})
# {'a': 1, 'b.c': 2, 'b.d.e': 3}

# Read/write JSON files
with open("data.json", "r") as f:
    data = json.load(f)

with open("output.json", "w") as f:
    json.dump(data, f, indent=2, default=str)  # default=str handles dates
```

---

## Error Handling Patterns

```python
import logging
from typing import Optional

logger = logging.getLogger(__name__)

# Specific exceptions, not bare except
def fetch_data(url: str) -> Optional[dict]:
    try:
        response = requests.get(url, timeout=30)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.Timeout:
        logger.error("Request timed out for %s", url)
        return None
    except requests.exceptions.HTTPError as e:
        logger.error("HTTP error %s for %s", e.response.status_code, url)
        return None
    except json.JSONDecodeError:
        logger.error("Invalid JSON response from %s", url)
        return None

# Retry pattern
import time

def fetch_with_retry(url: str, max_retries: int = 3, backoff: float = 1.0) -> Optional[dict]:
    for attempt in range(max_retries):
        try:
            response = requests.get(url, timeout=30)
            response.raise_for_status()
            return response.json()
        except (requests.exceptions.RequestException, json.JSONDecodeError) as e:
            logger.warning("Attempt %d/%d failed: %s", attempt + 1, max_retries, e)
            if attempt < max_retries - 1:
                time.sleep(backoff * (2 ** attempt))  # exponential backoff
    return None

# Context manager for resource cleanup
from contextlib import contextmanager

@contextmanager
def db_connection(conn_string: str):
    conn = psycopg2.connect(conn_string)
    try:
        yield conn
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()
```

---

## Type Hints

Modern Python uses type hints extensively. Write them in interviews to show code quality awareness.

```python
from typing import Optional

def calculate_moving_average(prices: list[float], window: int) -> list[Optional[float]]:
    result: list[Optional[float]] = []
    for i in range(len(prices)):
        if i < window - 1:
            result.append(None)
        else:
            window_slice = prices[i - window + 1 : i + 1]
            result.append(sum(window_slice) / window)
    return result

def parse_trade(raw: dict[str, str]) -> dict[str, float | str]:
    return {
        "ticker": raw["ticker"],
        "price": float(raw["price"]),
        "shares": float(raw["shares"]),
    }
```

---

## File I/O and CSV

```python
import csv
from pathlib import Path

# Read CSV with csv module
def read_csv(filepath: str) -> list[dict]:
    with open(filepath, "r") as f:
        reader = csv.DictReader(f)
        return list(reader)

# Write CSV
def write_csv(filepath: str, data: list[dict], fieldnames: list[str]) -> None:
    with open(filepath, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(data)

# Using pathlib (modern way)
data_dir = Path("data")
for csv_file in data_dir.glob("*.csv"):
    print(csv_file.name, csv_file.stat().st_size)
```

---

## Datetime Operations

```python
from datetime import datetime, date, timedelta

# Parsing
dt = datetime.strptime("2025-03-26 14:30:00", "%Y-%m-%d %H:%M:%S")
d = date.fromisoformat("2025-03-26")

# Formatting
formatted = dt.strftime("%B %d, %Y")  # "March 26, 2025"

# Arithmetic
yesterday = date.today() - timedelta(days=1)
week_ago = date.today() - timedelta(weeks=1)

# Generate date range
def date_range(start: date, end: date) -> list[date]:
    days = (end - start).days
    return [start + timedelta(days=i) for i in range(days + 1)]

# Business days only (skip weekends)
def business_days(start: date, end: date) -> list[date]:
    return [d for d in date_range(start, end) if d.weekday() < 5]
```

---

## Pandas Essentials

If pandas is available in the interview, these operations are the most common.

```python
import pandas as pd

# Read data
df = pd.read_csv("trades.csv")
df = pd.read_json("data.json")

# Basic operations
df.info()            # dtypes, non-null counts
df.describe()        # summary statistics
df.head(10)          # first 10 rows
df.shape             # (rows, cols)
df.columns.tolist()  # column names

# Filtering
high_volume = df[df["volume"] > 50_000_000]
aapl = df[df["ticker"] == "AAPL"]
recent = df[df["trade_date"] >= "2025-03-10"]

# GroupBy
daily_volume = df.groupby("ticker")["volume"].sum()
summary = df.groupby("ticker").agg(
    avg_price=("close_price", "mean"),
    total_volume=("volume", "sum"),
    num_days=("trade_date", "count"),
)

# Merge (like SQL JOIN)
enriched = pd.merge(trades, prices, on=["ticker", "trade_date"], how="left")

# Pivot table
pivot = df.pivot_table(
    values="amount",
    index="client_id",
    columns="ticker",
    aggfunc="sum",
    fill_value=0,
)

# Handle nulls
df["price"].fillna(0)
df["price"].fillna(method="ffill")  # forward fill
df.dropna(subset=["ticker", "price"])

# Apply custom function
df["daily_return"] = df.groupby("ticker")["close_price"].pct_change()

# Window functions in pandas
df["moving_avg_5"] = (
    df.groupby("ticker")["close_price"]
    .transform(lambda x: x.rolling(5).mean())
)

# Sort and reset index
df = df.sort_values(["ticker", "trade_date"]).reset_index(drop=True)
```

---

## Generators and Iterators

Useful for processing large files without loading everything into memory.

```python
from typing import Iterator

def read_large_file(filepath: str, chunk_size: int = 1000) -> Iterator[list[str]]:
    """Yield chunks of lines from a large file."""
    with open(filepath, "r") as f:
        chunk: list[str] = []
        for line in f:
            chunk.append(line.strip())
            if len(chunk) >= chunk_size:
                yield chunk
                chunk = []
        if chunk:
            yield chunk

# Process without loading entire file into memory
for chunk in read_large_file("huge_data.csv"):
    process_batch(chunk)
```

---

## Decorators (Common in Pipeline Code)

```python
import functools
import time
import logging

logger = logging.getLogger(__name__)

def timer(func):
    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        start = time.perf_counter()
        result = func(*args, **kwargs)
        elapsed = time.perf_counter() - start
        logger.info("%s took %.2f seconds", func.__name__, elapsed)
        return result
    return wrapper

def retry(max_attempts: int = 3, backoff: float = 1.0):
    def decorator(func):
        @functools.wraps(func)
        def wrapper(*args, **kwargs):
            for attempt in range(max_attempts):
                try:
                    return func(*args, **kwargs)
                except Exception as e:
                    if attempt == max_attempts - 1:
                        raise
                    time.sleep(backoff * (2 ** attempt))
        return wrapper
    return decorator

@timer
@retry(max_attempts=3)
def fetch_data(url: str) -> dict:
    ...
```

---

## External Practice Links

- [LeetCode Python Problems](https://leetcode.com/problemset/?topicSlugs=hash-table,string,array&difficulty=EASY,MEDIUM) — Filter Easy-Medium, focus on arrays/hash-tables/strings
- [HackerRank Python](https://www.hackerrank.com/domains/python) — Good warm-up exercises
- [DataLemur Python Problems](https://datalemur.com/questions?category=python) — Data-engineering focused
- [Real Python Tutorials](https://realpython.com/) — Deep dives on any concept
