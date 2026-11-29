<div align="center">

<img src="assets/banner.png" alt="Xe Đạp Thống Nhất — Data Explorers 2026 Banner" width="100%"/>

# Xe Đạp Thống Nhất — Data Explorers 2026 (Vòng 2)

**Hệ Thống Dữ Liệu Toàn Trình: Tự Động Hóa Đơn Hàng, Medallion Warehouse, Power BI & Dự Báo Nhu Cầu**

*Xử lý tự động 1,132/1,132 đơn hàng Email/PDF bằng Apache Airflow & PostgreSQL, hợp nhất 25,754 dòng Gold Fact Sales cho 6 Power BI Dashboards và chiến lược Q2/2026.*

<br/>

<p align="center">
  <a href="https://github.com/Faewon/DataExplorers2026V2-Aura-Farmers"><img src="https://img.shields.io/badge/Data%20Explorers%202026-3rd%20Prize%20%C2%B7%20Aura%20Farmers-059669.svg?style=for-the-badge" alt="Aura Farmers 3rd Prize"/></a>
  <a href="https://airflow.apache.org/"><img src="https://img.shields.io/badge/Orchestration-Airflow%202.8.1-017CEE.svg?style=for-the-badge&logo=apacheairflow&logoColor=white" alt="Apache Airflow"/></a>
  <a href="https://www.postgresql.org/"><img src="https://img.shields.io/badge/Warehouse-PostgreSQL%2013%20Medallion-4169E1.svg?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL"/></a>
  <a href="https://powerbi.microsoft.com/"><img src="https://img.shields.io/badge/BI-6%20Power%20BI%20Dashboards-F2C811.svg?style=for-the-badge&logo=powerbi&logoColor=black" alt="Power BI"/></a>
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/Infra-Docker%20Compose-2496ED.svg?style=for-the-badge&logo=docker&logoColor=white" alt="Docker Compose"/></a>
  <a href="README_ENGLISH.md"><img src="https://img.shields.io/badge/Language-English%20README-475569.svg?style=for-the-badge" alt="English README"/></a>
</p>

[Tổng Quan](#tổng-quan-dự-án) •
[Kiến Trúc Medallion](#kiến-trúc-hệ-thống) •
[Hạng Mục A: ETL](#hạng-mục-a--xử-lý-đơn-hàng-tự-động) •
[Hạng Mục B: Dashboards](#hạng-mục-b--dashboards--insights) •
[Hạng Mục C: Dự Báo](#hạng-mục-c--dự-báo--chiến-lược) •
[Cài Đặt](#hướng-dẫn-cài-đặt--vận-hành) •
[Tài Liệu](#trung-tâm-tài-liệu)

</div>

---

> [!IMPORTANT]
> **BÀI TOÁN DOANH NGHIỆP — XE ĐẠP THỐNG NHẤT (THỐNG NHẤT BIKE)**
>
> Là doanh nghiệp sản xuất và phân phối xe đạp quy mô lớn với **200+ SKU**, **5 nhóm sản phẩm** và mạng lưới **798 đại lý** toàn quốc, Xe Đạp Thống Nhất trước đây chưa có dashboard quản trị, chưa có hệ thống dự báo tự động, và toàn bộ đơn hàng từ email phải nhập tay vào ERP.
>
> **Team Aura Farmers** xây dựng nền tảng dữ liệu toàn trình theo kiến trúc **Medallion (Bronze → Silver → Gold)** giải quyết trọn vẹn 3 bài toán: **Vận hành tự động (A)**, **Phân tích điều hành (B)** và **Dự báo & Chiến lược Q2/2026 (C)**.

> [!NOTE]
> **Lưu ý kỹ thuật về dữ liệu thời gian:** Bộ dữ liệu có khoảng gián đoạn giữa Q1/2025 và Q1/2026. Các thước đo Power BI sử dụng `YearMonth_Label` (text) + `YearMonth_Sort` (int) thay cho `PREVIOUSMONTH()` nhằm đảm bảo trục thời gian và phép so sánh MoM/YoY chính xác.

---

## Tổng Quan Dự Án

### Chỉ Số Vận Hành Tổng Thể (T1/2025 – T3/2026)

| Chỉ Số | Giá Trị | Ghi Chú |
| :--- | :--- | :--- |
| **Tổng doanh thu** | **109 tỷ VND** | Toàn hệ thống 200+ SKU |
| **Số đơn hàng** | **3,000+** | Hợp nhất lịch sử & đơn tự động T3/2026 |
| **Sản lượng bán** | **72,000 SP** | 5 nhóm sản phẩm chính |
| **Đại lý hoạt động** | **807** | Chuẩn hóa địa lý 797/798 khách hàng |
| **Email T3/2026 xử lý** | **1,132 / 1,132 (100%)** | 0 lỗi, vượt 100% kiểm tra hợp lệ |

### Lưới Năng Lực Cốt Lõi

| A · Tự Động Hóa ERP (ETL) | B · Medallion Warehouse | B · 6 Power BI Dashboards | C · Dự Báo & Chiến Lược |
| :--- | :--- | :--- | :--- |
| • Apache Airflow 2.8.1 (8 tasks song song)<br/>• Đọc MIME `.eml` + trích PDF (`pdfplumber`)<br/>• Validate công thức & product master<br/>• Idempotent upsert + auto-routing | • **Bronze:** Dữ liệu thô PostgreSQL 13<br/>• **Silver:** 797/798 khách hàng & 34 tỉnh<br/>• **Gold:** `gold_fact_sales` (25,754 dòng)<br/>• Docker Compose 5 services | • Tổng quan kinh doanh & Thời gian<br/>• BCG Matrix sản phẩm & màu sắc<br/>• RFM, Pareto & Cohort Retention đại lý<br/>• Heatmap địa lý & Trạng thái ETL | • Dự báo Q2/2026: **~65–75 tỷ VND**<br/>• Ma trận 6 hành động ưu tiên<br/>• Tái kích hoạt 100 đại lý At Risk<br/>• Rút gọn danh mục về 15 màu chủ lực |

---

## Kiến Trúc Hệ Thống

```mermaid
flowchart TD
    subgraph Ingest["HẠNG MỤC A · TỰ ĐỘNG HÓA ĐƠN HÀNG (AIRFLOW + DOCKER)"]
        EML["1,132 Email .eml + PDF<br/>(maildata/incoming/)"]
        Extract["extract.py<br/>(MIME RFC 2047 + pdfplumber)"]
        Validate["validators.py<br/>(qty x price = total, Product Master)"]
        Route["router.py<br/>(processed/ vs failed/ + email_log)"]
    end

    subgraph Medallion["POSTGRESQL 13 · MEDALLION DATA WAREHOUSE"]
        Bronze[("Bronze Layer<br/>sales_order, order_line, email_log")]
        Silver[("Silver Layer<br/>silver_customer_geo (797/798), silver_province (34)")]
        Gold[("Gold Layer<br/>gold_fact_sales (25,754 rows)")]
    end

    subgraph Analytics["HẠNG MỤC B & C · BI & FORECASTING"]
        PBI["6 Power BI Dashboards<br/>(RFM, Cohort, BCG, Heatmap)"]
        Forecast["Part_3.ipynb<br/>(Dự báo Q2/2026 ~65-75 tỷ VND)"]
        Strategy["Ma Trận 6 Hành Động Chiến Lược<br/>(Report_AuraFarmers_DataExplorersV2.pdf)"]
    end

    EML --> Extract --> Validate
    Validate --> Bronze
    Validate --> Route
    Bronze --> Silver --> Gold
    Gold --> PBI
    Gold --> Forecast --> Strategy
```

---

## Hạng Mục A — Xử Lý Đơn Hàng Tự Động

DAG **`email_order_pipeline`** xử lý song song tối đa **8 mapped tasks** (Dynamic Task Mapping) trên Airflow:

```mermaid
flowchart LR
    List["list_eml_files"] --> Map["process_single_email<br/>(x8 parallel mapped tasks)"]
    Map --> Sum["summarize_results"]
    Sum --> Sil["run_silver_layer"]
    Sil --> Fact["refresh_fact_sales"]
    Fact --> Gold["refresh_gold_fact_sales"]
```

| Module (`A. Xử lý đơn hàng tự động/src/`) | Chức Năng |
| :--- | :--- |
| `extract.py` | Decode MIME headers (RFC 2047), trích file PDF đính kèm, đọc bảng chi tiết bằng `pdfplumber` |
| `validators.py` | Kiểm tra trường bắt buộc, đối chiếu `qty × price = total`, tổng khớp email body và `product` master |
| `loaders.py` | Upsert `sales_order`, replace `order_line` (idempotent), ghi nhận trạng thái vào `email_log` |
| `router.py` | Điều hướng file sang `processed/` hoặc `failed/`, dọn dẹp file PDF tạm |
| `silver.py` / `warehouse.py` | Chuẩn hóa tên đại lý/địa lý (Silver) và làm mới bảng `gold_fact_sales` |

---

## Hạng Mục B — Dashboards & Insights

### 6 Insights Kinh Doanh Trọng Tâm

| # | Insight | Phát Hiện Định Lượng & Hàm Ý Hành Động |
| :---: | :--- | :--- |
| **1** | **Mùa vụ tháng 3 có thể dự báo** | T3/2026 đạt **40.8 tỷ VND (+110% MoM)**, lặp lại chu kỳ 2 năm liên tiếp → cần chuẩn bị tồn kho từ tháng 1. |
| **2** | **Rủi ro tập trung doanh thu** | Top 20% (~159 đại lý) đóng góp **68% doanh thu**; **280 đại lý At Risk** đe dọa 15–20% doanh thu. |
| **3** | **Miền Nam bị bỏ ngỏ** | Chỉ chiếm **5.5% (~6 tỷ VND)**, TP.HCM đứng thứ 7 → dư địa mở rộng lớn nhất toàn quốc. |
| **4** | **Xe thể thao mất thị phần** | Xe Nhôm **-65%**, Thép **-38% YoY** dù toàn thị trường tăng **+120%**. |
| **5** | **Chất lượng đại lý mới 2026 cải thiện** | Cohort 2026-T1 đạt retention T+2 **74.5%** so với **45.7%** của Cohort 2025-T1. |
| **6** | **Quảng Ngãi bứt phá ~11×** | Tăng trưởng nhanh nhất hệ thống → nhân rộng mô hình sang Bình Định và Quảng Nam. |

### Bộ Sưu Tập 6 Power BI Dashboards (`gold_fact_sales`)

<div align="center">
  <table>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/T%E1%BB%95ng%20Quan%20Kinh%20Doanh.jpg" alt="Tổng Quan Kinh Doanh" width="100%"/>
        <br/><sub><b>1. Tổng Quan Kinh Doanh:</b> 109 tỷ · 3K+ đơn · 72K SP · 807 đại lý</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20Th%E1%BB%9Di%20GIan.jpg" alt="Phân Tích Thời Gian" width="100%"/>
        <br/><sub><b>2. Phân Tích Thời Gian:</b> Xu hướng MoM, YoY theo nhóm sản phẩm</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20S%E1%BA%A3n%20Ph%E1%BA%A9m.jpg" alt="Phân Tích Sản Phẩm" width="100%"/>
        <br/><sub><b>3. Phân Tích Sản Phẩm:</b> Cơ cấu doanh thu, BCG Matrix & màu sắc</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20%C4%90%E1%BA%A1i%20L%C3%BD.jpg" alt="Phân Tích Đại Lý" width="100%"/>
        <br/><sub><b>4. Phân Tích Đại Lý:</b> RFM Segmentation, Pareto & Cohort Retention</sub>
      </td>
    </tr>
    <tr>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Ph%C3%A2n%20T%C3%ADch%20%C4%90%E1%BB%8Ba%20L%C3%BD.jpg" alt="Phân Tích Địa Lý" width="100%"/>
        <br/><sub><b>5. Phân Tích Địa Lý:</b> Heatmap tỉnh/vùng & tăng trưởng khu vực</sub>
      </td>
      <td width="50%" align="center">
        <img src="B.%20Dashboards%20v%C3%A0%20Insights/dashboard/Tr%E1%BA%A1ng%20Th%C3%A1i%20V%E1%BA%ADn%20H%C3%A0nh.jpg" alt="Trạng Thái Vận Hành" width="100%"/>
        <br/><sub><b>6. Trạng Thái Vận Hành:</b> Pipeline ETL & 1,132 email (100% success)</sub>
      </td>
    </tr>
  </table>
</div>

---

## Hạng Mục C — Dự Báo & Chiến Lược

**Tổng doanh thu dự báo Q2/2026: `~65–75 tỷ VND`** *(Mục tiêu điều hành Q2: 120 tỷ · 80K SP · Xe phổ thông ≤68% · At Risk ≤250 đại lý)*

| Nhóm Sản Phẩm | Q1/2026 (tỷ VND) | Dự Báo Q2/2026 (tỷ VND) | Tỷ Trọng |
| :--- | :---: | :---: | :---: |
| **Xe phổ thông** | 43.06 | ~42 – 49 | ~54% |
| **Xe trẻ em nhóm 1** | 9.21 | ~8 – 10 | ~11% |
| **Xe thể thao thép** | 2.97 | ~3 – 4 | ~4% |
| **Xe thể thao nhôm** | 1.94 | ~1.5 – 2.5 | ~2% |
| **Xe trẻ em nhóm 2** | 2.20 | ~2 – 3 | ~3% |

### Ma Trận 6 Hành Động Chiến Lược Ưu Tiên

| # | Hành Động | KPI Mục Tiêu |
| :---: | :--- | :--- |
| **1** | Chuẩn bị tồn kho Q3 từ tháng 6 | Không stock-out top 5 dòng trong T3/2027 |
| **2** | Tái kích hoạt 100 đại lý *At Risk* đầu Q2 | Active dealers ≥ 450 cuối Q2/2026 |
| **3** | Mở rộng Miền Trung: Nghệ An, Hà Tĩnh, Quảng Ninh | +20 đại lý Miền Trung trong Q2 |
| **4** | Đẩy mạnh dòng *Stars* (GN 06-24 2.0, Xe Nữ, Bunny 16) | Nhóm Stars đạt 35% tổng doanh thu |
| **5** | Tối ưu danh mục màu — rút gọn về 15 màu chủ lực | Giảm 15% chi phí tồn kho |
| **6** | EOL các dòng *BCG Dogs* suy giảm >80% | Giải phóng công suất sản xuất cho *Stars* |

---

## Hướng Dẫn Cài Đặt & Vận Hành

### 1. Khởi chạy Pipeline ETL (Hạng mục A — Docker & Airflow)

```bash
git clone https://github.com/Faewon/DataExplorers2026V2-Aura-Farmers.git
cd "DataExplorers2026V2-Aura-Farmers/A. Xử lý đơn hàng tự động"

# Đặt các file .eml vào thư mục maildata/incoming/, sau đó khởi chạy 5 services
docker compose up -d

# Kích hoạt DAG xử lý đơn hàng
airflow dags trigger email_order_pipeline

# Xác nhận kết quả trong PostgreSQL
psql -U postgres -d tnbike -c "SELECT COUNT(*) FROM email_log WHERE status='success';"
```

### 2. Chạy Notebook Dự Báo (Hạng mục C)

```bash
cd "C. Dự báo nhu cầu và Chiến lược"
python3 -m pip install -r requirements.txt
jupyter notebook Part_3.ipynb
```

---

## Cấu Trúc Thư Mục

```text
DataExplorers2026V2-Aura-Farmers/
|-- assets/
|   `-- banner.png                            # README hero banner
|-- A. Xử lý đơn hàng tự động/
|   |-- airflow/dags/email_pipeline_dag.py    # DAG chính xử lý song song 8 mapped tasks
|   |-- init-scripts/                         # 01-05 SQL tạo bảng Bronze, Silver, Gold
|   |-- src/                                  # extract, validators, loaders, router, silver, warehouse
|   |-- docker-compose.yml                    # Stack 5 services (Airflow + PostgreSQL 13)
|   `-- tnbike_database_schema.md             # Tài liệu schema toàn bộ database
|-- B. Dashboards và Insights/
|   |-- dashboard/                            # PowerBIDashboard.pbix + 6 ảnh dashboard xuất bản
|   `-- docs/                                 # BaoCaoKyThuat_HangMucB.md & Insights.md
|-- C. Dự báo nhu cầu và Chiến lược/
|   |-- Part_3.ipynb                          # Notebook dự báo nhu cầu Q2/2026 & chiến lược
|   `-- requirements.txt
|-- Data/                                     # 13 file CSV nguồn & bảng Silver/Gold
|-- README.md                                 # Tài liệu chính (Tiếng Việt)
|-- README_ENGLISH.md                         # Full English Documentation
`-- Report_AuraFarmers_DataExplorersV2.pdf    # Báo cáo thuyết trình hoàn chỉnh (PDF)
```

---

## Trung Tâm Tài Liệu

| Tài Liệu | Nội Dung |
| :--- | :--- |
| [English README](README_ENGLISH.md) | Phiên bản tiếng Anh đầy đủ của dự án |
| [Database Schema](A.%20X%E1%BB%AD%20l%C3%BD%20%C4%91%C6%A1n%20h%C3%A0ng%20t%E1%BB%B1%20%C4%91%E1%BB%99ng/tnbike_database_schema.md) | Sơ đồ bảng Bronze, Silver (`silver_customer_geo`, `silver_province`) và Gold (`gold_fact_sales`) |
| [Báo Cáo Kỹ Thuật Hạng Mục B](B.%20Dashboards%20v%C3%A0%20Insights/docs/BaoCaoKyThuat_HangMucB.md) | Chi tiết mô hình dữ liệu Power BI, DAX measures và cách xử lý gián đoạn thời gian |
| [Tổng Hợp 6 Insights](B.%20Dashboards%20v%C3%A0%20Insights/docs/Insights.md) | Phân tích chuyên sâu mùa vụ, đại lý, địa lý và danh mục sản phẩm |
| [Báo Cáo Hoàn Chỉnh (PDF)](Report_AuraFarmers_DataExplorersV2.pdf) | Bản báo cáo tổng hợp Team Aura Farmers — Data Explorers 2026 Vòng 2 |
