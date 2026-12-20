-- ============================================================================
-- SUPPLY CHAIN & PROCUREMENT COMMAND CENTER v2 (COMPLETE SQL SCRIPT)
-- Matches: Supply_Chain_Command_Center_v2.xlsx
-- Compatible with: SQLite Online, DB Fiddle, PostgreSQL, MySQL 8.0+
-- ============================================================================

-- 1. CLEANUP EXISTING OBJECTS
DROP VIEW IF EXISTS vw_command_center_master;
DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS vendors;
DROP TABLE IF EXISTS simulator_parameters;

-- 2. CREATE TABLES (3NF NORMALIZED SCHEMA)
CREATE TABLE vendors (
    vendor_id VARCHAR(10) PRIMARY KEY,
    vendor_name VARCHAR(100) NOT NULL,
    primary_category VARCHAR(50) NOT NULL,
    payment_terms VARCHAR(20) NOT NULL
);

CREATE TABLE purchase_orders (
    po_number VARCHAR(12) PRIMARY KEY,
    po_date DATE NOT NULL,
    vendor_id VARCHAR(10) NOT NULL,
    category VARCHAR(50) NOT NULL CHECK (category IN ('Raw Materials', 'IT Hardware', 'Packaging', 'Logistics', 'Office Supplies')),
    plant_location VARCHAR(50) NOT NULL CHECK (plant_location IN ('Mumbai Plant', 'Pune Hub', 'Bengaluru Unit', 'Delhi NCR')),
    budget_unit_cost DECIMAL(10, 2) NOT NULL CHECK (budget_unit_cost >= 0),
    ordered_qty INT NOT NULL CHECK (ordered_qty > 0),
    defective_qty INT NOT NULL DEFAULT 0 CHECK (defective_qty >= 0),
    actual_unit_cost DECIMAL(10, 2) NOT NULL CHECK (actual_unit_cost >= 0),
    po_status VARCHAR(20) NOT NULL CHECK (po_status IN ('Delivered', 'In Transit', 'Delayed', 'Quality Hold', 'Cancelled')),
    promised_days INT NOT NULL CHECK (promised_days > 0),
    actual_days INT NOT NULL DEFAULT 0 CHECK (actual_days >= 0),
    CONSTRAINT fk_vendor FOREIGN KEY (vendor_id) REFERENCES vendors(vendor_id)
);

CREATE TABLE simulator_parameters (
    scenario_id VARCHAR(30) PRIMARY KEY,
    bulk_discount_pct DECIMAL(5, 4) NOT NULL,
    defect_cut_pct DECIMAL(5, 4) NOT NULL,
    rework_cost_per_unit DECIMAL(10, 2) NOT NULL,
    annual_multiplier INT NOT NULL
);

-- 3. INSERT MASTER & TRANSACTIONAL DATA (OCT - DEC 2026)
INSERT INTO vendors VALUES
('VND01', 'Apex Industrial', 'Raw Materials', 'Net 30'),
('VND02', 'Nova Tech Supplies', 'IT Hardware', 'Net 45'),
('VND03', 'GreenPack Solutions', 'Packaging', 'Net 15'),
('VND04', 'SwiftMove Logistics', 'Logistics', 'Net 30'),
('VND05', 'Metro Office Mart', 'Office Supplies', 'Immediate');

INSERT INTO purchase_orders VALUES
('PO-5001', '2026-10-03', 'VND01', 'Raw Materials', 'Mumbai Plant', 1200.00, 20, 0, 1150.00, 'Delivered', 5, 4),
('PO-5002', '2026-10-08', 'VND02', 'IT Hardware', 'Bengaluru Unit', 4500.00, 6, 0, 4400.00, 'Delivered', 7, 7),
('PO-5003', '2026-10-14', 'VND03', 'Packaging', 'Pune Hub', 180.00, 100, 2, 180.00, 'Delivered', 4, 4),
('PO-5004', '2026-10-21', 'VND04', 'Logistics', 'Delhi NCR', 2500.00, 8, 0, 2750.00, 'Delivered', 3, 5),
('PO-5005', '2026-10-27', 'VND05', 'Office Supplies', 'Mumbai Plant', 350.00, 30, 0, 340.00, 'Delivered', 3, 3),
('PO-5006', '2026-11-04', 'VND01', 'Raw Materials', 'Pune Hub', 1200.00, 25, 3, 1250.00, 'Quality Hold', 5, 6),
('PO-5007', '2026-11-09', 'VND02', 'IT Hardware', 'Mumbai Plant', 4500.00, 5, 0, 4350.00, 'Delivered', 7, 6),
('PO-5008', '2026-11-15', 'VND03', 'Packaging', 'Bengaluru Unit', 180.00, 120, 0, 170.00, 'Delivered', 4, 4),
('PO-5009', '2026-11-19', 'VND04', 'Logistics', 'Pune Hub', 2500.00, 10, 0, 2600.00, 'Delivered', 3, 4),
('PO-5010', '2026-11-24', 'VND05', 'Office Supplies', 'Delhi NCR', 350.00, 40, 0, 350.00, 'Cancelled', 3, 0),
('PO-5011', '2026-11-28', 'VND01', 'Raw Materials', 'Bengaluru Unit', 1200.00, 18, 0, 1180.00, 'Delivered', 5, 5),
('PO-5012', '2026-12-02', 'VND02', 'IT Hardware', 'Delhi NCR', 4500.00, 8, 0, 4450.00, 'In Transit', 7, 5),
('PO-5013', '2026-12-06', 'VND04', 'Logistics', 'Mumbai Plant', 2500.00, 12, 0, 2800.00, 'Delayed', 3, 6),
('PO-5014', '2026-12-10', 'VND03', 'Packaging', 'Mumbai Plant', 180.00, 150, 0, 175.00, 'Delivered', 4, 3),
('PO-5015', '2026-12-14', 'VND01', 'Raw Materials', 'Delhi NCR', 1200.00, 22, 2, 1220.00, 'Quality Hold', 5, 5),
('PO-5016', '2026-12-16', 'VND05', 'Office Supplies', 'Pune Hub', 350.00, 50, 0, 330.00, 'In Transit', 3, 2);

INSERT INTO simulator_parameters VALUES
('Command_Center_Base', 0.0600, 0.5000, 400.00, 4);

-- ============================================================================
-- 4. COMMAND CENTER ANALYTICAL & SIMULATOR QUERIES
-- ============================================================================

-- Q1: Top-Row Executive KPI Cards (Mirrors Command Center Rows 4-6)
SELECT 
    COUNT(po_number) AS filtered_pos,
    SUM(CASE WHEN po_status <> 'Cancelled' THEN ordered_qty * actual_unit_cost ELSE 0 END) AS active_po_spend,
    SUM(CASE WHEN po_status <> 'Cancelled' THEN (budget_unit_cost - actual_unit_cost) * ordered_qty ELSE 0 END) AS net_budget_variance,
    ROUND(
        SUM(CASE WHEN po_status = 'Delivered' AND actual_days <= promised_days THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(SUM(CASE WHEN po_status = 'Delivered' THEN 1 ELSE 0 END), 0), 1
    ) AS on_time_delivery_pct,
    ROUND(
        SUM(CASE WHEN po_status NOT IN ('Cancelled', 'In Transit') AND defective_qty = 0 THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(SUM(CASE WHEN po_status NOT IN ('Cancelled', 'In Transit') THEN 1 ELSE 0 END), 0), 1
    ) AS quality_pass_rate_pct,
    SUM(CASE WHEN po_status IN ('Delayed', 'Quality Hold') THEN 1 ELSE 0 END) AS delayed_or_hold_pos
FROM purchase_orders;

-- Q2: Plant Site Spend, Share %, OTD % & Defects (Mirrors Command Center Table 2)
SELECT 
    plant_location,
    COUNT(CASE WHEN po_status <> 'Cancelled' THEN po_number END) AS pos,
    SUM(CASE WHEN po_status <> 'Cancelled' THEN ordered_qty * actual_unit_cost ELSE 0 END) AS active_spend,
    ROUND(
        SUM(CASE WHEN po_status <> 'Cancelled' THEN ordered_qty * actual_unit_cost ELSE 0 END) * 100.0 /
        SUM(SUM(CASE WHEN po_status <> 'Cancelled' THEN ordered_qty * actual_unit_cost ELSE 0 END)) OVER (), 1
    ) AS spend_share_pct,
    ROUND(
        SUM(CASE WHEN po_status = 'Delivered' AND actual_days <= promised_days THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(SUM(CASE WHEN po_status = 'Delivered' THEN 1 ELSE 0 END), 0), 1
    ) AS otd_pct,
    SUM(defective_qty) AS total_defects
FROM purchase_orders
GROUP BY plant_location
ORDER BY active_spend DESC;

-- Q3: Dynamic Category Breakdown (Mirrors Sidebar Metric Switcher in Cell B18)
SELECT 
    category,
    COUNT(po_number) AS po_count,
    SUM(ordered_qty * actual_unit_cost) AS active_spend_inr,
    SUM((budget_unit_cost - actual_unit_cost) * ordered_qty) AS net_savings_inr,
    DENSE_RANK() OVER (ORDER BY SUM(ordered_qty * actual_unit_cost) DESC) AS spend_rank
FROM purchase_orders
WHERE po_status <> 'Cancelled'
GROUP BY category
ORDER BY active_spend_inr DESC;

-- Q4: Vendor Scorecard & Automated Tier Matrix (Mirrors Command Center Table 3)
WITH vendor_metrics AS (
    SELECT 
        v.vendor_id,
        v.vendor_name,
        v.primary_category,
        COUNT(CASE WHEN p.po_status <> 'Cancelled' THEN p.po_number END) AS filtered_pos,
        SUM(CASE WHEN p.po_status <> 'Cancelled' THEN p.ordered_qty * p.actual_unit_cost ELSE 0 END) AS active_spend,
        SUM(CASE WHEN p.po_status <> 'Cancelled' THEN (p.budget_unit_cost - p.actual_unit_cost) * p.ordered_qty ELSE 0 END) AS net_savings,
        ROUND(
            SUM(CASE WHEN p.po_status = 'Delivered' AND p.actual_days <= p.promised_days THEN 1 ELSE 0 END) * 100.0 /
            NULLIF(SUM(CASE WHEN p.po_status = 'Delivered' THEN 1 ELSE 0 END), 0), 1
        ) AS otd_pct,
        ROUND(
            SUM(p.defective_qty) * 100.0 / NULLIF(SUM(p.ordered_qty), 0), 1
        ) AS defect_pct
    FROM vendors v
    LEFT JOIN purchase_orders p ON v.vendor_id = p.vendor_id
    GROUP BY v.vendor_id, v.vendor_name, v.primary_category
)
SELECT 
    vendor_id,
    vendor_name,
    primary_category,
    filtered_pos,
    active_spend,
    net_savings,
    otd_pct,
    defect_pct,
    CASE 
        WHEN otd_pct >= 80.0 AND defect_pct <= 3.0 THEN 'Tier 1 - Preferred'
        WHEN otd_pct >= 60.0 THEN 'Tier 2 - Standard'
        ELSE 'Tier 3 - At Risk'
    END AS automated_tier_rating
FROM vendor_metrics
ORDER BY active_spend DESC;

-- Q5: Left-Sidebar What-If Savings Simulator (Mirrors Command Center Rows 20-35)
SELECT 
    s.scenario_id,
    ROUND(SUM(CASE WHEN p.po_status <> 'Cancelled' THEN p.ordered_qty * p.actual_unit_cost ELSE 0 END) * s.bulk_discount_pct, 2) AS qtr_discount_save,
    ROUND(SUM(p.defective_qty) * s.rework_cost_per_unit * s.defect_cut_pct, 2) AS qtr_quality_save,
    ROUND((
        (SUM(CASE WHEN p.po_status <> 'Cancelled' THEN p.ordered_qty * p.actual_unit_cost ELSE 0 END) * s.bulk_discount_pct) +
        (SUM(p.defective_qty) * s.rework_cost_per_unit * s.defect_cut_pct)
    ) * s.annual_multiplier, 2) AS annualized_savings
FROM purchase_orders p
CROSS JOIN simulator_parameters s
GROUP BY s.scenario_id, s.bulk_discount_pct, s.defect_cut_pct, s.rework_cost_per_unit, s.annual_multiplier;

-- Q6: Production Reporting View (Single Source of Truth)
CREATE VIEW vw_command_center_master AS
SELECT 
    p.po_number,
    p.po_date,
    SUBSTR(CAST(p.po_date AS VARCHAR(10)), 1, 7) AS po_month,
    v.vendor_name,
    p.category,
    p.plant_location,
    p.ordered_qty,
    p.defective_qty,
    (p.ordered_qty * p.actual_unit_cost) AS total_po_value,
    ((p.budget_unit_cost - p.actual_unit_cost) * p.ordered_qty) AS cost_variance,
    p.po_status,
    CASE 
        WHEN p.po_status = 'Cancelled' THEN 'Cancelled'
        WHEN p.actual_days > p.promised_days THEN 'Late'
        WHEN p.po_status = 'In Transit' THEN 'In Progress'
        ELSE 'On Time'
    END AS delivery_sla,

    CASE 
        WHEN p.po_status = 'Cancelled' THEN 'Cancelled'
        WHEN p.po_status = 'In Transit' THEN 'Pending'
        WHEN p.defective_qty = 0 THEN 'Passed'
        WHEN (p.defective_qty * 1.0 / p.ordered_qty) > 0.10 THEN 'Failed'
        ELSE 'Partial Reject'
    END AS quality_check
    
FROM purchase_orders p
JOIN vendors v ON p.vendor_id = v.vendor_id;
SELECT * FROM vw_command_center_master;
