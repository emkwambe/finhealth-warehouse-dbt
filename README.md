# 💎 FinHealth Data Warehouse

> Built and validated a three-layer dbt warehouse on DuckDB and BigQuery over 4M+ synthetic financial records, with 9 materialized models and 6/6 data tests passing on both targets.

[![dbt](https://img.shields.io/badge/dbt-1.11.2-FF694B?logo=dbt)](https://www.getdbt.com/)
[![DuckDB](https://img.shields.io/badge/DuckDB-1.10.0-FEF000)](https://duckdb.org/)
[![BigQuery](https://img.shields.io/badge/BigQuery-validated%202026--12--23-4285F4?logo=googlebigquery&logoColor=white)](docs/bigquery-validation-2026-12-23.log)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/tests-6%20passed-brightgreen)]()

---

## 📋 Project Overview

### Business Context

Financial institutions need to understand customer financial health to:
- **Reduce default risk** by identifying at-risk customers early
- **Improve customer experience** through personalized product offerings
- **Drive financial inclusion** by targeting education to those who need it

### Objective

Build a **dimensional data warehouse** that transforms synthetic account, payment and survey data into customer-level metrics, demonstrating:

1. **Risk Assessment** — Score customers by financial health and assign rule-based risk tiers
2. **Customer Segmentation** — Group customers by financial behavior for targeted marketing
3. **Generation Grouping** — Assign customers to age cohorts for comparison

---

## 📊 Model Output

The customer counts below come from synthetic data, so they show what the models produce. They are not evidence about real customers. They match the segment query for both warehouses in the [BigQuery validation log](docs/bigquery-validation-2026-12-23.log).

### Customer Segmentation Analysis

| Segment | Customers | % of Total | Description |
|---------|-----------|------------|-------------|
| **Financially Healthy** | 5,493 | 54.9% | Strong scores across all metrics |
| **Building Credit** | 2,403 | 24.0% | Limited credit history, growth potential |
| **Affluent Secure** | 1,329 | 13.3% | High income + high health scores |
| **Stable Payers** | 561 | 5.6% | Consistent payments, moderate health |
| **Debt Stressed** | 160 | 1.6% | High utilization, struggling |
| **At Risk** | 54 | 0.5% | Multiple risk flags, intervention needed |

**Reading it:** 214 customers (2.1%) land in "Debt Stressed" or "At Risk", the two lowest-scoring segments.

### Risk Tier Rules

`mart_risk_analysis` assigns each customer a tier from the financial health score:

| Tier | Risk Category | Health Score |
|------|---------------|--------------|
| 1 | **Low Risk** | 80 and above |
| 2 | **Moderate Risk** | 60 to below 80 |
| 3 | **Elevated Risk** | 40 to below 60 |
| 4 | **High Risk** | 20 to below 40 |
| 5 | **Critical Risk** | Below 20 |

These thresholds come from the model SQL. Customer counts per tier are not reported here because the committed validation logs do not include them.

### Generation Groups

`dim_customer` groups customers by age:

| Generation | Ages in model |
|------------|---------------|
| **Gen Z** | under 25 |
| **Millennial** | 25-39 |
| **Gen X** | 40-54 |
| **Boomer** | 55-69 |
| **Silent** | 70+ |

Average scores by generation are not reported here because the committed validation logs do not include them.

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         DATA SOURCES                            │
│  raw_customers │ raw_transactions │ raw_balances │ raw_surveys  │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      STAGING LAYER (Views)                      │
│  • Data type casting       • Column renaming                    │
│  • Basic transformations   • Source validation                  │
│                                                                 │
│  stg_customers │ stg_transactions │ stg_account_balances │ ... │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                 INTERMEDIATE LAYER (Ephemeral)                  │
│  • Business logic          • Metric calculations                │
│  • Cross-entity joins      • Aggregations                       │
│                                                                 │
│                    int_customer_metrics                         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       MARTS LAYER (Tables)                      │
│  ┌─────────────────┐  ┌──────────────────┐  ┌────────────────┐ │
│  │  dim_customer   │  │ mart_risk_analysis│  │mart_customer_  │ │
│  │  (Dimension)    │  │    (Analytics)    │  │   segments     │ │
│  │                 │  │                   │  │  (Analytics)   │ │
│  │ • Demographics  │  │ • Risk tiers      │  │ • Behavioral   │ │
│  │ • Health score  │  │ • Risk flags      │  │   segments     │ │
│  │ • Metrics       │  │ • Intervention    │  │ • Targeting    │ │
│  └─────────────────┘  └──────────────────┘  └────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

---

**Model count:** dbt finds 10 models and materializes 9: 6 staging views and 3 mart tables. The tenth, `int_customer_metrics`, is ephemeral, so dbt compiles it into the models that use it.

---

## 📈 Data Model

### Financial Health Score (0-100)

A composite metric calculated from four weighted components:

| Component | Weight | Description |
|-----------|--------|-------------|
| **Payment On-Time Rate** | 30% | % of payments made on time |
| **Credit Utilization** | 25% | Lower utilization = higher score |
| **Financial Literacy** | 20% | Survey-based assessment |
| **Liquidity Ratio** | 25% | Months of expenses in savings |

```sql
-- Financial Health Score Formula
ROUND(
    (payment_on_time_rate * 0.30) +
    ((1 - credit_utilization) * 100 * 0.25) +
    (literacy_score * 0.20) +
    (liquidity_score * 0.25),
    1
) as financial_health_score
```

### Entity Relationship

```
┌──────────────┐       ┌──────────────────┐       ┌─────────────────┐
│ dim_customer │───┬───│ mart_risk_analysis│       │ mart_customer_  │
│              │   │   │                  │       │    segments     │
│ customer_id  │   │   │ customer_id      │       │ customer_id     │
│ age          │   │   │ risk_tier        │       │ customer_segment│
│ generation   │   └───│ risk_category    │───────│ segment_priority│
│ income_tier  │       │ risk_flags       │       │                 │
│ health_score │       └──────────────────┘       └─────────────────┘
└──────────────┘
```

---

## 🧪 Data Quality

### Tests Implemented

| Test Type | Count | Description |
|-----------|-------|-------------|
| **Uniqueness** | 3 | Primary key validation |
| **Not Null** | 3 | Required field validation |

All 6 pass on both DuckDB and BigQuery. They check keys only; there are no range, relationship or business-rule tests yet.

| Target | Test run (UTC) | Result | Evidence |
|--------|----------------|--------|----------|
| DuckDB (`dev`) | 2026-12-27 | 6 of 6 passed | [DuckDB validation log](docs/duckdb-validation-2026-12-27.log) |
| BigQuery (`bigquery`) | 2026-12-23 | 6 of 6 passed | [BigQuery validation log](docs/bigquery-validation-2026-12-23.log) |

The DuckDB log covers `dbt test` only. It tested the existing December 23, 2026 build and did not rebuild it. The BigQuery log covers the full sequence of seed, run and test, plus the segment query on both warehouses.

### Sample Test Results

Excerpt from the [BigQuery validation log](docs/bigquery-validation-2026-12-23.log). The 8 passes are 6 data tests and 2 project hooks. The DuckDB log ends with the same totals.

```
19:26:20  6 of 6 PASS unique_mart_risk_analysis_customer_id
19:26:20  5 of 6 PASS unique_mart_customer_segments_customer_id
19:26:20  Completed successfully
19:26:20  Done. PASS=8 WARN=0 ERROR=0 SKIP=0 NO-OP=0 TOTAL=8
```

---

## ☁️ BigQuery Validation

DuckDB is the main warehouse. BigQuery is an optional second target, last validated on 2026-12-23:

| Step | Result on BigQuery |
|------|--------------------|
| `dbt seed` | 9 of 9 seeds, including 3,595,147 transactions |
| `dbt run` | 9 of 9 models |
| `dbt test` | 6 of 6 tests |
| Segment query | Same counts and average scores as DuckDB |

| Segment | Customers | Avg score (both warehouses) |
|---------|-----------|-----------------------------|
| Financially Healthy | 5,493 | 79.2 |
| Building Credit | 2,403 | 62.8 |
| Affluent Secure | 1,329 | 85.4 |
| Stable Payers | 561 | 64.2 |
| Debt Stressed | 160 | 45.7 |
| At Risk | 54 | 45.9 |

Full output: [BigQuery validation log](docs/bigquery-validation-2026-12-23.log). It ran in the free BigQuery Sandbox, where tables expire after 60 days, so this was a validation run, not a deployment.

**Known warning:** dbt reports one unused configuration path, `models.finhealth_warehouse.marts.core.fct_financial_health`, on both warehouses. `dbt_project.yml` configures a fact table that has not been built. The warning does not stop the build or tests, and it remains open technical debt.

To run it yourself, install `dbt-bigquery`, add a `bigquery` target to your profile (see `profiles.yml.example`), then add `--target bigquery` to each dbt command.

---

## 🛠️ Technical Implementation

### Skills Demonstrated

| Skill | Implementation |
|-------|----------------|
| **Dimensional Modeling** | One customer dimension feeding two analytics marts (no fact table yet) |
| **dbt Best Practices** | 3-layer architecture (staging → intermediate → marts) |
| **SQL Transformations** | CTEs, window functions, CASE statements |
| **Data Quality** | Schema tests for uniqueness and not-null constraints |
| **Documentation** | Model descriptions and key column descriptions |
| **Version Control** | Git-based workflow |

### Project Structure

```
finhealth_warehouse/
├── dbt_project.yml           # Project configuration
├── packages.yml              # Dependencies (dbt_utils, dbt_expectations)
│
├── models/
│   ├── staging/              # 6 views - data cleaning
│   │   ├── _sources.yml      # Source definitions
│   │   ├── stg_customers.sql
│   │   ├── stg_transactions.sql
│   │   ├── stg_account_balances.sql
│   │   ├── stg_payment_history.sql
│   │   ├── stg_financial_surveys.sql
│   │   └── stg_products.sql
│   │
│   ├── intermediate/         # Business logic layer
│   │   └── int_customer_metrics.sql
│   │
│   └── marts/                # Final analytics tables
│       ├── _schema.yml       # Tests & documentation
│       ├── core/
│       │   └── dim_customer.sql
│       └── analytics/
│           ├── mart_risk_analysis.sql
│           └── mart_customer_segments.sql
│
├── macros/                   # Reusable SQL functions
├── seeds/                    # Reference data (CSV)
└── snapshots/                # SCD Type 2 draft, not yet runnable
```

---

## 🚀 Quick Start

### Prerequisites

- Python 3.9+
- pip

### Installation

```bash
# Clone the repository
git clone https://github.com/emkwambe/finhealth-warehouse-dbt.git
cd finhealth-warehouse-dbt

# Create virtual environment
python -m venv venv
source venv/bin/activate  # Windows: .\venv\Scripts\Activate

# Install dependencies
pip install dbt-core dbt-duckdb pandas numpy

# Install dbt packages
dbt deps
```

### Generate Sample Data

```bash
python generate_sample_data.py
# Generates 4M+ records: customers, transactions, surveys, etc.
```

### Run the Pipeline

```bash
# Load seed data
dbt seed

# Build all models
dbt run

# Run tests
dbt test

# Generate documentation
dbt docs generate
dbt docs serve
```

---

## 📊 Sample Queries

### High-Risk Customers Requiring Intervention

```sql
SELECT 
    customer_id,
    risk_category,
    financial_health_score,
    high_utilization_flag,
    payment_risk_flag
FROM main_marts.mart_risk_analysis
WHERE risk_tier >= 4
ORDER BY financial_health_score ASC;
```

### Segment Migration Candidates

```sql
SELECT 
    customer_segment,
    COUNT(*) as customers,
    AVG(financial_health_score) as avg_score
FROM main_marts.mart_customer_segments
GROUP BY customer_segment
ORDER BY avg_score DESC;
```

---

## 📁 Dataset

### How the data was obtained

`generate_sample_data.py` creates every record with NumPy and pandas using a fixed random seed (42). It simulates 10,000 customers over 24 months. No real customer data is used.

### Before and after transformation

| Raw input | After staging and modeling |
|-----------|----------------------------|
| Annual income | Monthly income and income tier |
| Separate checking and savings balances | Total liquid balance; latest snapshot kept per customer |
| Credit utilization ratio | Utilization rating, Excellent to Critical |
| One row per payment | On-time rate and average days late per customer |
| Seven correct/incorrect survey answers | Literacy score, 0-100 |

Transactions are loaded and staged, but no mart uses them yet.

### Raw tables

| Table | Records | Description |
|-------|---------|-------------|
| raw_customers | 10,000 | Customer demographics |
| raw_transactions | 3,595,147 | 24 months of transactions |
| raw_account_balances | 240,000 | Monthly balance snapshots |
| raw_payment_history | 204,100 | Payment behavior |
| raw_financial_surveys | 10,000 | Literacy assessments |
| **Total** | **4,059,254** | |

---

## 📝 Limitations and Next Steps

- The data is synthetic, so the output demonstrates the method and not customer insight.
- Resolve the unused `fct_financial_health` configuration by building the fact table or removing the setting.
- Add a transaction fact table so the 3.6M transactions feed the marts.
- Repair the customer snapshot, which selects columns `dim_customer` does not have.
- Add range tests, relationship tests and CI.

---

## 👤 Author

**Eddy Mkwambe**  
Credit Risk & Model Validation Analyst

- GitHub: [@emkwambe](https://github.com/emkwambe)
- LinkedIn: [Connect with me](https://linkedin.com/in/eddymkwambe)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
