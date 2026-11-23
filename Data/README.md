# 📂 Data – Data Dictionary

This directory contains all datasets exported from the data pipeline of the **Thong Nhat Bike – Data Explorers Round 2** project.  
Time coverage: **Jan 2025 – Mar 2026**.

---

## Entity Relationship Overview

```
province ◄──────────────────────── customer
                                       │
                              sales_order (BH25.xxxx / BH26.xxxx)
                                       │
                              order_line ──► product ──► product_line ──► product_group
                                       │              └──► product_price
                              email_log (Mar 2026 only)

                    ── Silver layer ──
silver_province ◄── silver_customer_geo (maps customer → standardized province)

                    ── Analytics layer ──
fact_sales          (legacy schema – joined with raw province)
gold_fact_sales     (new schema – joined with silver_province, primary Power BI source)
```

---

## File Inventory

| File | Rows | Description |
|---|---|---|
| `customer.csv` | 798 | Dealer / customer master list |
| `sales_order.csv` | 2,759 | Sales order headers |
| `order_line.csv` | 25,754 | Line-item order details |
| `product.csv` | 265 | Product catalog (SKUs) |
| `product_line.csv` | 77 | Product lines / bike models |
| `product_group.csv` | 5 | Top-level product groups |
| `product_price.csv` | 1,016 | Historical unit pricing by product |
| `province.csv` | 75 | Province/city lookup (legacy) |
| `email_log.csv` | 1,132 | Automated email processing log (Mar 2026) |
| `silver_province.csv` | 34 | Standardized province/city table (Silver) |
| `silver_customer_geo.csv` | 797 | Standardized dealer geographic mapping (Silver) |
| `fact_sales.csv` | 25,754 | Denormalized sales fact table (legacy schema) |
| `gold_fact_sales.csv` | 25,754 | Gold sales fact table – primary dashboard source |

---

## Table Details

### `customer.csv` – Dealer Master List
**798 rows**

| Column | Type | Description |
|---|---|---|
| `customer_code` | string | Dealer code, format `KH-XXXXX` (PK) |
| `customer_name` | string | Dealer / business household / company name |
| `tax_code` | int | Tax identification number |
| `address` | string | Full address *(1 NULL row)* |
| `province_id` | int | FK → `province.province_id` *(97 NULL rows – unmapped in legacy table)* |
| `customer_tier` | string | Customer tier (`STANDARD`, ...) |
| `is_active` | bool | Active status |
| `created_at` | datetime | Creation timestamp |
| `updated_at` | datetime | Last updated timestamp |

> **Note:** The 97 rows with `province_id = NULL` represent dealers lacking geographic mapping in the legacy table. `silver_customer_geo` resolves this with a 797/798 (99.9%) match rate.

---

### `sales_order.csv` – Sales Orders
**2,759 rows**

| Column | Type | Description |
|---|---|---|
| `order_id` | int | Auto-increment PK |
| `so_number` | string | Document number, format `BH25.XXXX` / `BH26.XXXX` |
| `invoice_symbol` | float | Invoice symbol *(NULL for all 1,132 Mar 2026 orders – not yet invoiced)* |
| `invoice_number` | float | Invoice number *(NULL similarly)* |
| `order_date` | date | Order date |
| `customer_code` | string | FK → `customer.customer_code` |
| `total_amount` | float | Total order value (VND) |
| `total_quantity` | int | Total units ordered |
| `line_count` | int | Number of line items in the order |
| `fiscal_year` | int | Fiscal year |
| `fiscal_month` | int | Fiscal month (1–12) |
| `fiscal_quarter` | int | Fiscal quarter (1–4) |
| `created_at` | datetime | Database insertion timestamp |

> **Note:** `invoice_symbol` and `invoice_number` are NULL for all 1,132 Mar 2026 orders because the automated email ingestion pipeline does not issue e-invoices.

---

### `order_line.csv` – Order Line Items
**25,754 rows** – no NULL values

| Column | Type | Description |
|---|---|---|
| `line_id` | int | Auto-increment PK |
| `order_id` | int | FK → `sales_order.order_id` |
| `so_number` | string | Document number (denormalized for faster joins) |
| `product_code` | int | FK → `product.product_code` |
| `quantity` | float | Units ordered |
| `unit_price` | float | Unit price (VND) |
| `line_total` | float | Line revenue = `quantity × unit_price` |
| `created_at` | datetime | Insertion timestamp |

---

### `product.csv` – Product Catalog (SKU)
**265 rows**

| Column | Type | Description |
|---|---|---|
| `product_code` | int | PK (12-digit ERP SKU code) |
| `product_name` | string | Full product name |
| `line_id` | int | FK → `product_line.line_id` *(90 NULL rows – unmapped SKUs)* |
| `color` | string | Color variant *(18 NULL rows)* |
| `unit` | string | Unit of measure (`Chiếc` / unit) |
| `is_active` | bool | Whether the SKU is active |
| `created_at` | datetime | Creation timestamp |

---

### `product_line.csv` – Product Lines
**77 rows**

| Column | Type | Description |
|---|---|---|
| `line_id` | int | PK |
| `line_name` | string | Model/line name (e.g., `Xe New 26`, `Xe GN 05-26`) |
| `group_code` | string | FK → `product_group.group_code` |
| `created_at` | datetime | Creation timestamp |

---

### `product_group.csv` – Product Groups
**5 rows**

| Column | Type | Description |
|---|---|---|
| `group_code` | string | PK |
| `group_name` | string | Product group name |
| `description` | string | Detailed description |
| `created_at` | datetime | Creation timestamp |

**5 Product Groups:**

| group_code | group_name | English Equivalent |
|---|---|---|
| `CITYBIKE_P` | Xe phổ thông | Standard / City Bikes |
| `KIDBIKE_1` | Xe trẻ em nhóm 1 | Kids Bikes – Group 1 |
| `KIDBIKE_2` | Xe trẻ em nhóm 2 | Kids Bikes – Group 2 |
| `SPORTBIKE_S` | Xe thể thao thép | Steel Sport Bikes |
| `SPORTBIKE_A` | Xe thể thao nhôm | Aluminum Sport Bikes |

---

### `product_price.csv` – Price History
**1,016 rows**

| Column | Type | Description |
|---|---|---|
| `price_id` | int | PK |
| `product_code` | int | FK → `product.product_code` |
| `unit_price` | float | Unit price (VND) |
| `effective_from` | date | Price effective start date |
| `effective_to` | float | Price end date *(all 1,016 rows NULL = currently active)* |
| `created_at` | datetime | Creation timestamp |

> **Note:** `effective_to = NULL` across all records indicates no closed historical price windows—each record reflects an active price entry.

---

### `province.csv` – Provinces & Cities (Legacy)
**75 rows**

| Column | Type | Description |
|---|---|---|
| `province_id` | int | PK |
| `province_name` | string | Province/city name |
| `region` | string | Region: `Miền Bắc` (North), `Miền Trung` (Central), `Miền Nam` (South) |
| `created_at` | datetime | Creation timestamp |

> **Note:** Raw legacy lookup containing 75 records (including duplicates and non-standardized names). Use `silver_province` for accurate geographic analytics.

---

### `email_log.csv` – Email Processing Log
**1,132 rows** – no NULL values

| Column | Type | Description |
|---|---|---|
| `id` | int | PK |
| `message_id` | string | Email Message-ID (RFC 5322) |
| `from_address` | string | Sender email address (with display name) |
| `received_at` | datetime | Email receipt timestamp |
| `attachment_name` | string | Attached PDF filename |
| `processing_status` | string | Processing status (`Success` / `Failed`) |
| `created_at` | datetime | Log creation timestamp |

> **Scope:** Contains Mar 2026 emails only (1,132 emails, `Success` rate = 100%).

---

### `silver_province.csv` – Standardized Provinces (Silver)
**34 rows**

| Column | Type | Description |
|---|---|---|
| `province_code` | int | PK (standardized code) |
| `province_name` | string | Standardized province/city name |
| `province_type` | string | Type: `Thành phố` (Municipality) / `Tỉnh` (Province) |
| `region` | string | Region: `Miền Bắc` (North), `Miền Trung` (Central), `Miền Nam` (South) |
| `source` | string | Reference source |
| `is_active` | bool | Active flag |
| `created_at` | datetime | Creation timestamp |

> **Difference vs. `province.csv`:** Consolidated to 34 standardized provinces/municipalities (deduplicated and normalized). Used as the canonical geography table for all dashboards and analyses.

---

### `silver_customer_geo.csv` – Dealer Geographic Mapping (Silver)
**797 rows** (797/798 dealers mapped; 1 unmapped)

| Column | Type | Description |
|---|---|---|
| `customer_code` | string | FK → `customer.customer_code` (PK) |
| `province_code` | int | FK → `silver_province.province_code` |
| `source_address` | string | Source address string used for matching |
| `legacy_province_id` | int | Legacy province ID *(96 NULL rows – dealers without legacy province_id)* |
| `legacy_province_name` | string | Legacy province name *(96 NULL rows similarly)* |
| `matched_text` | string | Extracted token matched during geocoding |
| `match_method` | string | Matching method (`address`) |
| `confidence` | string | Match confidence (`HIGH`) |
| `created_at` | datetime | Creation timestamp |
| `updated_at` | datetime | Last updated timestamp |

> **Note:** All 797 mapped records currently carry `confidence = HIGH` and `match_method = address`.

---

### `fact_sales.csv` – Sales Fact Table (Legacy Schema)
**25,754 rows**

Wide denormalized table joining `sales_order`, `order_line`, `product`, `product_line`, `product_group`, and legacy `province`.

| Column | Type | Description |
|---|---|---|
| `fact_id` | int | PK |
| `order_date` | date | Order date |
| `fiscal_year/quarter/month` | int | Fiscal period attributes |
| `week_of_year` | int | Calendar week number |
| `so_number` | string | Document number |
| `order_id` | int | FK → `sales_order` |
| `line_id` | int | FK → `order_line` |
| `customer_code` | string | Dealer code |
| `customer_name` | string | Dealer name |
| `province_id` | int | Legacy province ID *(1,275 NULL)* |
| `province_name` | string | Legacy province name |
| `region` | string | Legacy region |
| `product_code` | int | Product SKU code |
| `product_name` | string | Product name |
| `color` | string | Color variant *(81 NULL)* |
| `line_id_fk` | int | FK → `product_line` *(5,355 NULL)* |
| `line_name` | string | Product line name *(5,355 NULL)* |
| `group_code` | string | Product group code *(5,355 NULL)* |
| `group_name` | string | Product group name *(5,355 NULL)* |
| `quantity` | float | Units sold |
| `unit_price` | float | Unit price (VND) |
| `line_total` | float | Line revenue (VND) |

> **Not recommended for new analysis.** Use `gold_fact_sales` instead.

---

### `gold_fact_sales.csv` – Gold Sales Fact Table ⭐
**25,754 rows** – Primary data source for all 6 Power BI dashboards

Extends `fact_sales` with standardized Silver geographic attributes, retaining both legacy and Silver geography columns side by side for auditability:

**Legacy Geography (Preserved):**

| Column | Description |
|---|---|
| `legacy_province_id` | Raw province ID *(1,275 NULL)* |
| `legacy_province_name` | Raw province name |
| `legacy_region` | Raw region |

**Silver Geography (Standardized):**

| Column | Description |
|---|---|
| `silver_province_code` | FK → `silver_province.province_code` *(112 NULL)* |
| `silver_province_name` | Standardized province name |
| `silver_province_type` | `Thành phố` (Municipality) / `Tỉnh` (Province) |
| `silver_region` | Standardized region |
| `geo_match_method` | Geographic matching method |
| `geo_confidence` | Geographic match confidence |

**Product & Revenue Columns:** Identical to `fact_sales`.

> **Recommendation:** Always use `silver_*` columns for geographic analysis. Keep `legacy_*` columns strictly for validation and debugging.

---

## Data Quality Notes

| Issue | Table | Row Count | Notes |
|---|---|---|---|
| `province_id = NULL` | `customer` | 97 | Missing legacy province → resolved via `silver_customer_geo` |
| `line_id/group_code = NULL` | `fact_sales`, `gold_fact_sales` | 5,355 | SKUs not mapped to a product line → total revenue unaffected |
| `silver_province = NULL` | `gold_fact_sales` | 112 | Transactions belonging to the 1 unmapped dealer |
| `invoice_symbol/number = NULL` | `sales_order` | 1,132 | Mar 2026 automated orders not yet invoiced |
| `effective_to = NULL` | `product_price` | 1,016 (100%) | All rows represent active price entries |
| Unmapped dealer | `silver_customer_geo` | 1 | 1/798 dealers could not be matched to a Silver province |

---

*Data Explorers Round 2 – Team Aura Farmers, 2026*
