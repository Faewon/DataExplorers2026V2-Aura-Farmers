**THONG NHAT BIKE · DATA EXPLORERS 2026**

**Database Documentation**

_Schema · Data Dictionary · ERD · Import Guide_

Database: `tnbike_db` · Schema: `tnbike` · PostgreSQL 14+

Data Scope: Q1 2025 → Feb 2026 · 17,031 transaction lines · 702 dealers · 247 SKUs

_Version 1.0 · January 2026_

# **1. Database Overview**

The `tnbike_db` database is designed to store and analyze sales data for Thong Nhat Bike using a lightweight star schema—suitable for both OLTP (ingesting transactions from the Sales Order Agent) and OLAP (analytics dashboards, ML demand forecasting).

Source dataset: `Tnbike_Bán_hàng_Q1_2025_Q1_2026_Enriched.xlsx` (anonymized addresses; enriched with Customer Code, Customer Name, Tax Code, Document Number, and Invoice Symbol). Initial import scope: `2025-01-01` → `2026-02-28`.

## **1.1 Tables and Views Inventory**

| **Name**            | **Type**    | **Imported Rows** | **Short Description**                                          |
| ------------------- | ----------- | ----------------- | -------------------------------------------------------------- |
| product_group       | Dimension   | 5                 | Level-1 product groups: CITYBIKE_P, KIDBIKE_1/2, SPORTBIKE_S/A |
| product_line        | Dimension   | 77                | Level-3 product lines: GN 06-27, New 26, MTB 20-04...          |
| product             | Dimension   | 247               | SKUs: ERP code + full name + color                             |
| product_price       | History     | 1,016             | List price history by period                                   |
| province            | Dimension   | 75                | Provinces/cities + geographic regions                          |
| customer            | Dimension   | 702               | Dealers: code, name, tax code, address, province               |
| sales_order         | Fact/Header | 1,627             | Sales order document headers                                   |
| order_line          | Fact/Detail | 17,031            | Order line items: SKU × qty × unit price                       |
| fact_sales          | Fact/Flat   | 17,031            | Denormalized flat fact table for analytics                     |
| v_monthly_by_group  | View        | -                 | Monthly sales × Level-1 product group                          |
| v_customer_period   | View        | -                 | Quarterly dealer summary (RFM base)                            |
| v_sku_monthly       | View        | -                 | Monthly SKU × color sales                                      |
| v_customer_activity | View        | -                 | Aggregated dealer activity (churn detection)                   |

## **1.2 Entity Relationship Diagram**

```text
product_group (1) ──< (N) product_line (1) ──< (N) product
                                                     │
                                            product_price (price history)

province (1) ──< (N) customer (1) ──< (N) sales_order (1) ──< (N) order_line
                                                                     │
                                                                  product

fact_sales ← JOIN of: order_line × sales_order × customer × product × product_line × product_group × province
```

# **2. Data Dictionary – Table Details**

## **2.1 `product_group` – Level-1 Product Groups**

Lookup table for the 5 top-level product groups. Serves as the root of the 3-level product hierarchy.

| **Column**      | **Data Type** | **Nullable** | **Description**                                                               |
| --------------- | ------------- | ------------ | ----------------------------------------------------------------------------- |
| **group_code**  | VARCHAR(30)   | NOT NULL     | PK. Group code: CITYBIKE_P / KIDBIKE_1 / KIDBIKE_2 / SPORTBIKE_S / SPORTBIKE_A |
| **group_name**  | VARCHAR(100)  | NOT NULL     | Display name: Standard Bikes, Kids Bikes Group 1, etc.                        |
| **description** | TEXT          | NULL         | Product category description                                                  |
| **created_at**  | TIMESTAMPTZ   | NOT NULL     | Creation timestamp. Default `NOW()`                                           |

5 fixed values: `CITYBIKE_P` · `KIDBIKE_1` · `KIDBIKE_2` · `SPORTBIKE_S` · `SPORTBIKE_A`

## **2.2 `product_line` – Level-3 Product Lines**

77 bike models/lines, each belonging to one Level-1 group (e.g., `Xe GN 06-27` belongs to `CITYBIKE_P`).

| **Column**     | **Data Type** | **Nullable** | **Description**                                          |
| -------------- | ------------- | ------------ | -------------------------------------------------------- |
| **line_id**    | SERIAL        | NOT NULL     | Auto-increment PK                                        |
| **line_name**  | VARCHAR(100)  | NOT NULL     | Line name: Xe GN 06-27, Xe New 26, Xe MTB 20-04...       |
| **group_code** | VARCHAR(30)   | NOT NULL     | FK → `product_group.group_code`                          |
| **created_at** | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                          |

## **2.3 `product` – Product SKUs**

247 SKUs—each SKU represents a specific ERP item code corresponding to a model and color variant. Forms the grain of the product dimension.

| **Column**       | **Data Type** | **Nullable** | **Description**                                                 |
| ---------------- | ------------- | ------------ | --------------------------------------------------------------- |
| **product_code** | VARCHAR(20)   | NOT NULL     | PK. ERP item code: `000214004000000`, `1030010000080000`...     |
| **product_name** | VARCHAR(200)  | NOT NULL     | Full name: e.g., `Xe đạp Thống Nhất GN 06-27 2.0 Cam`           |
| **line_id**      | INTEGER       | NULL         | FK → `product_line`. NULL if the SKU is unmapped in the catalog |
| **color**        | VARCHAR(60)   | NULL         | Color extracted from name: Black, Orange, Mint Green, Café...   |
| **unit**         | VARCHAR(20)   | NOT NULL     | Unit of measure. Default `'Chiếc'` (unit)                       |
| **is_active**    | BOOLEAN       | NOT NULL     | Default `TRUE`. `FALSE` = discontinued SKU                      |
| **created_at**   | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                                 |

72/247 SKUs are unmapped to a Level-3 product line (`line_id = NULL`) due to minor naming variations or newly introduced SKUs not yet in the master catalog. Full transaction data is retained for all such SKUs.

## **2.4 `product_price` – Price History**

Stores unit price changes over time. 196/247 SKUs have more than one price point during the period—reflecting actual transaction prices rather than fixed list prices.

| **Column**         | **Data Type** | **Nullable** | **Description**                                |
| ------------------ | ------------- | ------------ | ---------------------------------------------- |
| **price_id**       | SERIAL        | NOT NULL     | Auto-increment PK                              |
| **product_code**   | VARCHAR(20)   | NOT NULL     | FK → `product.product_code`                    |
| **unit_price**     | NUMERIC(15,2) | NOT NULL     | Unit price (VND). `CHECK > 0`                  |
| **effective_from** | DATE          | NOT NULL     | Effective start date                           |
| **effective_to**   | DATE          | NULL         | Effective end date. `NULL` = currently active  |
| **created_at**     | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                |

Note: `order_line.unit_price` records the actual price at transaction time and may differ from `product_price` due to trade discounts.

## **2.5 `province` – Provinces / Cities**

75 province/city entries grouped into 3 geographic regions, derived from customer addresses.

| **Column**        | **Data Type** | **Nullable** | **Description**                                               |
| ----------------- | ------------- | ------------ | ------------------------------------------------------------- |
| **province_id**   | SERIAL        | NOT NULL     | Auto-increment PK                                             |
| **province_name** | VARCHAR(100)  | NOT NULL     | Province/city name: Hanoi, Ho Chi Minh City, Thanh Hoa...     |
| **region**        | VARCHAR(50)   | NULL         | Region: North (`Miền Bắc`) / Central (`Miền Trung`) / South (`Miền Nam`) |
| **created_at**    | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                               |

## **2.6 `customer` – Customers / Dealers**

702 B2B dealers (limited companies, bicycle shops, household businesses). All records are anonymized.

| **Column**        | **Data Type** | **Nullable** | **Description**                                                |
| ----------------- | ------------- | ------------ | -------------------------------------------------------------- |
| **customer_code** | VARCHAR(20)   | NOT NULL     | PK. Synthetic dealer code: `KH-00001` → `KH-00702`             |
| **customer_name** | VARCHAR(200)  | NOT NULL     | Synthetic business name (stable per address cluster)           |
| **tax_code**      | VARCHAR(15)   | NULL         | Synthetic 10-digit tax code (stable per `customer_code`)       |
| **address**       | TEXT          | NULL         | Anonymized address (house numbers stripped; street/ward kept)  |
| **province_id**   | INTEGER       | NULL         | FK → `province`. Extracted from `address`                      |
| **customer_tier** | VARCHAR(20)   | NOT NULL     | Tier: `STANDARD` / `KEY` / `VIP`. Default `'STANDARD'`         |
| **is_active**     | BOOLEAN       | NOT NULL     | Default `TRUE`                                                 |
| **created_at**    | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                                |
| **updated_at**    | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                                |

`customer_tier` defaults to `STANDARD` on initial load and can be updated using RFM segmentation outputs from Category B.

## **2.7 `sales_order` – Sales Order Headers**

1,627 sales orders. Each order corresponds to one transaction with a dealer and may contain multiple line items. `fiscal_year`, `fiscal_month`, and `fiscal_quarter` are generated columns derived from `order_date`.

| **Column**         | **Data Type** | **Nullable** | **Description**                                                       |
| ------------------ | ------------- | ------------ | --------------------------------------------------------------------- |
| **order_id**       | SERIAL        | NOT NULL     | Auto-increment PK                                                     |
| **so_number**      | VARCHAR(20)   | NOT NULL     | `UNIQUE`. Document number: `BH25.XXXX` / `BH26.XXXX`                  |
| **invoice_symbol** | VARCHAR(15)   | NULL         | Invoice symbol: `C25TTN` / `C26TTN`                                   |
| **invoice_number** | VARCHAR(20)   | NULL         | Original ERP invoice number (not unique across dates)                 |
| **order_date**     | DATE          | NOT NULL     | Document date (= invoice date in source data)                         |
| **customer_code**  | VARCHAR(20)   | NOT NULL     | FK → `customer.customer_code`                                         |
| **total_amount**   | NUMERIC(15,2) | NULL         | Total order revenue. Auto-updated via trigger on `order_line` changes |
| **total_quantity** | INTEGER       | NULL         | Total units. Auto-updated via trigger                                 |
| **line_count**     | INTEGER       | NULL         | Number of line items. Auto-updated via trigger                        |
| **fiscal_year**    | SMALLINT      | NOT NULL     | `GENERATED`: `EXTRACT(YEAR FROM order_date)`                          |
| **fiscal_month**   | SMALLINT      | NOT NULL     | `GENERATED`: `EXTRACT(MONTH FROM order_date)`                         |
| **fiscal_quarter** | SMALLINT      | NOT NULL     | `GENERATED`: `EXTRACT(QUARTER FROM order_date)`                       |
| **created_at**     | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                                       |

## **2.8 `order_line` – Order Line Items**

17,031 transaction lines (averaging 10.5 lines/order, ranging from 1 to 82 lines). This detail table forms the foundation for all revenue analytics.

| **Column**       | **Data Type** | **Nullable** | **Description**                                                |
| ---------------- | ------------- | ------------ | -------------------------------------------------------------- |
| **line_id**      | SERIAL        | NOT NULL     | Auto-increment PK                                              |
| **order_id**     | INTEGER       | NOT NULL     | FK → `sales_order.order_id` (`ON DELETE CASCADE`)              |
| **so_number**    | VARCHAR(20)   | NOT NULL     | Denormalized from `sales_order.so_number` for analytics speed  |
| **product_code** | VARCHAR(20)   | NOT NULL     | FK → `product.product_code`                                    |
| **quantity**     | NUMERIC(10,2) | NOT NULL     | Units sold. `CHECK > 0`                                        |
| **unit_price**   | NUMERIC(15,2) | NOT NULL     | Actual transaction unit price (VND; may differ from list price)|
| **line_total**   | NUMERIC(15,2) | NOT NULL     | Line revenue = `quantity × unit_price` (rounded to VND)        |
| **created_at**   | TIMESTAMPTZ   | NOT NULL     | Default `NOW()`                                                |

## **2.9 `fact_sales` – Flat Analytics Fact Table**

17,031 denormalized rows pre-joining all dimensions into a single wide table. Populated via `INSERT...SELECT` in `02_import_data.sql`. Designed for BI dashboards, aggregations, and ML feature engineering.

| **Column Group** | **Columns**                                                                      | **Purpose**                                         |
| ---------------- | -------------------------------------------------------------------------------- | --------------------------------------------------- |
| Time             | order_date, fiscal_year, fiscal_quarter, fiscal_month, week_of_year              | Filter and group across all time granularities      |
| Order Ref        | so_number, order_id, line_id                                                     | Trace back to source transactional tables           |
| Customer         | customer_code, customer_name, province_id, province_name, region                 | Dealer and regional sales analysis                  |
| Product          | product_code, product_name, color, line_id_fk, line_name, group_code, group_name | Drill-down from Level-1 group → line → SKU → color  |
| Measures         | quantity, unit_price, line_total                                                 | Core numeric measures for all aggregations          |

# **3. Indexes and Views**

## **3.1 Indexing Strategy**

All indexes target the most frequent analytical query patterns:

| **Index Name**      | **Table**   | **Columns**                 | **Query Pattern**           |
| ------------------- | ----------- | --------------------------- | --------------------------- |
| idx_so_date         | sales_order | order_date                  | Date range filtering        |
| idx_so_year_month   | sales_order | fiscal_year, fiscal_month   | Monthly/yearly GROUP BY     |
| idx_so_year_quarter | sales_order | fiscal_year, fiscal_quarter | Quarterly/yearly GROUP BY   |
| idx_so_customer     | sales_order | customer_code               | Dealer JOINs & filtering    |
| idx_ol_product      | order_line  | product_code                | SKU filtering               |
| idx_fact_year_month | fact_sales  | fiscal_year, fiscal_month   | Monthly/yearly aggregation  |
| idx_fact_customer   | fact_sales  | customer_code               | Dealer GROUP BY             |
| idx_fact_group      | fact_sales  | group_code                  | Product group aggregation   |
| idx_fact_province   | fact_sales  | province_id                 | Regional/provincial slicing |

## **3.2 Analytical Views**

### **`v_monthly_by_group`**
Monthly sales by Level-1 product group. Used for trend charts, seasonality, and YoY comparisons.
- Key columns: `fiscal_year`, `fiscal_month`, `group_code`, `group_name`
- Measures: `order_count`, `total_qty`, `total_revenue`, `avg_unit_price`

### **`v_customer_period`**
Quarterly dealer activity summary. Foundation for RFM analysis and churn detection.
- Key columns: `fiscal_year`, `fiscal_quarter`, `customer_code`, `province_name`, `region`
- Measures: `order_count`, `total_qty`, `total_revenue`, `last_order_date`, `first_order_date`

### **`v_sku_monthly`**
Monthly SKU × color sales. Used for color trend analysis and slow-moving SKU detection.
- Key columns: `fiscal_year`, `fiscal_month`, `product_code`, `color`, `line_name`, `group_code`
- Measures: `total_qty`, `total_revenue`, `order_count`

### **`v_customer_activity`**
Full lifetime activity summary per dealer, computing `days_since_last_order = CURRENT_DATE - max(order_date)`.
- Used to detect inactive dealers (>45 days) and assign VIP/KEY tiers by cumulative revenue.

# **4. Setup & Import Guide**

## **4.1 Create Database and Run DDL**

```bash
# Step 1: Create database
psql -U postgres -c "CREATE DATABASE tnbike_db ENCODING 'UTF8';"

# Step 2: Create schema, tables, views, and triggers
psql -U postgres -d tnbike_db -f 01_create_tables.sql
```

## **4.2 Import Data**

```bash
# Step 3: Import historical dataset (2025-01-01 -> 2026-02-28)
psql -U postgres -d tnbike_db -f 02_import_data.sql
```

Estimated import time: 30–90 seconds depending on hardware. A row-count verification table is printed at the end.

**Expected row counts after import:**

```text
product_group | 5
product_line  | 77
product       | 247
product_price | 1016
province      | 75
customer      | 702
sales_order   | 1627
order_line    | 17031
fact_sales    | 17031
```

## **4.3 Quick Verification Queries**

```sql
-- Total revenue by fiscal year
SELECT fiscal_year, SUM(line_total) AS revenue, COUNT(*) AS rows
FROM fact_sales GROUP BY fiscal_year ORDER BY fiscal_year;

-- Top 5 product groups by revenue
SELECT group_name, SUM(line_total) AS revenue
FROM fact_sales GROUP BY group_name ORDER BY revenue DESC LIMIT 5;

-- Top 10 provinces/cities by revenue
SELECT province_name, region, SUM(line_total) AS revenue
FROM fact_sales GROUP BY province_name, region
ORDER BY revenue DESC LIMIT 10;

-- Churn signal: dealers inactive for >60 days
SELECT customer_code, customer_name, days_since_last_order
FROM v_customer_activity WHERE days_since_last_order > 60
ORDER BY days_since_last_order DESC;
```

## **4.4 Python Connection Example**

```python
import psycopg2
import pandas as pd

conn = psycopg2.connect(
    host="localhost",
    port=5432,
    database="tnbike_db",
    user="postgres",
    password="your_password",
)

df = pd.read_sql("SELECT * FROM fact_sales WHERE fiscal_year = 2025", conn)
```

---

**TNBIKE DATABASE · Thong Nhat Bike · Data Explorers 2026**  
_9 tables · 4 views · 1 trigger · PostgreSQL 14+_
