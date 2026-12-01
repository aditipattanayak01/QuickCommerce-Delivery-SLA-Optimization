-- ====================================================================
-- PROJECT: Hyperlocal Quick-Commerce Delivery SLA & Fulfillment Diagnostic
-- FILE: 02_load_data.sql
-- DESCRIPTION: Methods to load quick_commerce_orders.csv into MySQL.
-- ====================================================================

USE quick_commerce_db;

-- --------------------------------------------------------------------
-- OPTION A: Using MySQL Workbench Import Wizard (EASIEST FOR BEGINNERS)
-- --------------------------------------------------------------------
-- 1. In MySQL Workbench, refresh the schemas list on the left navigator.
-- 2. Right-click on the table `delivery_orders` under `quick_commerce_db`.
-- 3. Click "Table Data Import Wizard".
-- 4. Browse and select: d:/JOB/QuickCommerce_Delivery_Analysis/data/quick_commerce_orders.csv
-- 5. Select "Use existing table: delivery_orders".
-- 6. Click Next -> Confirm column mapping -> Click Next to import.

-- --------------------------------------------------------------------
-- OPTION B: Using SQL LOAD DATA INFILE Command (FASTEST)
-- --------------------------------------------------------------------
-- Note: Replace path if running on a different machine.
-- Windows uses forward slashes '/' or escaped double backslashes '\\' in SQL paths.

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'D:/JOB/QuickCommerce_Delivery_Analysis/data/quick_commerce_orders.csv'
INTO TABLE delivery_orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_timestamp,
    store_id,
    store_location,
    category,
    order_value_inr,
    item_count,
    payment_method,
    order_status,
    prep_time_minutes,
    delivery_distance_km,
    traffic_condition,
    weather,
    transit_time_minutes,
    total_delivery_time_minutes,
    sla_target_minutes,
    is_sla_breached,
    delay_reason
);

-- Verification: Check row count after import
SELECT COUNT(*) AS total_records_imported FROM delivery_orders;
SELECT * FROM delivery_orders LIMIT 5;
