# Day 1 — Know Your Story Cold

The recruiter told you they will question you based on your resume. This is your most important prep day.
For each experience bullet, internalize the **STAR format**: Situation, Task, Action, Result.
Don't memorize scripts — internalize the narrative so you can speak naturally.

---

## Booz Allen Hamilton — Staff Data Engineer (July 2022 – Present)

---

### 1. DoD Data Catalog Application

> *"Architected and developed a comprehensive data catalog application integrated with three DoD Data platforms, processing over 1,000 space-related data sources for the USSF Space Systems Command."*

**Situation:** The USSF Space Systems Command had space-related data scattered across three separate DoD data platforms with no centralized way to discover, share, or assess quality of data assets.

**Task:** Build a unified data catalog that integrates with all three platforms, enables data discovery and collaboration, and ensures data quality and integrity across 1,000+ sources.

**Action:**
- Designed the data model to represent metadata from heterogeneous sources in a unified schema
- Built ingestion connectors for each of the three DoD platforms (describe the specific integration patterns you used)
- Implemented data quality checks (describe: schema validation? completeness checks? freshness monitoring?)
- Built the application layer (what framework? FastAPI? What was the frontend?)

**Result:** 1,000+ space-related data sources cataloged and discoverable. Increased data sharing and collaboration across USSF units. Improved data quality visibility.

#### Likely Follow-Up Questions
- "How did you handle schema differences across the three platforms?"
- "What data quality checks did you implement?"
- "How did you handle authentication/authorization across DoD systems?"
- "What was the most challenging integration and why?"
- "How did you handle updates — batch refresh or real-time sync?"

---

### 2. Client Consulting on Data Architecture

> *"Consulted and engaged with clients on data architecture, data quality, and data ingestion strategies compliant with USSF policies."*

**Situation:** Clients within USSF needed to modernize their data infrastructure but lacked clarity on how to architect solutions within the constraints of DoD compliance and USSF policies.

**Task:** Translate business requirements into technical solutions that are both effective and compliant.

**Action:**
- Conducted requirements-gathering sessions with stakeholders (how many? what format?)
- Evaluated existing data infrastructure and identified gaps
- Proposed data architecture designs (describe: what patterns? lake? warehouse? mesh?)
- Documented data ingestion strategies that met USSF policy requirements

**Result:** Delivered actionable technical roadmaps that clients adopted. (Quantify if possible: how many clients? what was the impact?)

#### Likely Follow-Up Questions
- "Give me an example of translating a vague business requirement into a technical spec"
- "How did compliance constraints affect your technical decisions?"
- "How did you handle disagreements between what the client wanted and what was technically feasible?"

---

### 3. Data Aggregation Services with AI/ML

> *"Designed and implemented services that aggregate data from various sources to support business decision-making, providing expert consultation on utilizing AI and ML."*

**Situation:** Decision-makers needed consolidated views of data from multiple systems, and there was interest in leveraging AI/ML for deeper insights.

**Task:** Build aggregation services and advise on AI/ML integration for data-driven decision making.

**Action:**
- Designed the service architecture (REST APIs? microservices? what did these services look like?)
- Built data aggregation logic from multiple source systems
- Consulted on AI/ML use cases (what specific models or approaches did you recommend?)
- (Connect this to your AI experience with LangGraph/LangChain if applicable)

**Result:** Enabled business stakeholders to make data-driven decisions with consolidated, enriched data views.

#### Likely Follow-Up Questions
- "What AI/ML techniques did you recommend and why?"
- "How did you handle data from sources with different update frequencies?"
- "How did you ensure the aggregated data was accurate?"

---

### 4. Scalable ETL Pipelines (Airflow, Kafka, Neo4J)

> *"Deployed scalable ETL pipelines processing data via batch (Airflow), streaming (Kafka), and Graph DB (Neo4J) architectures."*

**This is probably your most important bullet point for this interview. Expect deep questions here.**

**Situation:** The data platform needed to handle different data processing patterns — some data needed daily batch processing, some needed real-time streaming, and some had complex relationship structures best modeled as graphs.

**Task:** Design and deploy ETL pipelines that handle batch, streaming, and graph data architectures efficiently.

**Action:**
- **Airflow (Batch):** Designed DAGs for scheduled batch processing. Describe:
  - How many DAGs? How complex?
  - What operators did you use?
  - How did you handle failures and retries?
  - How did you make pipelines idempotent?
- **Kafka (Streaming):** Implemented streaming pipelines. Describe:
  - What was the use case for real-time vs. batch?
  - Producer/consumer architecture — what topics?
  - How did you handle message ordering and deduplication?
  - What throughput were you dealing with?
- **Neo4J (Graph):** Used graph DB for relationship mapping. Describe:
  - What relationships were you modeling?
  - Why graph DB over relational for this use case?
  - How did you load data into Neo4J — Cypher queries? Bulk import?

**Result:** Efficient data transformation and relationship mapping. (Quantify: how much data? how many sources? latency improvements?)

#### Likely Follow-Up Questions
- **"Why did you choose Kafka over other streaming tools?"**
- **"When do you decide to use batch vs. streaming?"**
- **"Walk me through a typical Airflow DAG you built"**
- "Why Neo4J specifically? Did you evaluate other graph databases?"
- "How did you monitor these pipelines?"
- "What happens when an Airflow task fails at 2am?"
- "How did you handle schema evolution in your Kafka topics?"

---

### 5. Docker Containerization

> *"Containerized and deployed applications within the USSF network using Docker."*

**Situation:** Applications needed consistent deployment across different environments within the USSF network.

**Task:** Containerize applications for reliable, repeatable deployment.

**Action:**
- Wrote Dockerfiles for applications (multi-stage builds? base images?)
- Created docker-compose configurations for multi-service deployments
- Managed container orchestration (just Docker? Kubernetes? what was the deployment target?)
- Handled the constraints of deploying in a DoD/air-gapped environment

**Result:** Consistent deployment and scalability across environments.

#### Likely Follow-Up Questions
- "How did you handle secrets management in containers?"
- "Did you use docker-compose or Kubernetes?"
- "How did you handle networking between containers in a DoD environment?"
- "How did you manage image registries in a restricted network?"

---

## Projects

---

### 6. Space Weather Data Service (Dec 2025 – Jan 2026)

> *Bronze-silver-gold ETL pipeline with Airflow, PostgreSQL, NASA APIs*

**This project is very relevant to BlackRock. It directly demonstrates pipeline design, data layering, and orchestration.**

**Situation:** Wanted to build an end-to-end data pipeline that collects, processes, and layers space weather data from multiple NASA API endpoints.

**Task:** Design and implement a full ETL pipeline with proper data architecture.

**Action:**
- Extracted data from 10+ NASA API endpoints (DONKI, APOD, NEO) using Python async/await
- Designed bronze-silver-gold data architecture:
  - **Bronze:** Raw JSON data as-is from APIs
  - **Silver:** Cleaned, structured, deduplicated data
  - **Gold:** Business-ready tables linking solar flare → CME → geomagnetic storm event chains
- Implemented upsert logic with conflict resolution to prevent duplicates
- Orchestrated with Airflow DAGs — daily batch, task dependencies, retry logic, failure notifications

**Result:** Reliable daily pipeline processing space weather data through three quality layers.

#### Likely Follow-Up Questions
- **"Explain bronze-silver-gold. What transformations happen at each layer?"**
- **"Why separate databases for raw and processed data?"**
- "How did you handle API rate limits?"
- "What happens if the NASA API is down during a scheduled run?"
- "How did you design the gold table that links solar events?"

---

### 7. Trav.AI — Multi-Agent AI System (Jan 2024 – Sep 2024)

**Situation:** Wanted to build an AI-powered travel planning system using collaborative multi-agent architecture.

**Task:** Design and build a multi-agent system with RAG, conversation memory, and specialized agent roles.

**Action:**
- Built three specialized agents (DB Developer, DB Analyst, Travel Concierge) with LangGraph/LangChain
- Implemented RAG pipeline: processed city/landmark documents → vectorized → stored in vector DB
- Containerized as three microservices (frontend/Next.js, backend/FastAPI, PostgreSQL)
- Used Groq/Ollama for inference

**Result:** Working multi-agent system generating personalized itineraries with contextual suggestions.

#### Likely Follow-Up Questions
- "Why a multi-agent approach vs. a single LLM?"
- "How did agents communicate and coordinate?"
- "How did you chunk and embed documents for the RAG pipeline?"
- "Why microservices architecture for this project?"

---

### 8. USSF S6 IT Tools Catalog (Jun 2023 – Apr 2024)

**Situation:** USSF S6 had no centralized place to discover and manage DoD-compliant IT tools.

**Task:** Build a catalog application for 120+ approved tools with centralized data collection.

**Action:**
- Collected data from multiple sources via Airflow batch processes and web scraping
- Stored in DoD-approved PostgreSQL database
- Deployed within DAF365 environment (SharePoint/Power Platform ecosystem)

**Result:** 2,000 active users. Won "Most Innovative Application" award from USSF SSC S6.

#### Likely Follow-Up Questions
- "How did you scale to support 2,000 users?"
- "What was the data refresh strategy?"
- "How did you ensure the tool compliance data stayed current?"

---

## General Mock Interview Questions

Practice answering these out loud. Time yourself — aim for 2-3 minutes per answer.

### Technical Deep-Dives
1. "Walk me through your most complex data pipeline end to end."
2. "How do you ensure data quality in your pipelines?"
3. "Describe a time you had to troubleshoot a pipeline failure in production."
4. "How do you decide between batch and streaming processing?"
5. "What's your approach to data modeling for a new project?"
6. "How do you handle schema changes in an existing pipeline?"
7. "Explain how you'd design a pipeline to handle late-arriving data."

### Behavioral / Soft Skills
8. "Tell me about a time you disagreed with a technical decision. How did you handle it?"
9. "Describe a situation where you had to explain a complex technical concept to a non-technical stakeholder."
10. "Tell me about a time a project didn't go as planned. What did you learn?"
11. "How do you prioritize when you have multiple competing deadlines?"
12. "Describe a time you had to learn a new technology quickly to deliver a project."

### BlackRock-Specific Angles
13. "Why are you interested in BlackRock / financial services?"
14. "How would your experience with DoD data platforms translate to financial data?"
15. "What interests you about the SMA Solutions team specifically?"

---

## Tips for Telling Your Stories

- **Lead with impact, not implementation.** Start with what the project achieved, then explain how.
- **Use numbers.** "1,000 data sources," "2,000 users," "10+ API endpoints," "3 platforms" — these are already on your resume, so use them.
- **Acknowledge trade-offs.** "We chose Kafka for streaming because X, though we considered Y" shows engineering maturity.
- **Be honest about what you'd change.** "If I were to rebuild this today, I'd probably do X differently" is a strong answer.
- **Connect to BlackRock.** When possible, draw parallels: "Similar to how BlackRock would need reliable daily portfolio data, we needed reliable daily space weather data..."
