# BlackRock Associate Data Engineer — Interview Prep

Technical interview preparation materials for the Associate Data Engineer position at BlackRock SMA Solutions.

## Context

- **Role:** Associate Data Engineer, BlackRock SMA Solutions
- **Interview format:** Technical interview with a senior engineer, questions based on resume experience, possible live coding session
- **Stack focus:** Python, SQL, ETL pipelines, Airflow, data quality, cloud (AWS/Azure), Snowflake (desirable)

## 5-Day Prep Plan

| Day | Focus | Folder | Contents |
|-----|-------|--------|----------|
| **Day 1** (Fri) | Know Your Story | `prepare/Day1_Resume_Stories/` | STAR narratives for every resume bullet, follow-up questions, mock Q&A |
| **Day 2** (Sat) | SQL Mastery | `prepare/Day2_SQL/` | Concepts cheat sheet, 10 practice problems, 5 finance-themed problems |
| **Day 3** (Sun) | Python Coding | `prepare/Day3_Python/` | Concepts cheat sheet, 10 practice problems (runnable), mini ETL pipeline exercise |
| **Day 4** (Mon) | System Design & Concepts | `prepare/Day4_System_Design/` | Data modeling, Snowflake crash course, Airflow deep dive, pipeline design walkthrough |
| **Day 5** (Tue) | Game Day Review | `prepare/Day5_Game_Day/` | One-page cheat sheets, top 10 behavioral questions, interviewer questions, mindset |

## Files Overview

```
prepare/
├── Day1_Resume_Stories/
│   └── star_narratives.md
├── Day2_SQL/
│   ├── sql_concepts.md
│   ├── practice_problems.sql       (10 problems with schemas, data, and solutions)
│   └── financial_sql.sql           (5 BlackRock-relevant finance problems)
├── Day3_Python/
│   ├── python_concepts.md
│   ├── practice_problems.py        (10 problems with assert tests — run with: python practice_problems.py)
│   └── etl_exercise.py             (fill-in-the-blank ETL pipeline — solutions at bottom)
├── Day4_System_Design/
│   ├── data_engineering_concepts.md (star vs snowflake, SCD, OLTP/OLAP, batch vs stream)
│   ├── snowflake_basics.md         (architecture, COPY INTO, time travel, cloning)
│   ├── airflow_deep_dive.md        (DAGs, operators, idempotency, error handling)
│   └── pipeline_design_exercise.md (full portfolio pipeline design with mermaid diagram)
└── Day5_Game_Day/
    └── final_review.md
```

## Running the Practice Files

**Python practice problems:**
```bash
cd prepare/Day3_Python
python practice_problems.py
# All 10 tests should pass
```

**SQL practice problems:**
- Open `practice_problems.sql` or `financial_sql.sql` in any SQL client
- Each problem has CREATE TABLE + INSERT + prompt + solution
- Try solving before scrolling to the solution

**ETL exercise:**
- Open `etl_exercise.py`, fill in the TODO functions
- Run it to test against sample data
- Solutions are commented out at the bottom

## External Practice Links

- [DataLemur SQL Problems](https://datalemur.com/questions) — Real company interview questions
- [LeetCode SQL 50](https://leetcode.com/studyplan/top-sql-50/) — Curated SQL problems
- [LeetCode Python (Easy-Medium)](https://leetcode.com/problemset/?topicSlugs=hash-table,string,array&difficulty=EASY,MEDIUM)
- [StrataScratch](https://www.stratascratch.com/) — Finance-focused SQL questions
- [HackerRank SQL](https://www.hackerrank.com/domains/sql) — Warm-up problems

## Resume & Job Posting

- `Cristian_Razo_Data_Engineer_resume.txt` — LaTeX source
- `Cristian_Razo_Data_Engineer.pdf` — Compiled PDF
- `job_posting.txt` — Full job description
