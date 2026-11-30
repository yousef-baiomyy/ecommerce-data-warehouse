# E-Commerce Data Warehouse — End-to-End (SQL Server)

An end-to-end data warehouse built in **SQL Server / SSMS**: from a 9-table OLTP e-commerce database to a **Kimball star schema**, with a full **ETL pipeline** (staging → profiling → cleaning → loading), **validation tests**, and **analytical SQL** answering 7 business questions.

![Star Schema](images/star_schema.png)

---

## Business Questions

1. What is the monthly completed sales amount?
2. Which product categories generate the highest sales?
3. Who are the top customers by sales value?
4. Which shipping cities generate the highest sales?
5. Which products sell the most units?
6. Which payment methods are used most frequently?
7. What is the order cancellation rate?

---

## Architecture

```
EcommerceOLTP (source, 9 tables)
        │  Extract
        ▼
stg schema (raw copies + ETL metadata)
        │  Profile → Clean → Lookup surrogate keys
        ▼
EcommerceDW (star schema: 1 fact + 6 dimensions)
        │
        ▼
Validation tests  +  Analytical queries
```

---

## Dimensional Model

| Item | Design |
|---|---|
| Business process | Sales |
| Grain | One row per order line (OrderItem) |
| Fact table | `FactSales` — Quantity, UnitPrice, LineTotal (+ OrderID, OrderItemID) |
| Dimensions | `DimDate`, `DimCustomer`, `DimProduct`, `DimGeography`, `DimPaymentMethod`, `DimOrderStatus` |
| Keys | Surrogate keys (`IDENTITY`) in every dimension; `DateKey` = YYYYMMDD; source IDs kept for lookups |
| Role-playing | `Cities` serves both customer home city (flattened into `DimCustomer`) and shipping city (`FactSales.ShippingGeographyKey`) |
| Denormalization | Category flattened into `DimProduct`; Country flattened into `DimGeography` / `DimCustomer` |

---

## ETL Pipeline

| Step | Script | What it does |
|---|---|---|
| 1 | `01_Create_DW.sql` | Creates the warehouse: 6 dimensions + fact, PKs, FKs, `UNIQUE` and `CHECK` constraints |
| 2 | `02_Staging.sql` | Copies all 9 source tables into a `stg` schema with ETL metadata (`ETL_LoadDate`, `ETL_SourceTable`); re-runnable |
| 3 | `03_Profiling.sql` | Data-quality report: NULLs, extra spaces (`DATALENGTH` vs `TRIM`), duplicate keys, orphan foreign keys, `LineTotal = Quantity × Price` |
| 4 | `04_Load_Dimensions.sql` | Cleans and loads dimensions (`TRIM`, `NULL → 'Unknown'`, flattening joins); generates a 723-day date dimension |
| 5 | `05_Load_Fact.sql` | Loads `FactSales` with surrogate-key lookups at the order-line grain + source-to-target reconciliation |
| 6 | `06_Validation.sql` | PASS/FAIL test report |
| 7 | `07_Analytics.sql` | SQL answers to the 7 business questions |

All loads use `WHERE NOT EXISTS`, so every script can be re-run without creating duplicates.

Source-to-target mapping: [`08_Mapping_and_Model.txt`](08_Mapping_and_Model.txt)

---

## Data Quality Findings

![Data Profiling](images/data_profiling.png)

| Check | Result | Decision |
|---|---|---|
| Customers with NULL email | 10 | Replaced with `'Unknown'` (keeps their sales in reports) |
| Customers with NULL phone | 7 | Replaced with `'Unknown'` |
| Extra spaces, duplicate keys, orphan FKs, wrong line totals | 0 | No action needed; `TRIM` still applied on load |
| Repeated customer names | Present | Kept — different customers (different IDs); analysis groups by key, not by name |

---

## Validation

![Reconciliation](images/reconciliation.png)

| Test | Source | Warehouse | Result |
|---|---|---|---|
| Order lines | 1,330 | 1,330 | PASS |
| Total sales | 6,758,857.76 | 6,758,857.76 | PASS |
| Dimension row counts (customers, products, cities, payment methods, statuses) | match | match | PASS |
| Duplicate keys / orphan FKs / wrong LineTotal / rejected rows | — | 0 | PASS |
| Spot-check of order 1001 (source vs warehouse) | — | identical | PASS |

![Validation Report](images/validation.png)

---

## Analytics

![Monthly Sales](images/analytics_q1.png)

Assumptions:
- "Sales" questions (Q1–Q5) count **Completed** orders only.
- Payment usage (Q6) and cancellation rate (Q7) count **orders** (`COUNT(DISTINCT OrderID)`), not order lines, across all statuses.

---

## How to Run

1. Run `Ecommerce_OLTP_Database.sql` to create the source database `EcommerceOLTP`.
2. Run scripts `01` → `07` in order in SSMS.

---

## Repository Structure

```
├── Ecommerce_OLTP_Database.sql   # source OLTP database (provided)
├── 01_Create_DW.sql
├── 02_Staging.sql
├── 03_Profiling.sql
├── 04_Load_Dimensions.sql
├── 05_Load_Fact.sql
├── 06_Validation.sql
├── 07_Analytics.sql
├── 08_Mapping_and_Model.txt      # dimensional model + source-to-target mapping
└── images/
```

---

## Skills

Dimensional modeling (Kimball, star schema, grain, surrogate keys, role-playing dimensions) · ETL design (staging, profiling, cleansing, idempotent loads, lookups) · Data validation and reconciliation · T-SQL (joins, subqueries, `NOT EXISTS`, `CASE`, aggregation, loops)

---

## Credits

Project brief and source dataset (synthetic) from **Mohamed Khaled**'s Data Warehouse mini project.
