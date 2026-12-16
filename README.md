<div align="center">

<img src="assets/banner.png" alt="Thong Nhat Bike — Data Explorers 2026 Banner" width="100%"/>

# Thong Nhat Bike — Data Explorers 2026 (Round 2)

**End-to-End Data Platform: Automated Order Ingestion, Medallion Warehouse, Power BI & Demand Forecasting**

*Automated processing of 1,132/1,132 Email/PDF orders via Apache Airflow & PostgreSQL, unifying 25,754 Gold Fact Sales rows across 6 Power BI Dashboards and Q2 2026 commercial strategy.*

<br/>

<p align="center">
  <a href="https://github.com/Faewon/DataExplorers2026V2-Aura-Farmers"><img src="https://img.shields.io/badge/Data%20Explorers%202026-3rd%20Prize%20%C2%B7%20Aura%20Farmers-059669.svg?style=for-the-badge" alt="Aura Farmers 3rd Prize"/></a>
  <a href="https://airflow.apache.org/"><img src="https://img.shields.io/badge/Orchestration-Airflow%202.8.1-017CEE.svg?style=for-the-badge&logo=apacheairflow&logoColor=white" alt="Apache Airflow"/></a>
  <a href="https://www.postgresql.org/"><img src="https://img.shields.io/badge/Warehouse-PostgreSQL%2013%20Medallion-4169E1.svg?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL"/></a>
  <a href="https://powerbi.microsoft.com/"><img src="https://img.shields.io/badge/BI-6%20Power%20BI%20Dashboards-F2C811.svg?style=for-the-badge&logo=powerbi&logoColor=black" alt="Power BI"/></a>
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/Infra-Docker%20Compose-2496ED.svg?style=for-the-badge&logo=docker&logoColor=white" alt="Docker Compose"/></a>
  <a href="README_ENGLISH.md"><img src="https://img.shields.io/badge/Language-English%20Primary-475569.svg?style=for-the-badge" alt="English Primary"/></a>
</p>

[Overview](#project-overview) •
[Medallion Architecture](#system-architecture) •
[Category A: ETL](#category-a--automated-order-processing) •
[Category B: Dashboards](#category-b--dashboards--insights) •
[Category C: Forecast](#category-c--demand-forecasting--strategy) •
[Setup](#setup--operations-guide) •
[Documentation](#documentation-hub)

</div>

---

> [!IMPORTANT]
> **BUSINESS CHALLENGE — THONG NHAT BICYCLE COMPANY (THONG NHAT BIKE)**
>
> As a large-scale B2B bicycle manufacturer and distributor managing **200+ SKUs**, **5 product groups**, and a nationwide network of **798 dealers**, Thong Nhat Bike previously lacked management dashboards, automated demand forecasting, and automated ERP order entry—requiring all email orders to be keyed in manually.
>
> **Team Aura Farmers** engineered an end-to-end **Medallion Data Platform (Bronze → Silver → Gold)** solving all three pillars: **Automated Operations (A)**, **Executive Business Intelligence (B)**, and **Q2 2026 Demand Forecasting & Strategy (C)**.

> [!NOTE]
> **Technical Note on Discontinuous Time Series:** The dataset contains a gap between Q1 2025 and Q1 2026. All Power BI measures use categorical `YearMonth_Label` (text) sorted by `YearMonth_Sort` (integer) rather than `PREVIOUSMONTH()` to guarantee accurate chronological axes and MoM/YoY comparisons.

---

## Project Overview

### Overall Operational Metrics (Jan 2025 – Mar 2026)

| Metric | Value | Notes |
| :--- | :--- | :--- |
| **Total Revenue** | **109B VND** | Across 200+ SKUs nationwide |
| **Total Orders** | **3,000+** | Historical records + automated Mar 2026 orders |
| **Units Sold** | **72,000 units** | Across 5 core product groups |
| **Active Dealers** | **807** | Geographic standardization for 797/798 dealers |
| **Mar 2026 Emails Processed** | **1,132 / 1,132 (100%)** | 0 errors; 100% validation pass rate |

### Core Capabilities Matrix

| A · ERP Order Automation (ETL) | B · Medallion Warehouse | B · 6 Power BI Dashboards | C · Forecast & Strategy |
| :--- | :--- | :--- | :--- |
| • Apache Airflow 2.8.1 (8 parallel tasks)<br/>• MIME `.eml` decoding + PDF parsing (`pdfplumber`)<br/>• Formula & product-master validation<br/>• Idempotent upsert + auto-routing | • **Bronze:** Raw PostgreSQL 13 tables<br/>• **Silver:** 797/798 dealers & 34 provinces<br/>• **Gold:** `gold_fact_sales` (25,754 rows)<br/>• 5-service Docker Compose stack | • Executive Overview & Time-Series<br/>• Product BCG Matrix & Color Heatmap<br/>• Dealer RFM, Pareto & Cohort Retention<br/>• Geographic Heatmap & ETL Status | • Q2 2026 Forecast: **~65–75B VND**<br/>• 6-Action Strategic Priority Matrix<br/>• Reactivate 100 *At Risk* dealers<br/>• Rationalize catalog to 15 core colors |

---

## System Architecture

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

---

## Category A — Automated Order Processing

The **`email_order_pipeline`** DAG processes up to **8 mapped tasks in parallel** (Dynamic Task Mapping) in Apache Airflow:

```mermaid
flowchart LR
    List["list_eml_files"] --> Map["process_single_email<br/>(x8 parallel mapped tasks)"]
    Map --> Sum["summarize_results"]
    Sum --> Sil["run_silver_layer"]
    Sil --> Fact["refresh_fact_sales"]
    Fact --> Gold["refresh_gold_fact_sales"]
```

| Module (`A. Xử lý đơn hàng tự động/src/`) | Responsibility |
| :--- | :--- |
| `extract.py` | Decode MIME headers (RFC 2047), extract PDF attachments, and parse line-item tables via `pdfplumber` |
| `validators.py` | Validate required fields, reconcile `qty × price = total`, cross-check email body totals and `product` master |
| `loaders.py` | Idempotent `sales_order` upsert, `order_line` replacement, and processing audit logging to `email_log` |
| `router.py` | Route source files to `processed/` or `failed/` and clean up temporary PDF artifacts |
| `silver.py` / `warehouse.py` | Standardize dealer/province geography (Silver) and refresh `gold_fact_sales` (Gold) |

---

## Category B — Dashboards & Insights

### 6 Core Business Insights

| # | Insight | Quantitative Finding & Strategic Implication |
| :---: | :--- | :--- |
| **1** | **Predictable March Seasonality** | Mar 2026 reached **40.8B VND (+110% MoM)**, repeating a 2-year seasonal cycle → ramp inventory starting in January. |
| **2** | **High Revenue Concentration Risk** | Top 20% (~159 dealers) drive **68% of revenue**; **280 At Risk dealers** threaten 15–20% of revenue. |
| **3** | **Underpenetrated Southern Market** | South accounts for only **5.5% (~6B VND)**, with HCMC ranking 7th → largest nationwide expansion opportunity. |
| **4** | **Sport Bikes Losing Market Share** | Aluminum **-65% YoY** and Steel **-38% YoY** despite **+120%** overall market growth. |
| **5** | **Stronger 2026 Dealer Cohorts** | Cohort `2026-M01` achieved **74.5%** M+2 retention vs. **45.7%** for `2025-M01`. |
| **6** | **Quang Ngai ~11× Breakout** | Fastest-growing province nationwide → replicate the playbook across Binh Dinh and Quang Nam. |

### 6-Page Power BI Dashboard Suite (`gold_fact_sales`)

<div align="center">
  <table>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/T%E1%BB%95ng%20Quan%20Kinh%20Doanh.jpg" alt="Executive Business Overview" width="100%"/>
        <br/><sub><b>1. Executive Overview:</b> 109B VND · 3K+ orders · 72K units · 807 dealers</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20Th%E1%BB%9Di%20GIan.jpg" alt="Time-Series Analysis" width="100%"/>
        <br/><sub><b>2. Time-Series Analysis:</b> MoM & YoY trends by product group</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20S%E1%BA%A3n%20Ph%E1%BA%A9m.jpg" alt="Product Analysis" width="100%"/>
        <br/><sub><b>3. Product Analysis:</b> Revenue mix, BCG Matrix & color heatmap</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20%C4%90%E1%BA%A1i%20L%C3%BD.jpg" alt="Dealer Analysis" width="100%"/>
        <br/><sub><b>4. Dealer Analysis:</b> RFM Segmentation, Pareto & Cohort Retention</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20%C4%90%E1%BB%8Ba%20L%C3%BD.jpg" alt="Geographic Analysis" width="100%"/>
        <br/><sub><b>5. Geographic Analysis:</b> Provincial/regional heatmap & YoY growth</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Tr%E1%BA%A1ng%20Th%C3%A1i%20V%E1%BA%ADn%20H%C3%A0nh.jpg" alt="Operational Status" width="100%"/>
        <br/><sub><b>6. Operational Status:</b> ETL pipeline & 1,132 emails (100% success)</sub>
      </td>
    </tr>
  </table>
</div>

---

## Category C — Demand Forecasting & Strategy

**Projected Q2 2026 Total Revenue: `~65–75B VND`** *(Q2 Management Targets: 120B VND · 80K units · Standard Bikes ≤68% · At Risk ≤250 dealers)*

| Product Group | Q1 2026 (B VND) | Q2 2026 Forecast (B VND) | Share |
| :--- | :---: | :---: | :---: |
| **Standard / City Bikes** | 43.06 | ~42 – 49 | ~54% |
| **Kids Bikes – Group 1** | 9.21 | ~8 – 10 | ~11% |
| **Steel Sport Bikes** | 2.97 | ~3 – 4 | ~4% |
| **Aluminum Sport Bikes** | 1.94 | ~1.5 – 2.5 | ~2% |
| **Kids Bikes – Group 2** | 2.20 | ~2 – 3 | ~3% |

### 6-Action Strategic Priority Matrix

| # | Strategic Action | Target KPI |
| :---: | :--- | :--- |
| **1** | Stage Q3 inventory starting in June | Zero stock-outs across top 5 lines in Mar 2027 |
| **2** | Reactivate 100 *At Risk* dealers in early Q2 | Active dealers ≥ 450 by end of Q2 2026 |
| **3** | Expand Central Vietnam: Nghe An, Ha Tinh, Quang Ninh | +20 Central-region dealers in Q2 |
| **4** | Scale *Stars* lines (GN 06-24 2.0, Women's, Bunny 16) | *Stars* reach 35% of total revenue |
| **5** | Rationalize color catalog to 15 core colors | Reduce inventory holding cost by 15% |
| **6** | Phase out *BCG Dogs* declining >80% | Reallocate production capacity to *Stars* |

---

## Setup & Operations Guide

### 1. Run the ETL Pipeline (Category A — Docker & Airflow)

```bash
git clone https://github.com/Faewon/DataExplorers2026V2-Aura-Farmers.git
cd "DataExplorers2026V2-Aura-Farmers/A. Xử lý đơn hàng tự động"

# Place .eml files into maildata/incoming/, then launch the 5-service stack
docker compose up -d

# Trigger the automated order ingestion DAG
airflow dags trigger email_order_pipeline

# Verify ingestion results in PostgreSQL
psql -U postgres -d tnbike -c "SELECT COUNT(*) FROM email_log WHERE status='success';"
```

### 2. Run the Demand Forecasting Notebook (Category C)

```bash
cd "C. Dự báo nhu cầu và Chiến lược"
python3 -m pip install -r requirements.txt
jupyter notebook Part_3.ipynb
```

---

## Directory Structure

```text
DataExplorers2026V2-Aura-Farmers/
|-- assets/
|   `-- banner.png                            # README hero banner
|-- A. Xử lý đơn hàng tự động/
|   |-- airflow/dags/email_pipeline_dag.py    # Primary Airflow DAG (8 parallel mapped tasks)
|   |-- init-scripts/                         # 01-05 SQL scripts for Bronze, Silver, Gold layers
|   |-- src/                                  # extract, validators, loaders, router, silver, warehouse
|   |-- docker-compose.yml                    # 5-service stack (Airflow + PostgreSQL 13)
|   `-- tnbike_database_schema.md             # Full database schema & data dictionary (English)
|-- B. Dashboards và Insights/
|   |-- dashboard/                            # PowerBIDashboard.pbix + 6 exported dashboard visuals
|   `-- docs/                                 # BaoCaoKyThuat_HangMucB.md & Insights.md (English)
|-- C. Dự báo nhu cầu và Chiến lược/
|   |-- Part_3.ipynb                          # Q2 2026 demand forecasting & strategy notebook
|   `-- requirements.txt
|-- Data/                                     # 13 source, Silver & Gold CSV exports + README.md
|-- README.md                                 # Primary Documentation (English)
|-- README_ENGLISH.md                         # English Documentation Mirror
`-- Report_AuraFarmers_DataExplorersV2.pdf    # Complete Final Presentation Report (PDF)
```

---

## Documentation Hub

| Document | Description |
| :--- | :--- |
| [Category A: Automated ETL Pipeline](A.%20X%E1%BB%AD%20l%C3%BD%20%C4%91%C6%A1n%20h%C3%A0ng%20t%E1%BB%B1%20%C4%91%E1%BB%99ng/README.md) | Apache Airflow DAG, MIME/PDF extraction, validation, and Docker setup |
| [Category B: Power BI Dashboards](B.%20Dashboards%20v%C3%A0%20Insights/README.md) | 6-page BI dashboard overview, KPIs, and navigation |
| [Category C: Demand Forecasting](C.%20D%E1%BB%B1%20b%C3%A1o%20nhu%20c%E1%BA%A7u%20v%C3%A0%20Chi%E1%BA%BFn%20l%C6%B0%E1%BB%A3c/README.md) | Q2 2026 demand forecast methodology and strategic roadmap |
| [Data Dictionary](Data/README.md) | Complete table & column reference for all 13 Bronze, Silver, and Gold CSV exports |
| [Database Schema](A.%20X%E1%BB%AD%20l%C3%BD%20%C4%91%C6%A1n%20h%C3%A0ng%20t%E1%BB%B1%20%C4%91%E1%BB%99ng/tnbike_database_schema.md) | Bronze, Silver (`silver_customer_geo`, `silver_province`), and Gold (`gold_fact_sales`) schemas |
| [Category B Technical Report](B.%20Dashboards%20v%C3%A0%20Insights/docs/BaoCaoKyThuat_HangMucB.md) | Power BI data model, pure-DAX RFM/Cohort measures, and discontinuous time-series handling |
| [6 Business Insights](B.%20Dashboards%20v%C3%A0%20Insights/docs/Insights.md) | Deep dive into seasonality, dealer concentration, geography, and product portfolio |
| [Final Competition Report (PDF)](Report_AuraFarmers_DataExplorersV2.pdf) | Full Team Aura Farmers submission deck — Data Explorers 2026 Round 2 |
