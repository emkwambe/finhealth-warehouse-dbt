# 💎 FinHealth Warehouse

> A production-grade dbt project demonstrating dimensional modeling, data quality testing, and financial health analytics for consumer banking.

[![dbt](https://img.shields.io/badge/dbt-1.11.2-FF694B?logo=dbt)](https://www.getdbt.com/)
[![DuckDB](https://img.shields.io/badge/DuckDB-1.10.0-FEF000)](https://duckdb.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/tests-6%20passed-brightgreen)]()

![Lineage Graph](docs/images/lineage_graph.png)

---

## 📋 Project Overview

### Business Context

Financial institutions need to understand customer financial health to:
- **Reduce default risk** by identifying at-risk customers early
- **Improve customer experience** through personalized product offerings
- **Drive financial inclusion** by targeting education to those who need it

### Objective

Build a **dimensional data warehouse** that transforms raw transactional data into actionable customer insights, enabling:

1. **Risk Assessment** — Score customers by financial health and predict default probability
2. **Customer Segmentation** — Group customers by financial behavior for targeted marketing
3. **Generational Analysis** — Understand financial patterns across age cohorts

---

## 📊 Key Findings

### Customer Segmentation Analysis

| Segment | Customers | % of Total | Description |
|---------|-----------|------------|-------------|
| **Financially Healthy** | 5,493 | 54.9% | Strong scores across all metrics |
| **Building Credit** | 2,403 | 24.0% | Limited credit history, growth potential |
| **Affluent Secure** | 1,329 | 13.3% | High income + high health scores |
| **Stable Payers** | 561 | 5.6% | Consistent payments, moderate health |
| **Debt Stressed** | 160 | 1.6% | High utilization, struggling |
| **At Risk** | 54 | 0.5% | Multiple risk flags, intervention needed |

**Insight:** Nearly 80% of customers are financially healthy or building credit — a strong portfolio. The 214 customers (2.1%) in "Debt Stressed" or "At Risk" segments represent the highest intervention priority.

### Risk Tier Distribution

| Risk Category | Customers | % of Total | Action Required |
|---------------|-----------|------------|-----------------|
| **Low Risk** | 3,471 | 34.7% | Standard monitoring |
| **Moderate Risk** | 5,547 | 55.5% | Regular review |
| **Elevated Risk** | 959 | 9.6% | Enhanced monitoring |
| **High Risk** | 23 | 0.2% | Immediate intervention |

**Insight:** Only 0.2% of customers fall into the High Risk category, indicating effective underwriting. However, the 9.6% in Elevated Risk should be monitored for migration to higher risk tiers.

### Financial Health by Generation

| Generation | Avg Health Score | Observation |
|------------|------------------|-------------|
| **Silent** (79+) | 75.4 | Highest scores — established wealth |
| **Gen Z** (18-24) | 75.1 | Surprisingly strong — digital-native financial habits |
| **Millennial** (25-39) | 74.6 | Stable despite economic headwinds |
| **Gen X** (40-54) | 74.4 | Balanced portfolio management |
| **Boomer** (55-78) | 74.3 | Consistent but lowest growth |

**Insight:** Gen Z outperforms Millennials and Gen X, potentially due to better access to financial education apps and risk-averse post-2008 attitudes. All generations cluster within 1.1 points, suggesting the Financial Health Score normalizes well across demographics.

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
│                   INTERMEDIATE LAYER                            │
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

All tests passing ✅

### Sample Test Results

```
18:09:40  6 of 6 PASS unique_mart_risk_analysis_customer_id
18:09:40  Completed successfully
18:09:40  Done. PASS=6 WARN=0 ERROR=0 SKIP=0
```

---

## 🛠️ Technical Implementation

### Skills Demonstrated

| Skill | Implementation |
|-------|----------------|
| **Dimensional Modeling** | Star schema with dim_customer as central dimension |
| **dbt Best Practices** | 3-layer architecture (staging → intermediate → marts) |
| **SQL Transformations** | CTEs, window functions, CASE statements |
| **Data Quality** | Schema tests for uniqueness and not-null constraints |
| **Documentation** | Full model and column descriptions |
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
└── snapshots/               # SCD Type 2 tracking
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

| Table | Records | Description |
|-------|---------|-------------|
| raw_customers | 10,000 | Customer demographics |
| raw_transactions | 3,595,147 | 24 months of transactions |
| raw_account_balances | 240,000 | Monthly balance snapshots |
| raw_payment_history | 204,100 | Payment behavior |
| raw_financial_surveys | 10,000 | Literacy assessments |
| **Total** | **4,059,254** | |

---

## 🎯 Business Recommendations

Based on the analysis:

1. **For the 54 At-Risk customers**: Implement proactive outreach program with financial counseling resources

2. **For Gen Z segment**: Develop mobile-first financial education content to maintain their strong performance

3. **For Debt Stressed segment**: Create balance transfer or debt consolidation product offerings

4. **For Building Credit segment**: Design credit-builder products to graduate them to Financially Healthy

---

## 📝 Conclusions

This project demonstrates how a well-designed dimensional data warehouse can transform raw transactional data into actionable business intelligence. Key takeaways:

- **Layered architecture** enables maintainable, testable transformations
- **Composite scoring** provides nuanced customer understanding vs. binary classifications
- **Generational insights** reveal surprising patterns (Gen Z financial strength)
- **Risk stratification** enables targeted intervention strategies

---

## 👤 Author

**Eddy Mkwambe**  
Data Analyst | Analytics Engineer

- GitHub: [@emkwambe](https://github.com/emkwambe)
- LinkedIn: [Connect with me](https://linkedin.com/in/your-profile)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
