# 📦 Supply-Chain-Command


An end-to-end **Procurement Analytics & What-If Savings Simulator** built in **Microsoft Excel** and **SQL (3NF Relational Schema)**. This dual-stack project transforms raw purchase order (PO) logs across 4 Indian manufacturing hubs into executive KPI scorecards, automated vendor tiering, and live cost-reduction simulations.

---

## 🎥 Project Walkthrough & Live Demo

> **[▶️ Watch the Full Video Walkthrough Here](https://your-video-link-here.com)**  
---

## 📋 Table of Contents
- [Project Walkthrough & Live Demo](#-project-walkthrough--live-demo)
- [Project Overview](#-project-overview)
- [Key Business Insights (Q4 2026)](#-key-business-insights-q4-2026)
- [Database Architecture (3NF)](#-database-architecture-3nf)
- [Excel Dashboard & Simulator Features](#-excel-dashboard--simulator-features)
- [Repository Structure](#-repository-structure)
- [How to Run](#-how-to-run)

---

## 🎯 Project Overview
Procurement teams often struggle with fragmented PO tracking, hidden cost overruns, and delayed vendor accountability. This project solves that by providing a **Single Source of Truth** across both an interactive Excel Command Center and a normalized SQL database:

* **Excel Workbook (`Supply_Chain_Command_Center_v2.xlsx`):** Features multi-criteria live data slicers, a dynamic chart metric switcher, automated SLA/quality status flags, and an interactive **What-If Savings Simulator**.
* **SQL Analytics Suite (`supply_chain_command_center.sql`):** Implements a 3NF schema with `CHECK` constraints, CTEs, window functions (`OVER()`, `DENSE_RANK()`), and a production reporting view (`vw_command_center_master`) that mirrors every Excel KPI.

---

## 📊 Key Business Insights (Q4 2026)

Based on **16 Purchase Orders** (15 active, 1 cancelled) tracked between **October and December 2026**:

| KPI Metric | Value | Operational Takeaway |
| :--- | :--- | :--- |
| **Active PO Spend** | **₹3,59,030** | Concentrated in Raw Materials (28.5%) and IT Hardware (23.3%). |
| **Net Budget Variance** | **-₹1,930** | Overall budget overrun driven heavily by Logistics rate hikes (-₹6,600). |
| **On-Time Delivery (OTD)** | **87.5% – 90.0%** | Strong performance across Mumbai, Bengaluru, and Delhi NCR; Pune Hub lags at 50%. |
| **Quality Pass Rate** | **76.9%** | 7 defective units logged across Raw Materials (5) and Packaging (2). |
| **At-Risk / Hold POs** | **3 POs** | 1 Delayed (`PO-5013`) and 2 on Quality Hold (`PO-5006`, `PO-5015`) require immediate intervention. |

### 🏭 Vendor & Plant Performance Highlights
* **Top Performing Vendors (Tier 1 - Preferred):** **Nova Tech Supplies** (₹83,750 spend, 100% OTD, 0% defects) and **GreenPack Solutions** (₹64,650 spend, ₹1,950 net savings).
* **Vendor Risk Alert (Tier 3 - At Risk):** **SwiftMove Logistics** recorded **0% On-Time Delivery** and **-₹6,600** in negative budget variance across all 3 orders.
* **What-If Simulator Impact:** Negotiating a **6% bulk discount** alongside a **50% defect reduction** (at ₹400/unit rework cost) yields **₹22,941.80 in quarterly savings**, scaling to **₹91,767.20 annualized**.

---

## 🗄️ Database Architecture (3NF)

The SQL schema enforces data integrity via primary/foreign keys and domain `CHECK` constraints, feeding into a unified reporting view:

```text
+-----------------------+       +-----------------------------------+       +-------------------------+

|       vendors         |       |          purchase_orders          |       |  simulator_parameters   |
+-----------------------+       +-----------------------------------+       +-------------------------+

| PK vendor_id          |1-----*| PK po_number                      |       | PK scenario_id          |
|    vendor_name        |       | FK vendor_id                      |       |    bulk_discount_pct    |
|    primary_category   |       |    po_date, category              |       |    defect_cut_pct       |
|    payment_terms      |       |    plant_location, po_status      |       |    rework_cost_per_unit |
+-----------------------+       |    budget_unit_cost, ordered_qty  |       |    annual_multiplier    |

                                |    actual_unit_cost, defective_qty|       +-------------------------+
                                |    promised_days, actual_days     |                    |
                                +-----------------------------------+                    |

                                                  |                                      |
                                                  +------------------+-------------------+
                                                                     | (CROSS JOIN)
                                                                     v
                                                 +---------------------------------------+

                                                 |       vw_command_center_master        |
                                                 |  (KPIs, Vendor Tiers, SLA & Simulator)|
                                                 +---------------------------------------+
```

---

## ⚡ Excel Dashboard & Simulator Features

1. **Multi-Dimensional Live Slicers:** Filter KPIs and tables dynamically by *PO Status, Category, Plant Site, Vendor, Quality Check,* and *PO Month*.
2. **Dynamic Chart Metric Switcher:** Toggle visual breakdowns seamlessly between **Active Spend (INR)**, **PO Count**, and **Net Savings (INR)**.
3. **Automated Vendor Tiering Matrix:** Evaluates supplier SLA compliance and defect rates to classify vendors into `Tier 1 - Preferred`, `Tier 2 - Standard`, or `Tier 3 - At Risk`.
4. **Interactive What-If Savings Simulator:** Adjust *Bulk Discount %*, *Defect Cut %*, *Rework Cost/Unit*, and *Annual Multiplier* in real time to forecast quarterly and annual cost reductions.

---

## 📁 Repository Structure

```text
├── Supply_Chain_Command_Center_v2.xlsx   # Interactive Excel Dashboard, PO Log, Vendor Master & Simulator
├── supply_chain_command_center.sql       # Complete DDL, DML, Analytical Queries (Q1-Q5) & Master View (Q6)
├── assets/
│   ├── dashboard_preview.png             # Screenshot of the Excel Command Center
│   └── project_walkthrough.mp4           # Demo walkthrough video
└── README.md                             # Project documentation
```

---

## 🚀 How to Run

### Option 1: SQL Analytics Script
Compatible with **PostgreSQL, MySQL 8.0+, SQLite Online, and DB Fiddle**:
1. Open your preferred SQL environment.
2. Copy and execute the full contents of `supply_chain_command_center.sql`.
3. Query `SELECT * FROM vw_command_center_master;` or run Queries `Q1` through `Q5` to inspect KPI cards, plant breakdowns, vendor tiers, and simulator outputs.

### Option 2: Excel Command Center
1. Open `Supply_Chain_Command_Center_v2.xlsx` in Microsoft Excel (2019 or Microsoft 365 recommended).
2. Use the **Left Control Sidebar** to slice PO metrics or test new cost-saving scenarios in the What-If Simulator.
3. Append new records to the **Purchase Order & Inbound Delivery Log**—all SLA statuses, quality flags, and dashboard KPIs update automatically.

