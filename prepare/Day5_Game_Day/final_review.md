# Day 5 — Game Day: Final Review

Read through this the morning of your interview. Don't cram new material today — just reinforce what you already know.

---

## SQL Quick Reference (One Page)

```sql
-- Window functions
ROW_NUMBER() OVER (PARTITION BY col ORDER BY col2)
RANK() / DENSE_RANK() OVER (...)
LAG(col, 1) OVER (ORDER BY col2)
LEAD(col, 1) OVER (ORDER BY col2)
SUM(col) OVER (ORDER BY col2 ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)

-- CTE
WITH cte_name AS (SELECT ...) SELECT * FROM cte_name;

-- Deduplication
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY key ORDER BY ts DESC) AS rn
    FROM table
) SELECT * FROM ranked WHERE rn = 1;

-- Anti-join
SELECT a.* FROM table_a a
LEFT JOIN table_b b ON a.id = b.id
WHERE b.id IS NULL;

-- Upsert (Postgres)
INSERT INTO t (id, val) VALUES (1, 'x')
ON CONFLICT (id) DO UPDATE SET val = EXCLUDED.val;

-- Moving average
AVG(price) OVER (ORDER BY dt ROWS BETWEEN 4 PRECEDING AND CURRENT ROW)

-- Conditional aggregation
SUM(CASE WHEN status = 'success' THEN 1 ELSE 0 END) AS success_count
```

---

## Python Quick Reference (One Page)

```python
# Collections
from collections import defaultdict, Counter, deque

# Flatten nested dict
def flatten(d, parent="", sep="."):
    items = []
    for k, v in d.items():
        key = f"{parent}{sep}{k}" if parent else k
        if isinstance(v, dict):
            items.extend(flatten(v, key, sep).items())
        else:
            items.append((key, v))
    return dict(items)

# Safe nested access
value = data.get("key1", {}).get("key2", default_value)

# Dedup by key
seen = set()
unique = []
for item in items:
    if item[key] not in seen:
        seen.add(item[key])
        unique.append(item)

# Date range
from datetime import date, timedelta
dates = [start + timedelta(days=i) for i in range((end - start).days + 1)]

# Batch processing
batches = [records[i:i+size] for i in range(0, len(records), size)]

# Type hints
def process(data: list[dict]) -> Optional[dict]: ...
```

---

## Concepts Quick Reference (One Page)

**Data Modeling:**
- Star schema = fact table + dimension tables (denormalized, fast queries)
- SCD Type 2 = new row for each change, with effective dates (audit trail)
- Grain = what does one row represent?

**Pipeline Patterns:**
- Bronze/Silver/Gold = raw → cleaned → business-ready
- Idempotent = re-running produces the same result (upserts, delete-then-insert)
- ELT > ETL for modern warehouses (transform in the warehouse)

**Airflow:**
- DAG = directed acyclic graph of tasks
- Operators: PythonOperator, BashOperator, Sensors
- XCom = small data between tasks (not large payloads)
- `{{ ds }}` = execution date
- `catchup=False` for daily pipelines
- Sensors wait for external conditions (file arrival, API ready)

**Batch vs Streaming:**
- Batch (Airflow) = scheduled, high-volume, simpler
- Streaming (Kafka) = continuous, low-latency, more complex
- At-least-once delivery + idempotent consumer = practical exactly-once

**Data Quality (6 dimensions):**
Completeness, Accuracy, Consistency, Timeliness, Uniqueness, Validity

**Snowflake key points:**
- Separated storage and compute
- Virtual warehouses = isolated compute clusters
- VARIANT = native JSON support
- Time travel = query past states
- COPY INTO = bulk loading from stages

---

## Your Resume Highlights (Say These Out Loud)

Practice saying each of these in 30 seconds or less:

1. **"I built a data catalog integrated with three DoD platforms that processes over 1,000 data sources."**
   - What: data discovery and quality platform
   - Impact: centralized data access for USSF Space Systems Command

2. **"I deployed ETL pipelines using Airflow for batch, Kafka for streaming, and Neo4J for graph relationships."**
   - What: multi-paradigm data processing
   - Why: different data patterns needed different tools

3. **"My Space Weather project uses a bronze-silver-gold architecture with Airflow orchestration."**
   - What: end-to-end ETL from NASA APIs to PostgreSQL
   - How: async extraction, data layering, upsert logic, daily batch schedule

4. **"The IT Tools Catalog I built serves 2,000 active users and won the Most Innovative Application award."**
   - What: data-driven application built on collected/scraped data
   - Impact: measurable user adoption and recognition

---

## Top 10 Behavioral Questions (With Answer Bullets)

**1. "Walk me through your most complex pipeline."**
- Pick the DoD data catalog or Space Weather project
- Architecture overview (2 min), then dive into one interesting challenge

**2. "How do you ensure data quality?"**
- Schema validation, row count checks, freshness monitoring
- Reference your experience with data quality for DoD sources
- Mention the six dimensions if it feels natural

**3. "Tell me about a time something broke in production."**
- Pick a specific incident (pipeline failure, bad data, outage)
- Focus on: how you diagnosed it, what you fixed, what you changed to prevent recurrence

**4. "How do you decide between batch and streaming?"**
- Latency requirements, data volume, complexity budget
- "Most of our use cases were batch, but we used Kafka when we needed near-real-time"

**5. "Why did you choose [specific technology]?"**
- Always frame as: "We evaluated X, Y, Z. We chose X because [specific reason tied to requirements]"

**6. "How do you handle schema changes in a pipeline?"**
- Bronze layer absorbs changes (schema-on-read)
- Version the schema, update silver transformation, test with backfill
- Data contracts between teams

**7. "Tell me about a time you had to learn something new quickly."**
- Pick a technology you learned on the job (Neo4J, Kafka, LangGraph)
- Focus on your learning approach and how quickly you became productive

**8. "How do you prioritize when you have competing deadlines?"**
- Impact and urgency matrix
- Communicate with stakeholders about trade-offs
- Break work into deliverable chunks

**9. "Describe working with non-technical stakeholders."**
- Client consulting at Booz Allen
- Translating business requirements into technical solutions
- Using analogies and visuals, not jargon

**10. "Why BlackRock? Why this role?"**
- Data engineering at scale in financial services is compelling
- SMA Solutions is growing fast — opportunity to build foundational systems
- Your DoD experience with data quality and compliance translates directly to finance's regulatory requirements

---

## Questions to Ask the Interviewer

Ask 2-3 of these. Pick the ones you're genuinely curious about.

1. **"What does the current data platform architecture look like? What are the biggest pain points?"**
   - Shows you think about systems holistically

2. **"What does a typical project lifecycle look like for the data engineering team?"**
   - Gives you insight into how they work (agile? sprints? ad-hoc?)

3. **"What data quality challenges does the SMA business face?"**
   - Shows you understand that data quality is non-negotiable in finance

4. **"How does the team handle on-call and production incidents?"**
   - Practical question that shows you think about operational responsibility

5. **"What technologies are you most excited about adopting or exploring?"**
   - Shows intellectual curiosity, opens up a natural conversation

---

## Mindset Going In

**You already do this work.** You've been building production data pipelines for the US military for almost 4 years. You've processed thousands of data sources, deployed ETL systems with Airflow and Kafka, containerized applications with Docker, and worked in cloud environments with security clearance. This interview is a conversation between two engineers — you're not trying to prove you can code, you're showing that you're the kind of engineer they want to work with every day.

**Things that work in your favor:**
- Nearly 4 years of real production data engineering experience
- Government clearance (shows you pass rigorous background checks)
- Multiple cloud certifications (Az-900, AWS Cloud Practitioner, Security+)
- Award-winning applications with real user adoption
- Experience with the exact tech stack they want (Python, SQL, Airflow, Docker, cloud)

**If you don't know something, say so honestly:**
> "I haven't worked with that specifically, but here's how I'd approach it based on what I know about [related thing]."

This is a sign of engineering maturity, not weakness.

**Go get it.**
