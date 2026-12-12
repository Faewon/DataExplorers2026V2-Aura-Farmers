# Technical Report – Category B
## Power BI Business Intelligence System – Thong Nhat Bike

---

## 1. SYSTEM OVERVIEW

### 1.1 Business Context & Problem Statement

Thong Nhat Bike is a B2B bicycle manufacturer and distributor managing 200+ SKUs across a nationwide network of 798 dealers. Previously, the business lacked management dashboards, automated demand forecasting, and early-warning signals for dealer churn.

Category B delivers a multi-dimensional Business Intelligence suite in Power BI directly integrated with March 2026 order data from the Category A automated pipeline, answering all four core analytical pillars: Time, Product, Dealer, and Geography.

### 1.2 Data Scope

| Metric | Value |
|---|---|
| Primary Data Source | `gold_fact_sales` (Gold Layer – Medallion Architecture) |
| Supporting Tables | `email_log` (Dashboard 6), `silver_province` (geography) |
| Time Span | Jan 2025 – Mar 2026 |
| Total Revenue | **109B VND** |
| Total Orders | **3,000+ orders** |
| Total Units Sold | **72,000 units** |
| Active Dealers | **807 dealers** |
| Incremental Category A Data | **1,132 Mar 2026 orders** (100% processing success rate) |

### 1.3 Three-Tier Medallion Data Architecture

Data is organized across three progressive quality layers:

- **Bronze:** Raw PostgreSQL transactional tables — `sales_order`, `order_line`, `customer`, `product`, `product_line`, `product_group`
- **Silver:** Geographically standardized tables — `silver_province`, `silver_customer_geo`
- **Gold:** Integrated denormalized fact table — `gold_fact_sales` (25,754 transaction rows)

`gold_fact_sales` serves as the single source of truth across all 6 dashboards, pre-integrating time, product, dealer, and geography attributes for fast Power BI queries without complex runtime joins.

### 1.4 Handling Discontinuous Time-Series Data

Because the dataset covers Q1 2025 and Q1 2026 only, using a standard continuous Date Table or Power BI's built-in `PREVIOUSMONTH()` function produces 9 empty gap months on the X-axis and breaks period-over-period comparisons.

To solve this, we created a categorical text column `YearMonth_Label` (e.g., `"2025-T1"`) sorted by an integer key `YearMonth_Sort` (e.g., `202501`). The X-axis displays exactly the 6 active periods in chronological order, and all DAX time-intelligence measures use `FILTER` with integer comparisons instead of `PREVIOUSMONTH()`.

### 1.5 Core KPI Framework

Six KPI groups were defined, calculated, and benchmarked against Q2 2026 targets:

| KPI Group | Metric | Q1 2026 Actual | Q2 2026 Target |
|---|---|---|---|
| Volume | Total Units / Order Count | 72K / 3K | 80K / 3,300 |
| Revenue | Total Revenue / Avg Revenue per Dealer | 109B / 137M VND | 120B / 150M VND |
| Growth | Q1 YoY (Standard Bikes) | +148% | Sustain >100% |
| Product Mix | Standard Bikes Revenue Share | 70.15% | ≤68% |
| Dealer Health | Champions / At Risk | 41 (5%) / 280 (35%) | 20+ / ≤250 |
| Operational Efficiency | Email Processing Success Rate | 100% | ≥98% |

---

## 2. DASHBOARD 1 – EXECUTIVE BUSINESS OVERVIEW

Answers: *"What is the overall business performance and the operational status of March 2026 order ingestion?"*

### 2.1 Top-Line KPIs

Four headline KPI cards anchor the executive view: **109B VND** total revenue, **3,000+** orders, **72,000** units sold, and **807** active dealers.

### 2.2 Category A Pipeline Integration

Dashboard 1 surfaces live March 2026 ingestion metrics directly from Category A:

| Pipeline Stage | Result |
|---|---|
| Emails received | 1,132 |
| Parsed successfully | 1,132 (100%) |
| Loaded to database | 1,132 (100%) |
| Valid order lines | 1,132 (100%) |

The Category A ETL pipeline achieved a 100% success rate—all 1,132 March 2026 orders flowed seamlessly into downstream BI analytics with zero errors.

---

## 3. DASHBOARD 2 – TIME-SERIES ANALYSIS

Answers: *"How are sales trending over time? When is peak season? How much did Q1 2026 grow YoY?"*

### 3.1 Monthly Revenue Trend

| Month | Revenue | MoM Growth |
|---|---|---|
| 2025-M01 | 3.2B VND | – |
| 2025-M02 | 6.3B VND | +97% |
| 2025-M03 | 18.6B VND | **+195%** |
| 2026-M01 | 21.1B VND | – |
| 2026-M02 | 19.4B VND | -8% |
| 2026-M03 | 40.8B VND | **+110%** |

March is consistently the peak month across both years, confirming a strong seasonal cycle.

### 3.2 Year-over-Year Comparison (Q1 2025 vs. Q1 2026)

| Product Group | Q1 2025 | Q1 2026 | YoY |
|---|---|---|---|
| Standard / City Bikes | 17B VND | 42B VND | **+148%** |
| Kids Bikes – Group 1 | 4B VND | 8.2B VND | +104% |
| Kids Bikes – Group 2 | 2B VND | 4B VND | +93% |
| Steel Sport Bikes | 3B VND | 2B VND | **-38%** ⚠️ |
| Aluminum Sport Bikes | 2B VND | 1B VND | **-65%** ⚠️ |

While overall demand expanded rapidly in Q1 2026, both sport-bike lines contracted sharply and warrant immediate root-cause investigation.

### 3.3 Peak Season Heatmap

A Heatmap Matrix (`fiscal_month × week_of_year`) highlights **Weeks 10–13** (second half of March) as the peak demand window—aligning with pre-summer and student purchases. Inventory should be fully staged before Week 8 each year.

### 3.4 Growth Velocity by Product Group

A 5-line multi-series chart shows Standard Bikes consistently leading MoM growth, while Sport Bikes have trended downward since February 2025.

---

## 4. DASHBOARD 3 – PRODUCT ANALYSIS

Answers: *"Which product groups lead? Which lines grow fastest? Which colors dominate? Which models are Stars, Cash Cows, or Dogs?"*

### 4.1 Level 1 – 5 Product Groups

| Group | Revenue | Units | Avg Unit Price | Share |
|---|---|---|---|---|
| Standard / City Bikes | 59.0B VND | 39,682 | 1,487,727 VND | **70.15%** |
| Kids Bikes – Group 1 | 12.2B VND | 9,805 | 1,249,980 VND | 11.17% |
| Kids Bikes – Group 2 | 5.6B VND | 6,204 | 912,189 VND | 5.09% |
| Steel Sport Bikes | 4.2B VND | 2,277 | 1,820,597 VND | 3.87% |
| Aluminum Sport Bikes | 3.1B VND | 1,144 | 2,640,740 VND | 2.82% |

Standard Bikes account for 70.15% of total revenue—indicating high portfolio concentration in a single segment.

### 4.2 Level 2 – Top Product Lines

**Xe New 26** (~20B VND) and **Xe New 24** (~12B VND) lead revenue by a wide margin. The top 5 fastest-growing lines (Q1 YoY) are ranked via `Line_YoY_Growth`, filtering out newly launched 2026 models with no 2025 baseline.

### 4.3 Level 3 – Dominant Colors

A conditional-formatting Heatmap Matrix (`line_name × color`) shows **Batman** and **Café/Brown** dominating across most lines, while long-tail colors appear in only 1–2 lines with minimal volume—pointing to clear inventory rationalization opportunities.

### 4.4 BCG Matrix

A Scatter Chart (X = market share, Y = YoY growth, Size = revenue) classifies all 77 product lines into 4 strategic quadrants:

| BCG Quadrant | Representative Lines | Strategic Action |
|---|---|---|
| **Stars** | Xe New 26, Xe New 24 | Invest heavily and scale production |
| **Cash Cows** | Legacy Standard Bikes | Maintain volume and optimize cost |
| **Question Marks** | Newer Kids Bikes | Monitor closely; selective investment |
| **Dogs** | Aluminum & Steel Sport Bikes | Evaluate SKU rationalization / EOL |

---

## 5. DASHBOARD 4 – DEALER ANALYSIS

Answers: *"Which dealers perform best? How much revenue comes from the top 20%? Who is at churn risk? Which cohorts retain best?"*

### 5.1 RFM Segmentation

RFM segmentation was implemented purely in DAX with no external Python dependency. `RFM_Table` computes three metrics per dealer anchored to **March 28, 2026**:

- **Recency:** Days since last order
- **Frequency:** Distinct order count
- **Monetary:** Cumulative purchase value

Each dimension is scored 1–5 via Calculated Columns and grouped into 5 segments based on `RFM_Total`:

| Segment | Dealers | Share | Meaning |
|---|---|---|---|
| Potential | 283 | **35%** | Recent buyers with high upside |
| At Risk | 280 | **35%** | Inactive recently — immediate outreach required |
| Loyal | 184 | 23% | Consistent repeat buyers |
| Champions | 41 | 5% | Highest frequency, recency, and spend |
| Lost | 19 | 2% | Churned — low win-back likelihood |

**70% of dealers** (*Potential* + *At Risk*) require proactive account management in Q2 2026.

### 5.2 Pareto Analysis – Concentration Risk

A Pareto Chart (Top 50 dealers by revenue + cumulative % curve) confirms that the top 20% (~159/798 dealers) drive ~**68% of total revenue**. Losing a single major account can cut revenue by 3–5% immediately.

### 5.3 Cohort Retention Analysis

Pure-DAX Cohort Analysis tracks monthly repeat purchase rates from each dealer's acquisition month:

| Cohort | M+0 | M+1 | M+2 |
|---|---|---|---|
| 2025-M01 | 100% | 32.6% | 45.7% |
| 2025-M02 | 100% | 47.6% | – |
| 2025-M03 | 100% | – | – |
| 2026-M01 | 100% | 48.2% | **74.5%** |
| 2026-M02 | 100% | 58.8% | – |
| 2026-M03 | 100% | – | – |

2026 cohorts outperform 2025 cohorts significantly, showing improved dealer quality and retention.

### 5.4 Declining Activity Watchlist

A dedicated watchlist flags dealers whose order frequency dropped >20% in Q1 2026 vs. Q1 2025 (categorized as *Critical / Monitor / Stable*), serving directly as a prioritized outbound call list for account managers.

---

## 6. DASHBOARDS 5 & 6 – GEOGRAPHY & OPERATIONS

### Dashboard 5 – Geographic Analysis

Answers: *"Which markets are largest? Which provinces are growing fastest? Where are the gaps?"*

**Regional Breakdown:**

| Region | Revenue | Share |
|---|---|---|
| North (`Miền Bắc`) | ~81.7B VND | **74.7%** |
| Central (`Miền Trung`) | ~21.4B VND | 19.5% |
| South (`Miền Nam`) | ~6.0B VND | **5.5%** ⚠️ |

**Top 5 Provinces by Revenue:**

| Province | Revenue | Share |
|---|---|---|
| Hanoi | 41.1B VND | 37.6% |
| Thanh Hoa | 9.4B VND | 8.6% |
| Hai Phong | 7.4B VND | 6.8% |
| Bac Ninh | 7.2B VND | 6.6% |
| Ninh Binh | 7.0B VND | 6.4% |

**Fastest-Growing Provinces (YoY):** Quang Ngai (~11×), Ha Tinh (~4×), Quang Ninh (~3.5×).

**Key Gap:** Ho Chi Minh City—Vietnam's largest urban market—ranks only 7th (~5.8B VND), highlighting under-coverage in Southern distribution.

### Dashboard 6 – Operational Status

Answers: *"How did the March 2026 automated order pipeline perform? How many orders succeeded, failed, or remained pending?"*

| Operational KPI | Value |
|---|---|
| Emails received | 1,132 |
| Processed successfully | 1,132 |
| Success rate | **100%** |
| Failed / Pending | **0** |

The daily processing timeline shows a sharp month-end spike during **Mar 27–31 (~150 orders/day)**, informing capacity planning for future billing cycles.

---

## 7. BUSINESS INSIGHTS SUMMARY

Six structured insights (*Finding → Implication → Recommendation*) are summarized below. Full tables and details are available in [`Insights.md`](./Insights.md).

1. **Predictable March Seasonality:** Mar 2026 hit 40.8B VND (+110% MoM, +119% YoY), peaking in Weeks 10–13 across both years. Ramp up production in January and stage inventory before Week 8.
2. **High Revenue Concentration Risk:** Top 20% of dealers (~159/798) generate ~68% of revenue, while 280 *At Risk* dealers threaten 15–20% of revenue. Launch loyalty tiers and outbound retention calls immediately.
3. **Underpenetrated Southern Market:** South accounts for just 5.5% (~6B VND) vs. Hanoi's 37.6% (41.1B VND). Open 5 new HCMC dealers in Q2 2026 targeting 10% Southern share by year-end.
4. **Sport Bikes Losing Share:** Aluminum (-65% YoY) and Steel (-38% YoY) sport bikes are the only declining segments (BCG Dogs) in a +120% market. Diagnose root causes and decide between intervention or SKU rationalization.
5. **Stronger 2026 Dealer Cohorts:** `2026-M01` M+2 retention reached 74.5% vs. 45.7% in `2025-M01`. Audit and standardize Q1 2026 onboarding practices across Q2–Q3 2026.
6. **Quang Ngai ~11× Breakout:** Highest YoY provincial growth nationwide—investigate drivers and replicate across Binh Dinh and Quang Nam.
