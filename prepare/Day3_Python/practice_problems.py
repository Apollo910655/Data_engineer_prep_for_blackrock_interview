"""
Day 3: Python Practice Problems for Data Engineering Interviews
================================================================
10 problems focused on data transformation, JSON parsing, validation,
and patterns you'd encounter at BlackRock.

Each problem has:
  - A function stub with docstring explaining the problem
  - Type hints
  - Assert-based test cases at the bottom

TRY TO SOLVE EACH FUNCTION BEFORE LOOKING AT THE SOLUTION BELOW IT.

External practice:
  - LeetCode (Easy-Medium, Hash Table / String / Array):
    https://leetcode.com/problemset/?topicSlugs=hash-table,string,array&difficulty=EASY,MEDIUM
  - DataLemur Python: https://datalemur.com/questions?category=python
  - HackerRank Python: https://www.hackerrank.com/domains/python
"""

from datetime import date, datetime, timedelta
from typing import Any, Optional


# ============================================================================
# PROBLEM 1: Flatten Nested JSON
# ============================================================================
# Similar to real API responses you'd parse in ETL pipelines.
# LeetCode similar: https://leetcode.com/problems/flatten-nested-list-iterator/
# ============================================================================

def flatten_json(nested: dict, parent_key: str = "", sep: str = ".") -> dict[str, Any]:
    """
    Flatten a nested dictionary into a single-level dict with dot-separated keys.

    Example:
        {"a": 1, "b": {"c": 2, "d": {"e": 3}}}
        becomes
        {"a": 1, "b.c": 2, "b.d.e": 3}

    Lists should be left as-is (don't flatten into them).
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _flatten_json_solution(nested: dict, parent_key: str = "", sep: str = ".") -> dict[str, Any]:
    items: list[tuple[str, Any]] = []
    for k, v in nested.items():
        new_key = f"{parent_key}{sep}{k}" if parent_key else k
        if isinstance(v, dict):
            items.extend(_flatten_json_solution(v, new_key, sep).items())
        else:
            items.append((new_key, v))
    return dict(items)


# ============================================================================
# PROBLEM 2: Deduplicate Records by Key
# ============================================================================
# Core data engineering task: dedup incoming records keeping the latest.
# ============================================================================

def deduplicate_records(
    records: list[dict], key: str, sort_by: str, keep: str = "last"
) -> list[dict]:
    """
    Deduplicate a list of dicts based on a key field.

    Args:
        records: List of dicts
        key: Field name to deduplicate on
        sort_by: Field name to sort by before dedup
        keep: "first" or "last" — which record to keep per key

    Returns:
        Deduplicated list, maintaining original sort order.

    Example:
        records = [
            {"id": 1, "ticker": "AAPL", "price": 175.0, "ts": "2025-01-01T10:00"},
            {"id": 2, "ticker": "AAPL", "price": 178.0, "ts": "2025-01-01T14:00"},
            {"id": 3, "ticker": "MSFT", "price": 410.0, "ts": "2025-01-01T09:00"},
        ]
        deduplicate_records(records, key="ticker", sort_by="ts", keep="last")
        # Returns records with id=2 (AAPL latest) and id=3 (MSFT only one)
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _deduplicate_records_solution(
    records: list[dict], key: str, sort_by: str, keep: str = "last"
) -> list[dict]:
    sorted_records = sorted(records, key=lambda r: r[sort_by])
    seen: dict[str, dict] = {}
    for record in sorted_records:
        k = record[key]
        if keep == "last" or k not in seen:
            seen[k] = record
    return list(seen.values())


# ============================================================================
# PROBLEM 3: Validate Data Records
# ============================================================================
# Data quality is critical at BlackRock. Write a validator.
# ============================================================================

def validate_trades(trades: list[dict]) -> tuple[list[dict], list[dict]]:
    """
    Validate a list of trade records. A valid trade must have:
      - "ticker": non-empty string
      - "price": positive number (int or float)
      - "shares": positive integer
      - "side": either "BUY" or "SELL"
      - "trade_date": valid date string in YYYY-MM-DD format

    Returns:
        Tuple of (valid_trades, invalid_trades)
        Invalid trades should have an added "errors" key with a list of error messages.
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _validate_trades_solution(trades: list[dict]) -> tuple[list[dict], list[dict]]:
    valid: list[dict] = []
    invalid: list[dict] = []

    for trade in trades:
        errors: list[str] = []

        if not isinstance(trade.get("ticker"), str) or not trade["ticker"].strip():
            errors.append("ticker must be a non-empty string")

        price = trade.get("price")
        if not isinstance(price, (int, float)) or price <= 0:
            errors.append("price must be a positive number")

        shares = trade.get("shares")
        if not isinstance(shares, int) or shares <= 0:
            errors.append("shares must be a positive integer")

        if trade.get("side") not in ("BUY", "SELL"):
            errors.append("side must be BUY or SELL")

        trade_date = trade.get("trade_date")
        if isinstance(trade_date, str):
            try:
                datetime.strptime(trade_date, "%Y-%m-%d")
            except ValueError:
                errors.append("trade_date must be YYYY-MM-DD format")
        else:
            errors.append("trade_date must be a string in YYYY-MM-DD format")

        if errors:
            invalid.append({**trade, "errors": errors})
        else:
            valid.append(trade)

    return valid, invalid


# ============================================================================
# PROBLEM 4: Group and Aggregate
# ============================================================================
# Equivalent of SQL GROUP BY in Python — common interview pattern.
# ============================================================================

def aggregate_by_group(
    records: list[dict], group_key: str, agg_key: str
) -> dict[str, dict[str, float]]:
    """
    Group records by group_key and compute aggregations on agg_key.

    Returns dict mapping each group value to:
        {"count": N, "sum": X, "avg": Y, "min": Z, "max": W}

    Example:
        records = [
            {"dept": "Eng", "salary": 100000},
            {"dept": "Eng", "salary": 120000},
            {"dept": "Sales", "salary": 80000},
        ]
        aggregate_by_group(records, "dept", "salary")
        # {"Eng": {"count": 2, "sum": 220000, "avg": 110000, "min": 100000, "max": 120000},
        #  "Sales": {"count": 1, "sum": 80000, "avg": 80000, "min": 80000, "max": 80000}}
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _aggregate_by_group_solution(
    records: list[dict], group_key: str, agg_key: str
) -> dict[str, dict[str, float]]:
    from collections import defaultdict

    groups: dict[str, list[float]] = defaultdict(list)
    for rec in records:
        groups[rec[group_key]].append(rec[agg_key])

    result: dict[str, dict[str, float]] = {}
    for key, values in groups.items():
        result[key] = {
            "count": len(values),
            "sum": sum(values),
            "avg": sum(values) / len(values),
            "min": min(values),
            "max": max(values),
        }
    return result


# ============================================================================
# PROBLEM 5: Parse and Transform API Response
# ============================================================================
# Directly relevant to your Space Weather project and any API-based ETL.
# ============================================================================

def parse_api_response(response: dict) -> list[dict]:
    """
    Parse a nested API response into flat records.

    Input format:
    {
        "status": "ok",
        "data": {
            "results": [
                {
                    "id": "T001",
                    "attributes": {"ticker": "AAPL", "exchange": "NASDAQ"},
                    "metrics": {"price": 175.5, "volume": 52000000},
                    "timestamp": "2025-03-26T14:30:00Z"
                },
                ...
            ],
            "metadata": {"page": 1, "total": 100}
        }
    }

    Output format: list of flat dicts
    [
        {
            "id": "T001",
            "ticker": "AAPL",
            "exchange": "NASDAQ",
            "price": 175.5,
            "volume": 52000000,
            "timestamp": "2025-03-26T14:30:00Z",
            "page": 1
        },
        ...
    ]
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _parse_api_response_solution(response: dict) -> list[dict]:
    if response.get("status") != "ok":
        return []

    data = response.get("data", {})
    results = data.get("results", [])
    metadata = data.get("metadata", {})

    parsed: list[dict] = []
    for item in results:
        flat: dict[str, Any] = {"id": item.get("id")}

        for k, v in item.get("attributes", {}).items():
            flat[k] = v
        for k, v in item.get("metrics", {}).items():
            flat[k] = v

        flat["timestamp"] = item.get("timestamp")
        flat["page"] = metadata.get("page")
        parsed.append(flat)

    return parsed


# ============================================================================
# PROBLEM 6: Compute Daily Returns
# ============================================================================
# Core financial calculation. They might ask you to do this live.
# ============================================================================

def compute_daily_returns(
    prices: list[dict],
) -> list[dict]:
    """
    Given a list of {"date": "YYYY-MM-DD", "ticker": "X", "close": float},
    sorted by ticker then date, compute the daily return for each record.

    Daily return = (today_close - yesterday_close) / yesterday_close
    The first record for each ticker should have return = None.

    Returns the same list with an added "daily_return" key (rounded to 6 decimals).
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _compute_daily_returns_solution(prices: list[dict]) -> list[dict]:
    result: list[dict] = []
    prev_close: dict[str, float] = {}

    for record in prices:
        ticker = record["ticker"]
        close = record["close"]
        ret: Optional[float] = None

        if ticker in prev_close:
            ret = round((close - prev_close[ticker]) / prev_close[ticker], 6)

        prev_close[ticker] = close
        result.append({**record, "daily_return": ret})

    return result


# ============================================================================
# PROBLEM 7: Find Missing Dates
# ============================================================================
# Data completeness checks — very relevant to pipeline monitoring.
# ============================================================================

def find_missing_dates(
    records: list[dict], date_key: str, start: str, end: str
) -> list[str]:
    """
    Given a list of records with a date field, find all business days (Mon-Fri)
    between start and end (inclusive) that are missing from the records.

    Args:
        records: list of dicts containing a date field
        date_key: the key name for the date field (value is "YYYY-MM-DD" string)
        start: start date "YYYY-MM-DD"
        end: end date "YYYY-MM-DD"

    Returns:
        Sorted list of missing business day date strings.
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _find_missing_dates_solution(
    records: list[dict], date_key: str, start: str, end: str
) -> list[str]:
    existing = {rec[date_key] for rec in records}
    start_date = date.fromisoformat(start)
    end_date = date.fromisoformat(end)

    missing: list[str] = []
    current = start_date
    while current <= end_date:
        if current.weekday() < 5:  # Mon=0 ... Fri=4
            date_str = current.isoformat()
            if date_str not in existing:
                missing.append(date_str)
        current += timedelta(days=1)

    return missing


# ============================================================================
# PROBLEM 8: Merge Two Sorted Lists
# ============================================================================
# Classic algorithm question, but practical for merging sorted data feeds.
# LeetCode: https://leetcode.com/problems/merge-two-sorted-lists/
# ============================================================================

def merge_sorted(list1: list[dict], list2: list[dict], sort_key: str) -> list[dict]:
    """
    Merge two lists of dicts, each already sorted by sort_key, into a single
    sorted list. Do this in O(n+m) time, not by concatenating and re-sorting.
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _merge_sorted_solution(list1: list[dict], list2: list[dict], sort_key: str) -> list[dict]:
    result: list[dict] = []
    i, j = 0, 0
    while i < len(list1) and j < len(list2):
        if list1[i][sort_key] <= list2[j][sort_key]:
            result.append(list1[i])
            i += 1
        else:
            result.append(list2[j])
            j += 1
    result.extend(list1[i:])
    result.extend(list2[j:])
    return result


# ============================================================================
# PROBLEM 9: Batch Records into Chunks
# ============================================================================
# Common in ETL: you can't INSERT 1M rows at once, you batch them.
# ============================================================================

def batch_records(records: list[Any], batch_size: int) -> list[list[Any]]:
    """
    Split a list of records into batches of at most batch_size.
    The last batch may be smaller.

    Example:
        batch_records([1,2,3,4,5], 2) -> [[1,2], [3,4], [5]]
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _batch_records_solution(records: list[Any], batch_size: int) -> list[list[Any]]:
    return [records[i : i + batch_size] for i in range(0, len(records), batch_size)]


# ============================================================================
# PROBLEM 10: Schema Inference from Records
# ============================================================================
# Useful for data catalog / data discovery work (like your DoD catalog).
# ============================================================================

def infer_schema(records: list[dict]) -> dict[str, dict[str, Any]]:
    """
    Given a list of dicts (all with the same keys), infer the schema.

    For each field, return:
        - "type": the Python type name (str, int, float, bool, NoneType, mixed)
        - "nullable": True if any record has None for this field
        - "unique_count": number of distinct non-None values
        - "sample_values": up to 3 sample non-None values

    If a field has multiple types (excluding None), type should be "mixed".
    """
    # ---- YOUR SOLUTION HERE ----
    pass


# SOLUTION:
def _infer_schema_solution(records: list[dict]) -> dict[str, dict[str, Any]]:
    if not records:
        return {}

    all_keys = records[0].keys()
    schema: dict[str, dict[str, Any]] = {}

    for key in all_keys:
        values = [r.get(key) for r in records]
        non_none = [v for v in values if v is not None]
        types = {type(v).__name__ for v in non_none}

        if len(types) == 0:
            inferred_type = "NoneType"
        elif len(types) == 1:
            inferred_type = types.pop()
        else:
            inferred_type = "mixed"

        unique_non_none = list(set(non_none))

        schema[key] = {
            "type": inferred_type,
            "nullable": any(v is None for v in values),
            "unique_count": len(unique_non_none),
            "sample_values": unique_non_none[:3],
        }

    return schema


# ============================================================================
# TEST CASES
# ============================================================================
# Run this file: python practice_problems.py
# All asserts should pass if you implement the solutions correctly.
# Replace function calls with your own implementations once you solve them.
# ============================================================================

if __name__ == "__main__":

    # --- Test Problem 1: Flatten JSON ---
    assert _flatten_json_solution({"a": 1, "b": {"c": 2, "d": {"e": 3}}}) == {
        "a": 1, "b.c": 2, "b.d.e": 3
    }
    assert _flatten_json_solution({"x": [1, 2, 3]}) == {"x": [1, 2, 3]}
    assert _flatten_json_solution({}) == {}
    print("Problem 1 (Flatten JSON): PASSED")

    # --- Test Problem 2: Deduplicate Records ---
    dedup_input = [
        {"id": 1, "ticker": "AAPL", "price": 175.0, "ts": "2025-01-01T10:00"},
        {"id": 2, "ticker": "AAPL", "price": 178.0, "ts": "2025-01-01T14:00"},
        {"id": 3, "ticker": "MSFT", "price": 410.0, "ts": "2025-01-01T09:00"},
    ]
    result = _deduplicate_records_solution(dedup_input, "ticker", "ts", "last")
    tickers = {r["ticker"] for r in result}
    assert tickers == {"AAPL", "MSFT"}
    aapl = [r for r in result if r["ticker"] == "AAPL"][0]
    assert aapl["price"] == 178.0
    print("Problem 2 (Deduplicate Records): PASSED")

    # --- Test Problem 3: Validate Trades ---
    trades_input = [
        {"ticker": "AAPL", "price": 175.5, "shares": 100, "side": "BUY", "trade_date": "2025-03-26"},
        {"ticker": "", "price": -10, "shares": 0, "side": "HOLD", "trade_date": "bad-date"},
        {"ticker": "MSFT", "price": 410.0, "shares": 50, "side": "SELL", "trade_date": "2025-03-26"},
    ]
    valid, invalid = _validate_trades_solution(trades_input)
    assert len(valid) == 2
    assert len(invalid) == 1
    assert len(invalid[0]["errors"]) >= 3
    print("Problem 3 (Validate Trades): PASSED")

    # --- Test Problem 4: Group and Aggregate ---
    agg_input = [
        {"dept": "Eng", "salary": 100000},
        {"dept": "Eng", "salary": 120000},
        {"dept": "Sales", "salary": 80000},
    ]
    agg_result = _aggregate_by_group_solution(agg_input, "dept", "salary")
    assert agg_result["Eng"]["count"] == 2
    assert agg_result["Eng"]["avg"] == 110000
    assert agg_result["Sales"]["min"] == 80000
    print("Problem 4 (Group and Aggregate): PASSED")

    # --- Test Problem 5: Parse API Response ---
    api_input = {
        "status": "ok",
        "data": {
            "results": [
                {
                    "id": "T001",
                    "attributes": {"ticker": "AAPL", "exchange": "NASDAQ"},
                    "metrics": {"price": 175.5, "volume": 52000000},
                    "timestamp": "2025-03-26T14:30:00Z",
                },
            ],
            "metadata": {"page": 1, "total": 100},
        },
    }
    parsed = _parse_api_response_solution(api_input)
    assert len(parsed) == 1
    assert parsed[0]["ticker"] == "AAPL"
    assert parsed[0]["price"] == 175.5
    assert parsed[0]["page"] == 1
    assert _parse_api_response_solution({"status": "error"}) == []
    print("Problem 5 (Parse API Response): PASSED")

    # --- Test Problem 6: Daily Returns ---
    prices_input = [
        {"date": "2025-03-03", "ticker": "AAPL", "close": 100.0},
        {"date": "2025-03-04", "ticker": "AAPL", "close": 105.0},
        {"date": "2025-03-05", "ticker": "AAPL", "close": 102.0},
    ]
    returns = _compute_daily_returns_solution(prices_input)
    assert returns[0]["daily_return"] is None
    assert returns[1]["daily_return"] == 0.05
    assert round(returns[2]["daily_return"], 6) == round(-3 / 105, 6)
    print("Problem 6 (Daily Returns): PASSED")

    # --- Test Problem 7: Missing Dates ---
    date_records = [
        {"load_date": "2025-03-03"},
        {"load_date": "2025-03-04"},
        {"load_date": "2025-03-06"},
        {"load_date": "2025-03-07"},
    ]
    missing = _find_missing_dates_solution(date_records, "load_date", "2025-03-03", "2025-03-07")
    assert missing == ["2025-03-05"]
    print("Problem 7 (Missing Dates): PASSED")

    # --- Test Problem 8: Merge Sorted ---
    l1 = [{"ts": 1, "v": "a"}, {"ts": 3, "v": "c"}, {"ts": 5, "v": "e"}]
    l2 = [{"ts": 2, "v": "b"}, {"ts": 4, "v": "d"}]
    merged = _merge_sorted_solution(l1, l2, "ts")
    assert [r["ts"] for r in merged] == [1, 2, 3, 4, 5]
    print("Problem 8 (Merge Sorted): PASSED")

    # --- Test Problem 9: Batch Records ---
    assert _batch_records_solution([1, 2, 3, 4, 5], 2) == [[1, 2], [3, 4], [5]]
    assert _batch_records_solution([1, 2, 3], 5) == [[1, 2, 3]]
    assert _batch_records_solution([], 3) == []
    print("Problem 9 (Batch Records): PASSED")

    # --- Test Problem 10: Schema Inference ---
    schema_input = [
        {"name": "Alice", "age": 30, "score": 95.5, "active": True},
        {"name": "Bob", "age": 25, "score": None, "active": False},
        {"name": "Charlie", "age": 35, "score": 88.0, "active": True},
    ]
    schema = _infer_schema_solution(schema_input)
    assert schema["name"]["type"] == "str"
    assert schema["name"]["nullable"] is False
    assert schema["score"]["nullable"] is True
    assert schema["age"]["unique_count"] == 3
    print("Problem 10 (Schema Inference): PASSED")

    print("\n=== ALL TESTS PASSED ===")
