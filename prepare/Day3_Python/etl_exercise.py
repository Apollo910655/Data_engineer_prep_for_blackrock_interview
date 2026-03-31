"""
Day 3: Mini ETL Pipeline Exercise
===================================
Build a complete ETL pipeline from scratch.

Scenario: You receive daily JSON files containing stock trade data from multiple
exchanges. You need to extract, validate, transform, and load this data into
a clean CSV output.

This mimics what you'd do at BlackRock: ingest data from diverse sources,
ensure quality, transform it, and make it available for downstream consumers.

INSTRUCTIONS:
1. Fill in each TODO function
2. Run the file: python etl_exercise.py
3. It will create sample input, run your pipeline, and validate the output
4. Solutions are at the bottom of the file (commented out) — don't peek!
"""

import csv
import json
import logging
import os
from datetime import datetime
from typing import Any, Optional

logging.basicConfig(level=logging.INFO, format="%(asctime)s [%(levelname)s] %(message)s")
logger = logging.getLogger(__name__)

SAMPLE_DATA = {
    "exchange": "NASDAQ",
    "date": "2025-03-26",
    "trades": [
        {"id": "T001", "ticker": "AAPL", "price": 182.50, "shares": 100, "side": "BUY", "timestamp": "2025-03-26T09:30:15Z"},
        {"id": "T002", "ticker": "AAPL", "price": 183.00, "shares": 50, "side": "SELL", "timestamp": "2025-03-26T10:15:30Z"},
        {"id": "T003", "ticker": "MSFT", "price": 425.00, "shares": 200, "side": "BUY", "timestamp": "2025-03-26T09:31:00Z"},
        {"id": "T004", "ticker": "MSFT", "price": -10.00, "shares": 100, "side": "SELL", "timestamp": "2025-03-26T11:00:00Z"},
        {"id": "T005", "ticker": "", "price": 170.00, "shares": 50, "side": "BUY", "timestamp": "2025-03-26T12:00:00Z"},
        {"id": "T006", "ticker": "GOOGL", "price": 174.50, "shares": 300, "side": "BUY", "timestamp": "2025-03-26T09:45:00Z"},
        {"id": "T007", "ticker": "GOOGL", "price": 175.00, "shares": 150, "side": "SELL", "timestamp": "2025-03-26T14:30:00Z"},
        {"id": "T008", "ticker": "AAPL", "price": 183.50, "shares": 75, "side": "BUY", "timestamp": "2025-03-26T15:00:00Z"},
        {"id": "T001", "ticker": "AAPL", "price": 182.50, "shares": 100, "side": "BUY", "timestamp": "2025-03-26T09:30:15Z"},
        {"id": "T009", "ticker": "MSFT", "price": 426.00, "shares": 0, "side": "BUY", "timestamp": "2025-03-26T13:00:00Z"},
    ],
}


# ============================================================================
# STEP 1: EXTRACT — Read the JSON data
# ============================================================================

def extract(filepath: str) -> Optional[dict]:
    """
    TODO: Read a JSON file and return its contents as a dict.
    - Return None if the file doesn't exist or JSON is invalid.
    - Log appropriate error messages.
    """
    pass


# ============================================================================
# STEP 2: VALIDATE — Check data quality
# ============================================================================

def validate_trade(trade: dict) -> tuple[bool, list[str]]:
    """
    TODO: Validate a single trade record. Return (is_valid, list_of_errors).

    Rules:
    - "id" must be a non-empty string
    - "ticker" must be a non-empty string
    - "price" must be a positive number
    - "shares" must be a positive integer
    - "side" must be "BUY" or "SELL"
    - "timestamp" must be a valid ISO format datetime string
    """
    pass


# ============================================================================
# STEP 3: TRANSFORM — Clean and enrich the data
# ============================================================================

def transform(raw_data: dict) -> list[dict]:
    """
    TODO: Transform raw extracted data into clean, flat records.

    Steps:
    1. Extract the list of trades from raw_data
    2. Validate each trade using validate_trade()
    3. Skip invalid trades (log them)
    4. Deduplicate by trade "id" (keep first occurrence)
    5. For each valid, unique trade, create a flat output record:
       {
           "trade_id": str,
           "ticker": str (UPPERCASE),
           "price": float,
           "shares": int,
           "side": str,
           "trade_value": float (price * shares),
           "timestamp": str (original ISO format),
           "trade_hour": int (extracted from timestamp),
           "exchange": str (from raw_data top level),
           "trade_date": str (from raw_data top level),
       }
    6. Sort the output by timestamp ascending

    Return the list of transformed records.
    """
    pass


# ============================================================================
# STEP 4: LOAD — Write to CSV
# ============================================================================

def load(records: list[dict], output_path: str) -> int:
    """
    TODO: Write the list of records to a CSV file.

    - Use the keys of the first record as column headers
    - Return the number of rows written (not counting header)
    - Log the output file path and row count
    """
    pass


# ============================================================================
# ORCHESTRATOR — Run the full pipeline
# ============================================================================

def run_pipeline(input_path: str, output_path: str) -> dict[str, Any]:
    """
    TODO: Orchestrate the full ETL pipeline.

    1. Extract data from input_path
    2. If extraction fails, return {"status": "failed", "stage": "extract"}
    3. Transform the data
    4. If no valid records, return {"status": "failed", "stage": "transform", "reason": "no valid records"}
    5. Load to output_path
    6. Return {"status": "success", "records_loaded": N}
    """
    pass


# ============================================================================
# MAIN — Creates sample data and runs the pipeline
# ============================================================================

if __name__ == "__main__":
    input_file = "sample_trades.json"
    output_file = "clean_trades.csv"

    logger.info("Creating sample input file...")
    with open(input_file, "w") as f:
        json.dump(SAMPLE_DATA, f, indent=2)

    logger.info("Running ETL pipeline...")
    result = run_pipeline(input_file, output_file)
    logger.info("Pipeline result: %s", result)

    if result and result.get("status") == "success":
        logger.info("Verifying output...")
        with open(output_file, "r") as f:
            reader = csv.DictReader(f)
            rows = list(reader)
            logger.info("Output has %d rows", len(rows))
            for row in rows:
                logger.info("  %s | %s | %s shares @ $%s = $%s",
                            row["trade_id"], row["ticker"], row["shares"],
                            row["price"], row["trade_value"])

        expected_valid = 6  # T001, T002, T003, T006, T007, T008 (T004 bad price, T005 bad ticker, T009 bad shares, T001 dup)
        assert len(rows) == expected_valid, f"Expected {expected_valid} rows, got {len(rows)}"
        logger.info("VALIDATION PASSED: correct number of output records")
    else:
        logger.error("Pipeline failed: %s", result)

    # Cleanup
    for f in [input_file, output_file]:
        if os.path.exists(f):
            os.remove(f)


# ============================================================================
# ============================================================================
#
#  SOLUTIONS BELOW — TRY TO SOLVE IT YOURSELF FIRST!
#
# ============================================================================
# ============================================================================

"""
# --- SOLUTION: extract ---
def extract(filepath: str) -> Optional[dict]:
    if not os.path.exists(filepath):
        logger.error("File not found: %s", filepath)
        return None
    try:
        with open(filepath, "r") as f:
            data = json.load(f)
        logger.info("Extracted data from %s", filepath)
        return data
    except json.JSONDecodeError as e:
        logger.error("Invalid JSON in %s: %s", filepath, e)
        return None


# --- SOLUTION: validate_trade ---
def validate_trade(trade: dict) -> tuple[bool, list[str]]:
    errors: list[str] = []

    if not isinstance(trade.get("id"), str) or not trade["id"].strip():
        errors.append("id must be a non-empty string")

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

    ts = trade.get("timestamp")
    if isinstance(ts, str):
        try:
            datetime.fromisoformat(ts.replace("Z", "+00:00"))
        except ValueError:
            errors.append("timestamp must be valid ISO format")
    else:
        errors.append("timestamp must be a string")

    return (len(errors) == 0, errors)


# --- SOLUTION: transform ---
def transform(raw_data: dict) -> list[dict]:
    trades = raw_data.get("trades", [])
    exchange = raw_data.get("exchange", "UNKNOWN")
    trade_date = raw_data.get("date", "UNKNOWN")

    valid_records: list[dict] = []
    seen_ids: set[str] = set()
    invalid_count = 0
    dup_count = 0

    for trade in trades:
        is_valid, errors = validate_trade(trade)
        if not is_valid:
            invalid_count += 1
            logger.warning("Invalid trade %s: %s", trade.get("id", "???"), errors)
            continue

        trade_id = trade["id"]
        if trade_id in seen_ids:
            dup_count += 1
            logger.info("Duplicate trade skipped: %s", trade_id)
            continue
        seen_ids.add(trade_id)

        ts = trade["timestamp"]
        hour = datetime.fromisoformat(ts.replace("Z", "+00:00")).hour

        valid_records.append({
            "trade_id": trade_id,
            "ticker": trade["ticker"].upper(),
            "price": float(trade["price"]),
            "shares": int(trade["shares"]),
            "side": trade["side"],
            "trade_value": round(float(trade["price"]) * int(trade["shares"]), 2),
            "timestamp": ts,
            "trade_hour": hour,
            "exchange": exchange,
            "trade_date": trade_date,
        })

    valid_records.sort(key=lambda r: r["timestamp"])
    logger.info(
        "Transform complete: %d valid, %d invalid, %d duplicates",
        len(valid_records), invalid_count, dup_count,
    )
    return valid_records


# --- SOLUTION: load ---
def load(records: list[dict], output_path: str) -> int:
    if not records:
        logger.warning("No records to load")
        return 0

    fieldnames = list(records[0].keys())
    with open(output_path, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(records)

    logger.info("Loaded %d records to %s", len(records), output_path)
    return len(records)


# --- SOLUTION: run_pipeline ---
def run_pipeline(input_path: str, output_path: str) -> dict[str, Any]:
    logger.info("Starting pipeline: %s -> %s", input_path, output_path)

    raw_data = extract(input_path)
    if raw_data is None:
        return {"status": "failed", "stage": "extract"}

    records = transform(raw_data)
    if not records:
        return {"status": "failed", "stage": "transform", "reason": "no valid records"}

    count = load(records, output_path)
    return {"status": "success", "records_loaded": count}
"""
