-- ============================================================
-- TNBIKE SALES DATABASE — DDL
-- Schema: tnbike
-- PostgreSQL 14+
-- ============================================================
-- Run: psql -U postgres -d tnbike_db -f 01_create_tables.sql
-- ============================================================

-- Create database (run as postgres user if not yet created):
-- CREATE DATABASE tnbike_db ENCODING 'UTF8' LC_COLLATE 'vi_VN.UTF-8';
-- \c tnbike_db

CREATE SCHEMA IF NOT EXISTS tnbike;
SET search_path TO tnbike, public;

-- UUID extension (for audit support)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";


-- ============================================================
-- 1. LEVEL-1 PRODUCT GROUPS  (product_group)
-- ============================================================
CREATE TABLE product_group (
    group_code      VARCHAR(30)     PRIMARY KEY,
    group_name      VARCHAR(100)    NOT NULL,
    description     TEXT,
    created_at      TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  product_group              IS 'Level-1 product groups: CITYBIKE_P, KIDBIKE_1, KIDBIKE_2, SPORTBIKE_S, SPORTBIKE_A';
COMMENT ON COLUMN product_group.group_code   IS 'Group code: CITYBIKE_P / KIDBIKE_1 / KIDBIKE_2 / SPORTBIKE_S / SPORTBIKE_A';
COMMENT ON COLUMN product_group.group_name   IS 'Display name: Standard Bikes / Kids Bikes Group 1 ...';


-- ============================================================
-- 2. LEVEL-3 PRODUCT LINES  (product_line)
-- ============================================================
CREATE TABLE product_line (
    line_id         SERIAL          PRIMARY KEY,
    line_name       VARCHAR(100)    NOT NULL,
    group_code      VARCHAR(30)     NOT NULL REFERENCES product_group(group_code),
    created_at      TIMESTAMPTZ     DEFAULT NOW(),
    UNIQUE (line_name, group_code)
);

COMMENT ON TABLE  product_line            IS 'Level-3 product lines: Xe GN 06-27, Xe New 26, Xe MTB 20-04 ...';
COMMENT ON COLUMN product_line.line_name  IS 'Bike model/line name (from Level-3 product group catalog)';
COMMENT ON COLUMN product_line.group_code IS 'FK -> product_group: parent Level-1 group';

CREATE INDEX idx_product_line_group ON product_line(group_code);


-- ============================================================
-- 3. PRODUCTS / SKUs  (product)
-- ============================================================
CREATE TABLE product (
    product_code    VARCHAR(20)     PRIMARY KEY,
    product_name    VARCHAR(200)    NOT NULL,
    line_id         INTEGER         REFERENCES product_line(line_id),
    color           VARCHAR(60),
    unit            VARCHAR(20)     DEFAULT 'Chiếc',
    is_active       BOOLEAN         DEFAULT TRUE,
    created_at      TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  product              IS 'Product SKUs (ERP item code + color variant). One row per sellable SKU.';
COMMENT ON COLUMN product.product_code IS 'Source ERP item code: 000214004000000, 1030010000080000 ...';
COMMENT ON COLUMN product.product_name IS 'Full product name (e.g., Thong Nhat GN 06-27 2.0 Orange)';
COMMENT ON COLUMN product.line_id      IS 'FK -> product_line. NULL if SKU is not yet mapped to the catalog.';
COMMENT ON COLUMN product.color        IS 'Color extracted from product name (e.g., Black, Orange, Mint Green, Cafe/Brown)';
COMMENT ON COLUMN product.unit         IS 'Unit of measure (default: unit)';

CREATE INDEX idx_product_line     ON product(line_id);
CREATE INDEX idx_product_color    ON product(color);
CREATE INDEX idx_product_active   ON product(is_active);


-- ============================================================
-- 4. HISTORICAL PRICING  (product_price)
-- ============================================================
-- Unit prices vary over time (196/247 SKUs have multiple price points).
-- Stores list price history; actual transaction prices live in order_line.
CREATE TABLE product_price (
    price_id        SERIAL          PRIMARY KEY,
    product_code    VARCHAR(20)     NOT NULL REFERENCES product(product_code),
    unit_price      NUMERIC(15,2)   NOT NULL CHECK (unit_price > 0),
    effective_from  DATE            NOT NULL,
    effective_to    DATE,                           -- NULL = currently active
    created_at      TIMESTAMPTZ     DEFAULT NOW(),
    CONSTRAINT chk_price_dates CHECK (effective_to IS NULL OR effective_to > effective_from)
);

COMMENT ON TABLE  product_price                IS 'Historical list prices by period for price variance analysis.';
COMMENT ON COLUMN product_price.unit_price     IS 'Unit price (VND, excluding VAT)';
COMMENT ON COLUMN product_price.effective_from IS 'Price effective start date';
COMMENT ON COLUMN product_price.effective_to   IS 'Price effective end date. NULL = currently active';

CREATE INDEX idx_price_product ON product_price(product_code);
CREATE INDEX idx_price_dates   ON product_price(effective_from, effective_to);


-- ============================================================
-- 5. PROVINCES / CITIES  (province)
-- ============================================================
CREATE TABLE province (
    province_id     SERIAL          PRIMARY KEY,
    province_name   VARCHAR(100)    NOT NULL UNIQUE,
    region          VARCHAR(50),    -- North / Central / South
    created_at      TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  province              IS 'Province/city dimension for regional geographic analysis.';
COMMENT ON COLUMN province.province_name IS 'Province/city name: Hanoi, Ho Chi Minh City, Thanh Hoa ...';
COMMENT ON COLUMN province.region        IS 'Geographic region: North / Central / South';


-- ============================================================
-- 6. CUSTOMERS / DEALERS  (customer)
-- ============================================================
CREATE TABLE customer (
    customer_code   VARCHAR(20)     PRIMARY KEY,
    customer_name   VARCHAR(200)    NOT NULL,
    tax_code        VARCHAR(15),
    address         TEXT,
    province_id     INTEGER         REFERENCES province(province_id),
    customer_tier   VARCHAR(20)     DEFAULT 'STANDARD',  -- STANDARD / KEY / VIP
    is_active       BOOLEAN         DEFAULT TRUE,
    created_at      TIMESTAMPTZ     DEFAULT NOW(),
    updated_at      TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  customer               IS 'B2B dealers/customers (limited companies, bicycle shops, business households).';
COMMENT ON COLUMN customer.customer_code IS 'Synthetic dealer code: KH-00001 -> KH-00798';
COMMENT ON COLUMN customer.customer_name IS 'Synthetic company / shop name';
COMMENT ON COLUMN customer.tax_code      IS 'Synthetic 10-digit tax identification number';
COMMENT ON COLUMN customer.address       IS 'Anonymized address (house numbers stripped; street/ward/district kept)';
COMMENT ON COLUMN customer.province_id   IS 'FK -> province: province/city extracted from address';
COMMENT ON COLUMN customer.customer_tier IS 'Customer tier classification (used for RFM segmentation)';

CREATE INDEX idx_customer_province ON customer(province_id);
CREATE INDEX idx_customer_active   ON customer(is_active);
CREATE INDEX idx_customer_tax      ON customer(tax_code);


-- ============================================================
-- 7. SALES ORDER HEADERS  (sales_order)
-- ============================================================
CREATE TABLE sales_order (
    order_id            SERIAL          PRIMARY KEY,
    so_number           VARCHAR(20)     NOT NULL UNIQUE,  -- BH25.0001
    invoice_symbol      VARCHAR(15),                      -- C25TTN
    invoice_number      VARCHAR(20),                      -- Source ERP invoice number
    order_date          DATE            NOT NULL,
    customer_code       VARCHAR(20)     NOT NULL REFERENCES customer(customer_code),
    total_amount        NUMERIC(15,2),                    -- Total order revenue (sum of lines)
    total_quantity      INTEGER,                          -- Total units ordered
    line_count          INTEGER,                          -- Number of line items
    fiscal_year         SMALLINT        GENERATED ALWAYS AS (EXTRACT(YEAR  FROM order_date)::SMALLINT) STORED,
    fiscal_month        SMALLINT        GENERATED ALWAYS AS (EXTRACT(MONTH FROM order_date)::SMALLINT) STORED,
    fiscal_quarter      SMALLINT        GENERATED ALWAYS AS (EXTRACT(QUARTER FROM order_date)::SMALLINT) STORED,
    created_at          TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  sales_order                IS 'Sales order headers (1 document = 1 dealer, N line items)';
COMMENT ON COLUMN sales_order.so_number      IS 'Document number: BH25.XXXX / BH26.XXXX — sequential per year';
COMMENT ON COLUMN sales_order.invoice_symbol IS 'Invoice symbol: C25TTN / C26TTN';
COMMENT ON COLUMN sales_order.invoice_number IS 'Original ERP invoice number (may repeat across dates)';
COMMENT ON COLUMN sales_order.total_amount   IS 'Total revenue = SUM(order_line.line_total). Auto-maintained via trigger.';
COMMENT ON COLUMN sales_order.fiscal_year    IS 'Fiscal year — generated column';
COMMENT ON COLUMN sales_order.fiscal_quarter IS 'Fiscal quarter — generated column';

CREATE INDEX idx_so_date          ON sales_order(order_date);
CREATE INDEX idx_so_customer      ON sales_order(customer_code);
CREATE INDEX idx_so_year_month    ON sales_order(fiscal_year, fiscal_month);
CREATE INDEX idx_so_year_quarter  ON sales_order(fiscal_year, fiscal_quarter);
CREATE INDEX idx_so_invoice       ON sales_order(invoice_number);


-- ============================================================
-- 8. SALES ORDER LINE ITEMS  (order_line)
-- ============================================================
CREATE TABLE order_line (
    line_id         SERIAL          PRIMARY KEY,
    order_id        INTEGER         NOT NULL REFERENCES sales_order(order_id) ON DELETE CASCADE,
    so_number       VARCHAR(20)     NOT NULL,             -- Denormalized for faster analytics queries
    product_code    VARCHAR(20)     NOT NULL REFERENCES product(product_code),
    quantity        NUMERIC(10,2)   NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(15,2)   NOT NULL CHECK (unit_price >= 0),
    line_total      NUMERIC(15,2)   NOT NULL,
    created_at      TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  order_line              IS 'Sales order line items. One row = 1 SKU x quantity x unit price.';
COMMENT ON COLUMN order_line.order_id     IS 'FK -> sales_order';
COMMENT ON COLUMN order_line.so_number    IS 'Denormalized so_number to avoid JOINs during analytical queries';
COMMENT ON COLUMN order_line.product_code IS 'FK -> product (ERP SKU code)';
COMMENT ON COLUMN order_line.quantity     IS 'Units sold (supports decimal quantities for edge cases)';
COMMENT ON COLUMN order_line.unit_price   IS 'Actual transaction unit price (may differ from product_price)';
COMMENT ON COLUMN order_line.line_total   IS 'Line revenue = quantity x unit_price (rounded to VND)';

CREATE INDEX idx_ol_order       ON order_line(order_id);
CREATE INDEX idx_ol_product     ON order_line(product_code);
CREATE INDEX idx_ol_so_number   ON order_line(so_number);


-- ============================================================
-- 9. ANALYTICS — FLAT FACT TABLE  (fact_sales)
-- ============================================================
-- Denormalized table for fast analytics queries (star schema lite).
-- Populated by joining order_line x sales_order x product x customer.
CREATE TABLE fact_sales (
    fact_id             BIGSERIAL       PRIMARY KEY,
    -- Time
    order_date          DATE            NOT NULL,
    fiscal_year         SMALLINT        NOT NULL,
    fiscal_quarter      SMALLINT        NOT NULL,
    fiscal_month        SMALLINT        NOT NULL,
    week_of_year        SMALLINT,
    -- Order
    so_number           VARCHAR(20)     NOT NULL,
    order_id            INTEGER         NOT NULL,
    line_id             INTEGER         NOT NULL,
    -- Customer
    customer_code       VARCHAR(20)     NOT NULL,
    customer_name       VARCHAR(200),
    province_id         INTEGER,
    province_name       VARCHAR(100),
    region              VARCHAR(50),
    -- Product
    product_code        VARCHAR(20)     NOT NULL,
    product_name        VARCHAR(200),
    color               VARCHAR(60),
    line_id_fk          INTEGER,
    line_name           VARCHAR(100),
    group_code          VARCHAR(30),
    group_name          VARCHAR(100),
    -- Measures
    quantity            NUMERIC(10,2)   NOT NULL,
    unit_price          NUMERIC(15,2)   NOT NULL,
    line_total          NUMERIC(15,2)   NOT NULL
);

COMMENT ON TABLE  fact_sales IS 'Flat denormalized analytics fact table pre-joining all dimensions for BI dashboards and ML.';

-- Indexes for common analytical dimensions
CREATE INDEX idx_fact_date         ON fact_sales(order_date);
CREATE INDEX idx_fact_year_month   ON fact_sales(fiscal_year, fiscal_month);
CREATE INDEX idx_fact_year_quarter ON fact_sales(fiscal_year, fiscal_quarter);
CREATE INDEX idx_fact_customer     ON fact_sales(customer_code);
CREATE INDEX idx_fact_product      ON fact_sales(product_code);
CREATE INDEX idx_fact_group        ON fact_sales(group_code);
CREATE INDEX idx_fact_province     ON fact_sales(province_id);
CREATE INDEX idx_fact_so           ON fact_sales(so_number);


-- ============================================================
-- 10. ANALYTICAL VIEWS
-- ============================================================

-- View: Monthly sales by Level-1 product group
CREATE VIEW v_monthly_by_group AS
SELECT
    fiscal_year,
    fiscal_month,
    group_code,
    group_name,
    COUNT(DISTINCT so_number)   AS order_count,
    SUM(quantity)               AS total_qty,
    SUM(line_total)             AS total_revenue,
    ROUND(AVG(unit_price), 0)   AS avg_unit_price
FROM fact_sales
GROUP BY fiscal_year, fiscal_month, group_code, group_name;

COMMENT ON VIEW v_monthly_by_group IS 'Monthly sales by Level-1 product group — used for trend and seasonality analysis';


-- View: Quarterly sales by dealer (for RFM)
CREATE VIEW v_customer_period AS
SELECT
    fiscal_year,
    fiscal_quarter,
    customer_code,
    customer_name,
    province_name,
    region,
    COUNT(DISTINCT so_number)   AS order_count,
    SUM(quantity)               AS total_qty,
    SUM(line_total)             AS total_revenue,
    MAX(order_date)             AS last_order_date,
    MIN(order_date)             AS first_order_date
FROM fact_sales
GROUP BY fiscal_year, fiscal_quarter, customer_code, customer_name, province_name, region;

COMMENT ON VIEW v_customer_period IS 'Quarterly dealer summary — foundation for RFM segmentation and churn detection';


-- View: Monthly sales by SKU x color
CREATE VIEW v_sku_monthly AS
SELECT
    fiscal_year,
    fiscal_month,
    product_code,
    product_name,
    color,
    line_name,
    group_code,
    SUM(quantity)               AS total_qty,
    SUM(line_total)             AS total_revenue,
    COUNT(DISTINCT so_number)   AS order_count
FROM fact_sales
GROUP BY fiscal_year, fiscal_month, product_code, product_name, color, line_name, group_code;

COMMENT ON VIEW v_sku_monthly IS 'Monthly SKU x color sales — used for color and variant trend analysis';


-- View: Dealer inactivity proxy for churn detection
CREATE VIEW v_customer_activity AS
SELECT
    c.customer_code,
    c.customer_name,
    c.province_id,
    p.province_name,
    p.region,
    COUNT(DISTINCT so.so_number)    AS total_orders,
    SUM(ol.line_total)              AS total_revenue,
    MIN(so.order_date)              AS first_order_date,
    MAX(so.order_date)              AS last_order_date,
    CURRENT_DATE - MAX(so.order_date) AS days_since_last_order
FROM customer c
LEFT JOIN sales_order so ON so.customer_code = c.customer_code
LEFT JOIN order_line   ol ON ol.order_id = so.order_id
LEFT JOIN province      p ON p.province_id = c.province_id
GROUP BY c.customer_code, c.customer_name, c.province_id, p.province_name, p.region;

COMMENT ON VIEW v_customer_activity IS 'Lifetime dealer activity summary — used for churn signal detection';


-- ============================================================
-- 11. TRIGGER: Auto-update sales_order totals
-- ============================================================
CREATE OR REPLACE FUNCTION fn_update_order_totals()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    UPDATE sales_order
    SET
        total_amount   = (SELECT COALESCE(SUM(line_total),  0) FROM order_line WHERE order_id = NEW.order_id),
        total_quantity = (SELECT COALESCE(SUM(quantity)::INTEGER, 0) FROM order_line WHERE order_id = NEW.order_id),
        line_count     = (SELECT COUNT(*) FROM order_line WHERE order_id = NEW.order_id)
    WHERE order_id = NEW.order_id;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_order_line_after_insert
AFTER INSERT OR UPDATE OR DELETE ON order_line
FOR EACH ROW EXECUTE FUNCTION fn_update_order_totals();

COMMENT ON FUNCTION fn_update_order_totals IS 'Automatically updates total_amount, total_quantity, and line_count on sales_order after order_line changes';

-- ============================================================
-- 12. EMAIL LOG  (email_log)
-- ============================================================
CREATE TABLE email_log (
    id                  SERIAL          PRIMARY KEY,
    message_id          TEXT            UNIQUE,
    from_address        TEXT,
    received_at         TIMESTAMP,
    attachment_name     TEXT,
    processing_status   TEXT            NOT NULL,
    created_at          TIMESTAMPTZ     DEFAULT NOW()
);

COMMENT ON TABLE  email_log                IS 'Audit log of processed email orders — tracks idempotency via message_id';
COMMENT ON COLUMN email_log.message_id     IS 'RFC 2822 Message-ID — used as unique dedup key';
COMMENT ON COLUMN email_log.processing_status IS 'Success | Failed (reason)';

CREATE INDEX idx_email_log_status ON email_log(processing_status);
