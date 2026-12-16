<div align="center">

<img src="assets/banner.png" alt="Thong Nhat Bike Data Platform — Data Explorers 2026 Banner" width="100%"/>

<br/>

**End-to-End B2B Data Platform: Automated Email/PDF Order Ingestion, PostgreSQL Medallion Warehouse, 6-Page Power BI Suite & Q2 Demand Forecasting**

[![Award](https://img.shields.io/badge/Data%20Explorers%202026-3rd%20Prize%20%C2%B7%20Aura%20Farmers-059669?style=for-the-badge)](#1-executive-summary--problem-statement)
[![Architecture](https://img.shields.io/badge/Architecture-Medallion%20(Bronze%2FSilver%2FGold)-10B981?style=for-the-badge)](#3-medallion-data-engineering-pipeline)
[![Airflow](https://img.shields.io/badge/Orchestration-Airflow%202.8.1-017CEE?style=for-the-badge&logo=apacheairflow&logoColor=white)](#32-category-a--automated-order-ingestion-pipeline)
[![PostgreSQL](https://img.shields.io/badge/Warehouse-PostgreSQL%2013-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](#3-medallion-data-engineering-pipeline)
[![Power BI](https://img.shields.io/badge/Power%20BI-6--Page%20Suite-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](#4-power-bi-executive-dashboard-suite)
[![Docker](https://img.shields.io/badge/Infra-Docker%20Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](#7-execution--installation-guide)

[Executive Summary](#1-executive-summary--problem-statement) •
[Repository Structure](#2-repository-structure) •
[Medallion ETL](#3-medallion-data-engineering-pipeline) •
[Power BI Suite](#4-power-bi-executive-dashboard-suite) •
[Business Insights](#5-business-insights--commercial-impact) •
[Forecast & Strategy](#6-demand-forecasting--q2-2026-strategic-roadmap) •
[Quick Start](#7-execution--installation-guide)

</div>

---

## 1. Executive Summary & Problem Statement

### 1.1 Business Context
**Thong Nhat Bicycle Company (Thong Nhat Bike)** is a nationwide B2B bicycle manufacturer and distributor managing **200+ active SKUs**, **5 product groups**, and a distribution network of **798 dealers** across Vietnam. Prior to this platform, commercial and operations teams faced four core bottlenecks:

- **Manual Order Entry:** Over 1,100 monthly dealer orders arrived as `.eml` emails with attached PDF tables and had to be keyed into the ERP manually.
- **Fragmented Geography:** Legacy dealer records contained 75 inconsistent province entries and 97 unmapped dealers, blocking accurate regional analysis.
- **No Executive Visibility:** Leadership lacked consolidated dashboards for seasonality, product portfolio mix (BCG), dealer churn risk (RFM/Cohort), or fulfillment monitoring.
- **Reactive Inventory Planning:** Severe March demand surges (+110% to +195% MoM) caused recurring stock-out risk without quantitative forecasting.

### 1.2 The Solution
**Team Aura Farmers** engineered an end-to-end **Medallion Data Platform (Bronze → Silver → Gold)** that unifies **Category A (Automated Order Ingestion)**, **Category B (Executive Power BI Analytics)**, and **Category C (Q2 2026 Demand Forecasting & Commercial Strategy)**.

| Total Revenue Tracked | Orders Processed | Units Sold | Mar 2026 Email ETL | Gold Fact Grain |
| :---: | :---: | :---: | :---: | :---: |
| **109B VND** | **3,000+** | **72,000 units** | **1,132 / 1,132 (100%)** | **25,754 rows** (`gold_fact_sales`) |

> [!IMPORTANT]
> **Strategic Business Outcomes**
> - **100% Automated Order Ingestion:** Eliminates manual ERP data entry across all **1,132 March 2026 email/PDF orders** with 0 errors and idempotent upsert safeguards.
> - **99.9% Geographic Standardization:** Silver-layer address geocoding resolves 797/798 dealers into **34 standardized provinces**, exposing a **5.5% Southern Vietnam distribution gap**.
> - **Proactive Retention & Inventory Strategy:** Pure-DAX RFM and Cohort models flag **280 At-Risk dealers** (threatening 15–20% revenue) and size **Q2 2026 demand at ~65–75B VND**.

---

## 2. Repository Structure

```text
DataExplorers2026V2-Aura-Farmers/
├── README.md                                        # Master project documentation (English)
├── README_ENGLISH.md                                # English documentation mirror
├── requirements.txt                                 # Global Python dependencies
├── Report_AuraFarmers_DataExplorersV2.pdf           # Complete final competition deck (PDF)
├── DataExplorers2026 - Round 2 Prompt.pdf           # Competition case brief
├── assets/
│   └── banner.png                                   # Editorial README hero banner
├── A. Automated Order Processing/                   # 1. AIRFLOW ETL & MEDALLION WAREHOUSE
│   ├── README.md                                    # Category A architecture & operations guide
│   ├── tnbike_database_schema.md                    # Full database schema, ERD & data dictionary
│   ├── docker-compose.yml                           # 5-service stack (Airflow 2.8.1 + PostgreSQL 13)
│   ├── dockerfile.airflow                           # Custom Airflow worker image
│   ├── requirements.txt                             # ETL Python dependencies
│   ├── airflow/dags/
│   │   └── email_pipeline_dag.py                    # Dynamic Task Mapping DAG (8 parallel tasks)
│   ├── init-scripts/                                # 01–05 DDL, seed data & Silver/Gold SQL
│   └── src/                                         # Core Python ETL modules
│       ├── extract.py                               # MIME RFC 2047 decoder & pdfplumber parser
│       ├── validators.py                            # Formula, email-total & product-master checks
│       ├── loaders.py                               # Idempotent upsert & email_log auditing
│       ├── router.py                                # processed/ vs failed/ routing & cleanup
│       ├── silver.py                                # Dealer & province geographic standardization
│       └── warehouse.py                             # Gold fact table refresh routines
├── B. Dashboards and Insights/                      # 2. POWER BI SUITE & BUSINESS INSIGHTS
│   ├── README.md                                    # Category B dashboard overview & KPI guide
│   ├── dashboard/                                   # Power BI workbook & high-res exports
│   │   ├── PowerBIDashboard.pbix                    # Interactive 6-page Power BI workbook
│   │   ├── Executive_Business_Overview.jpg          # Page 1: Executive KPIs & ETL funnel
│   │   ├── Time_Series_Analysis.jpg                 # Page 2: MoM/YoY trends & peak heatmap
│   │   ├── Product_Analysis.jpg                     # Page 3: Product mix, BCG Matrix & colors
│   │   ├── Dealer_Analysis.jpg                      # Page 4: Pure-DAX RFM, Pareto & Cohort
│   │   ├── Geographic_Analysis.jpg                  # Page 5: Regional/provincial heatmap
│   │   └── Operational_Status.jpg                   # Page 6: March 2026 ETL monitoring
│   └── docs/
│       ├── Technical_Report_Category_B.md           # Full data model, DAX & methodology report
│       └── Insights.md                              # 6 structured business insights
├── C. Demand Forecasting and Strategy/              # 3. ML FORECASTING & Q2 STRATEGY
│   ├── README.md                                    # Category C forecasting & strategy guide
│   ├── Part_3.ipynb                                 # Feature engineering, GBR forecasting & churn
│   └── requirements.txt                             # Notebook dependencies
└── Data/                                            # 13 Bronze, Silver & Gold CSV exports
    ├── README.md                                    # Complete table & column data dictionary
    └── gold_fact_sales.csv                          # 25,754-row Gold analytical fact table
```

---

## 3. Medallion Data Engineering Pipeline

### 3.1 End-to-End Architecture

```mermaid
flowchart TD
    subgraph Ingest["CATEGORY A · AUTOMATED ORDER INGESTION (AIRFLOW + DOCKER)"]
        EML["1,132 .eml Emails + PDFs<br/>(maildata/incoming/)"]
        Extract["extract.py<br/>(MIME RFC 2047 + pdfplumber)"]
        Validate["validators.py<br/>(qty x price = total, Product Master)"]
        Route["router.py<br/>(processed/ vs failed/ + email_log)"]
    end

    subgraph Medallion["POSTGRESQL 13 · MEDALLION DATA WAREHOUSE"]
        Bronze[("Bronze Layer<br/>sales_order, order_line, email_log")]
        Silver[("Silver Layer<br/>silver_customer_geo (797/798), silver_province (34)")]
        Gold[("Gold Layer<br/>gold_fact_sales (25,754 rows)")]
    end

    subgraph Analytics["CATEGORY B & C · BI & FORECASTING"]
        PBI["6 Power BI Dashboards<br/>(RFM, Cohort, BCG, Heatmap)"]
        Forecast["Part_3.ipynb<br/>(Q2 2026 Forecast ~65-75B VND)"]
        Strategy["6-Action Strategic Matrix<br/>(Report_AuraFarmers_DataExplorersV2.pdf)"]
    end

    EML --> Extract --> Validate
    Validate --> Bronze
    Validate --> Route
    Bronze --> Silver --> Gold
    Gold --> PBI
    Gold --> Forecast --> Strategy
```

| Medallion Layer | Key Tables | Volume | Purpose |
| :--- | :--- | :---: | :--- |
| **Bronze (Raw)** | `sales_order`, `order_line`, `customer`, `product`, `email_log` | 2,759 orders · 25,754 lines | Raw ERP history + idempotent Mar 2026 email ingestion |
| **Silver (Cleansed)** | `silver_province`, `silver_customer_geo` | 34 provinces · 797/798 dealers | Deduplicated provinces and high-confidence address geocoding |
| **Gold (Curated)** | `gold_fact_sales` | 25,754 rows | Single denormalized analytical source powering all 6 dashboards & ML |

### 3.2 Category A — Automated Order Ingestion Pipeline

The **`email_order_pipeline`** Airflow DAG leverages **Dynamic Task Mapping** to process up to **8 emails concurrently**:

```mermaid
flowchart LR
    List["list_eml_files"] --> Map["process_single_email<br/>(x8 parallel mapped tasks)"]
    Map --> Sum["summarize_results"]
    Sum --> Sil["run_silver_layer"]
    Sil --> Fact["refresh_fact_sales"]
    Fact --> Gold["refresh_gold_fact_sales"]
```

| Module (`A. Automated Order Processing/src/`) | Responsibility |
| :--- | :--- |
| `extract.py` | Decode MIME headers (RFC 2047), extract PDF attachments, and parse structured order tables via `pdfplumber` |
| `validators.py` | Validate required fields, reconcile `quantity × unit_price = line_total`, and cross-check totals against `product` master |
| `loaders.py` | Execute idempotent `sales_order` upserts, replace `order_line` records, and log processing audit status to `email_log` |
| `router.py` | Route processed `.eml` files into `processed/` or `failed/` directories and clean up temporary PDF artifacts |
| `silver.py` / `warehouse.py` | Refresh Silver geographic normalization and rebuild `gold_fact_sales` for downstream BI consumption |

---

## 4. Power BI Executive Dashboard Suite

> [!NOTE]
> **Discontinuous Time-Series Engineering:** Because source records span Q1 2025 and Q1 2026 only, standard continuous Date Tables and `PREVIOUSMONTH()` create 9 empty gap months. All DAX measures use categorical `YearMonth_Label` sorted by integer `YearMonth_Sort` with `FILTER`-based integer comparisons to guarantee exact MoM/YoY calculations.

### 4.1 6-Page Business Intelligence Gallery (`gold_fact_sales`)

<div align="center">
  <table>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Executive_Business_Overview.jpg" alt="Executive Business Overview" width="100%"/>
        <br/><sub><b>1. Executive Overview:</b> 109B VND · 3K+ orders · 72K units · 807 dealers</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Time_Series_Analysis.jpg" alt="Time-Series Analysis" width="100%"/>
        <br/><sub><b>2. Time-Series Analysis:</b> MoM & YoY trends + peak-week heatmap</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Product_Analysis.jpg" alt="Product Analysis" width="100%"/>
        <br/><sub><b>3. Product Analysis:</b> Revenue mix, BCG Matrix & color heatmap</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Dealer_Analysis.jpg" alt="Dealer Analysis" width="100%"/>
        <br/><sub><b>4. Dealer Analysis:</b> Pure-DAX RFM, Pareto & Cohort Retention</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Geographic_Analysis.jpg" alt="Geographic Analysis" width="100%"/>
        <br/><sub><b>5. Geographic Analysis:</b> Provincial/regional heatmap & YoY growth</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20and%20Insights/dashboard/Operational_Status.jpg" alt="Operational Status" width="100%"/>
        <br/><sub><b>6. Operational Status:</b> ETL pipeline & 1,132 emails (100% success)</sub>
      </td>
    </tr>
  </table>
</div>

### 4.2 Executive KPI Governance Matrix

| KPI Pillar | Core Metric | Q1 2026 Actual | Q2 2026 Target |
| :--- | :--- | :---: | :---: |
| **Volume** | Total Units / Order Count | 72K / 3K+ | 80K / 3,300 |
| **Revenue** | Total Revenue / Avg Revenue per Dealer | 109B / 137M VND | 120B / 150M VND |
| **Growth** | Q1 YoY Growth (Standard Bikes) | +148% | Sustain >100% |
| **Portfolio Mix** | Standard Bikes Revenue Share | 70.15% | ≤ 68% |
| **Dealer Health** | Champions / At-Risk Dealers | 41 (5%) / 280 (35%) | 20+ / ≤ 250 |
| **Operations** | Automated Email ETL Success Rate | 100% | ≥ 98% |

---

## 5. Business Insights & Commercial Impact

| # | Insight | Quantitative Finding | Strategic Action |
| :---: | :--- | :--- | :--- |
| **1** | **Predictable March Seasonality** | Mar 2026 hit **40.8B VND (+110% MoM, +119% YoY)**, peaking in Weeks 10–13 across both years | Ramp production in January; stage full inventory before Week 8 |
| **2** | **High Revenue Concentration** | Top 20% (~159 dealers) drive **68% of revenue**; **280 At-Risk dealers** threaten 15–20% revenue | Launch loyalty tiers + direct outbound outreach to all 280 At-Risk dealers |
| **3** | **Underpenetrated Southern Market** | South accounts for just **5.5% (~6B VND)** vs. Hanoi's **37.6% (41.1B VND)**; HCMC ranks 7th | Open 5 new HCMC dealers in Q2 2026; target 10% Southern share by year-end |
| **4** | **Sport Bikes Losing Share** | Aluminum (**-65% YoY**) & Steel (**-38% YoY**) sport bikes are the only declining segments (BCG Dogs) | Audit pricing/product competitiveness; rationalize slow-moving SKUs |
| **5** | **Stronger 2026 Dealer Cohorts** | Cohort `2026-M01` reached **74.5%** M+2 retention vs. **45.7%** for `2025-M01` | Standardize Q1 2026 onboarding playbook; enforce ≥70% M+2 KPI |
| **6** | **Quang Ngai ~11× Breakout** | Fastest-growing province nationwide (~11× YoY), ahead of Ha Tinh (~4×) and Quang Ninh (~3.5×) | Replicate Quang Ngai channel playbook across Binh Dinh & Quang Nam |

---

## 6. Demand Forecasting & Q2 2026 Strategic Roadmap

**Projected Q2 2026 Total Revenue: `~65–75B VND`** *(modeled in `C. Demand Forecasting and Strategy/Part_3.ipynb`)*

| Product Group | Q1 2026 Actual (B VND) | Q2 2026 Forecast (B VND) | Projected Share |
| :--- | :---: | :---: | :---: |
| **Standard / City Bikes** | 43.06 | ~42 – 49 | ~54% |
| **Kids Bikes – Group 1** | 9.21 | ~8 – 10 | ~11% |
| **Steel Sport Bikes** | 2.97 | ~3 – 4 | ~4% |
| **Aluminum Sport Bikes** | 1.94 | ~1.5 – 2.5 | ~2% |
| **Kids Bikes – Group 2** | 2.20 | ~2 – 3 | ~3% |

### 6-Action Strategic Priority Matrix

| # | Priority Initiative | Target KPI |
| :---: | :--- | :--- |
| **1** | Stage Q3 inventory starting in June | Zero stock-outs across top 5 lines in Mar 2027 |
| **2** | Reactivate 100 *At-Risk* dealers in early Q2 | Active dealers ≥ 450 by end of Q2 2026 |
| **3** | Expand Central Vietnam (Nghe An, Ha Tinh, Quang Ninh) | +20 Central-region dealers in Q2 |
| **4** | Scale *Stars* models (GN 06-24 2.0, Women's, Bunny 16) | *Stars* reach 35% of total revenue |
| **5** | Rationalize color catalog to 15 core colors | Reduce inventory holding cost by 15% |
| **6** | Phase out *BCG Dogs* declining >80% | Reallocate manufacturing capacity to *Stars* |

---

## 7. Execution & Installation Guide

### 7.1 Clone Repository & Run ETL Stack (Category A — Docker & Airflow)

```bash
git clone https://github.com/Faewon/DataExplorers2026V2-Aura-Farmers.git
cd "DataExplorers2026V2-Aura-Farmers/A. Automated Order Processing"

# Place .eml files into maildata/incoming/, then launch the 5-service stack
docker compose up -d

# Trigger the automated order ingestion DAG
airflow dags trigger email_order_pipeline

# Verify 100% ingestion in PostgreSQL
psql -U postgres -d tnbike -c "SELECT COUNT(*) FROM email_log WHERE processing_status = 'Success';"
```

### 7.2 Run Demand Forecasting & Churn Notebook (Category C)

```bash
cd "C. Demand Forecasting and Strategy"
python3 -m pip install -r requirements.txt
jupyter notebook Part_3.ipynb
```

---

## 8. Documentation Hub & Acknowledgments

| Document | Scope |
| :--- | :--- |
| [Category A: Automated Order Processing](A.%20Automated%20Order%20Processing/README.md) | Apache Airflow DAG, MIME/PDF extraction, validation, and Docker setup |
| [Category B: Power BI Dashboards](B.%20Dashboards%20and%20Insights/README.md) | 6-page BI suite overview, KPIs, and interactive dashboard navigation |
| [Category C: Demand Forecasting & Strategy](C.%20Demand%20Forecasting%20and%20Strategy/README.md) | Q2 2026 forecasting methodology, color trends, and dealer churn scoring |
| [Data Dictionary (`Data/README.md`)](Data/README.md) | Full schema & column documentation for all 13 Bronze, Silver, and Gold CSV exports |
| [Database Schema (`tnbike_database_schema.md`)](A.%20Automated%20Order%20Processing/tnbike_database_schema.md) | Star schema, ERD, analytical views, triggers, and PostgreSQL setup |
| [Category B Technical Report](B.%20Dashboards%20and%20Insights/docs/Technical_Report_Category_B.md) | Power BI data model, pure-DAX RFM/Cohort engineering, and discontinuous time-series handling |
| [6 Business Insights](B.%20Dashboards%20and%20Insights/docs/Insights.md) | Detailed *Finding → Implication → Recommendation* breakdown |
| [Final Competition Report (PDF)](Report_AuraFarmers_DataExplorersV2.pdf) | Complete Team Aura Farmers presentation deck — **3rd Prize, Data Explorers 2026 Round 2** |
