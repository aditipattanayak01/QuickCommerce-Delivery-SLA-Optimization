-- ====================================================================
-- PROJECT: Hyperlocal Quick-Commerce Delivery SLA & Fulfillment Diagnostic
-- FILE: 01_create_schema.sql
-- DESCRIPTION: Database initialization, table definition, and indexes.
-- ====================================================================

-- 1. Create Database
CREATE DATABASE IF NOT EXISTS quick_commerce_db;
USE quick_commerce_db;

-- 2. Drop table if already exists for clean rerun
DROP TABLE IF EXISTS delivery_orders;

-- 3. Create Delivery Orders Table
CREATE TABLE delivery_orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    order_timestamp DATETIME NOT NULL,
    store_id VARCHAR(20) NOT NULL,
    store_location VARCHAR(50) NOT NULL,
    category VARCHAR(50) NOT NULL,
    order_value_inr DECIMAL(10, 2) NOT NULL,
    item_count INT NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    prep_time_minutes INT NOT NULL,
    delivery_distance_km DECIMAL(4, 2) NOT NULL,
    traffic_condition VARCHAR(20) NOT NULL,
    weather VARCHAR(20) NOT NULL,
    transit_time_minutes INT NOT NULL,
    total_delivery_time_minutes INT NOT NULL,
    sla_target_minutes INT NOT NULL DEFAULT 15,
    is_sla_breached TINYINT(1) NOT NULL, -- 0 = No, 1 = Yes
    delay_reason VARCHAR(60) NOT NULL
);

-- 4. Create Indexes for query optimization
CREATE INDEX idx_order_timestamp ON delivery_orders(order_timestamp);
CREATE INDEX idx_store_id ON delivery_orders(store_id);
CREATE INDEX idx_sla_breach ON delivery_orders(is_sla_breached);
CREATE INDEX idx_order_status ON delivery_orders(order_status);

SELECT 'Database and Table initialized successfully!' AS Status;
