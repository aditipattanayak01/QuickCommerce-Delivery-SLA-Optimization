-- =====================================================================================
-- PROJECT: Hyperlocal Quick-Commerce Delivery SLA & Fulfillment Diagnostic
-- FILE: 03_analytical_queries.sql
-- DESCRIPTION: High-impact analytical SQL queries addressing core business bottlenecks.
-- =====================================================================================

USE quick_commerce_db;

-- -------------------------------------------------------------------------------------
-- QUERY 1: Overall SLA Compliance & Delivery Health Metrics
-- Business Objective: Executive overview of total orders, on-time delivery rate, and SLA breach rate.
-- -------------------------------------------------------------------------------------
SELECT 
    COUNT(*) AS total_orders,
    SUM(CASE WHEN is_sla_breached = 0 THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN is_sla_breached = 1 THEN 1 ELSE 0 END) AS breached_orders,
    ROUND(AVG(total_delivery_time_minutes), 2) AS avg_delivery_time_mins,
    ROUND(100.0 * SUM(CASE WHEN is_sla_breached = 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS sla_compliance_rate_pct,
    ROUND(100.0 * SUM(CASE WHEN is_sla_breached = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS sla_breach_rate_pct
FROM delivery_orders;


-- -------------------------------------------------------------------------------------
-- QUERY 2: Dark Store SLA Benchmark & Efficiency Ranking (Window Function: DENSE_RANK)
-- Business Objective: Rank fulfillment centers by breach rate to identify underperforming hubs.
-- -------------------------------------------------------------------------------------
WITH StoreMetrics AS (
    SELECT 
        store_id,
        store_location,
        COUNT(*) AS total_orders,
        SUM(is_sla_breached) AS breached_orders,
        ROUND(AVG(prep_time_minutes), 2) AS avg_prep_time_mins,
        ROUND(AVG(transit_time_minutes), 2) AS avg_transit_time_mins,
        ROUND(AVG(total_delivery_time_minutes), 2) AS avg_total_time_mins,
        ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS breach_rate_pct
    FROM delivery_orders
    GROUP BY store_id, store_location
)
SELECT 
    store_id,
    store_location,
    total_orders,
    breached_orders,
    avg_prep_time_mins,
    avg_transit_time_mins,
    avg_total_time_mins,
    breach_rate_pct,
    DENSE_RANK() OVER (ORDER BY breach_rate_pct DESC) AS underperformance_rank
FROM StoreMetrics
ORDER BY breach_rate_pct DESC;


-- -------------------------------------------------------------------------------------
-- QUERY 3: Peak Rush Hour Diagnostic (Surge Time Bottleneck Analysis)
-- Business Objective: Determine hourly order spikes and identify when delivery SLA collapses.
-- -------------------------------------------------------------------------------------
SELECT 
    HOUR(order_timestamp) AS order_hour_24,
    CASE 
        WHEN HOUR(order_timestamp) BETWEEN 7 AND 10 THEN 'Morning Rush (7-10 AM)'
        WHEN HOUR(order_timestamp) BETWEEN 11 AND 17 THEN 'Afternoon Normal (11 AM - 5 PM)'
        WHEN HOUR(order_timestamp) BETWEEN 18 AND 22 THEN 'Evening Surge (6-10 PM)'
        ELSE 'Late Night (11 PM)'
    END AS time_window,
    COUNT(*) AS total_orders,
    SUM(is_sla_breached) AS breached_orders,
    ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS hourly_breach_rate_pct,
    ROUND(AVG(prep_time_minutes), 2) AS avg_prep_time_mins,
    ROUND(AVG(transit_time_minutes), 2) AS avg_transit_time_mins
FROM delivery_orders
GROUP BY HOUR(order_timestamp), time_window
ORDER BY order_hour_24;


-- -------------------------------------------------------------------------------------
-- QUERY 4: Root-Cause Attribution of SLA Breaches
-- Business Objective: Quantify why orders fail the 15-minute promise (Prep vs Weather vs Traffic).
-- -------------------------------------------------------------------------------------
SELECT 
    delay_reason,
    COUNT(*) AS delayed_orders_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM delivery_orders WHERE is_sla_breached = 1), 2) AS share_of_total_delays_pct,
    ROUND(AVG(total_delivery_time_minutes), 2) AS avg_delay_duration_mins,
    ROUND(AVG(prep_time_minutes), 2) AS avg_store_prep_time,
    ROUND(AVG(transit_time_minutes), 2) AS avg_rider_transit_time
FROM delivery_orders
WHERE is_sla_breached = 1
GROUP BY delay_reason
ORDER BY delayed_orders_count DESC;


-- -------------------------------------------------------------------------------------
-- QUERY 5: Store Prep Bottleneck vs Basket Size (Dark Store Picking Efficiency)
-- Business Objective: Does item quantity directly choke dark store pick-and-pack operations?
-- -------------------------------------------------------------------------------------
WITH BasketSegmentation AS (
    SELECT 
        order_id,
        item_count,
        CASE 
            WHEN item_count BETWEEN 1 AND 2 THEN '1-2 items (Small Basket)'
            WHEN item_count BETWEEN 3 AND 5 THEN '3-5 items (Medium Basket)'
            ELSE '6+ items (Large Basket)'
        END AS basket_size_category,
        prep_time_minutes,
        is_sla_breached
    FROM delivery_orders
)
SELECT 
    basket_size_category,
    COUNT(*) AS order_volume,
    ROUND(AVG(prep_time_minutes), 2) AS avg_prep_time_mins,
    SUM(CASE WHEN prep_time_minutes >= 7 THEN 1 ELSE 0 END) AS prep_time_exceeded_7mins,
    ROUND(100.0 * SUM(CASE WHEN prep_time_minutes >= 7 THEN 1 ELSE 0 END) / COUNT(*), 2) AS prep_delay_rate_pct,
    ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS breach_rate_pct
FROM BasketSegmentation
GROUP BY basket_size_category
ORDER BY avg_prep_time_mins DESC;


-- -------------------------------------------------------------------------------------
-- QUERY 6: Impact of SLA Breaches on Order Cancellations & Revenue Leakage (GMV Lost)
-- Business Objective: Correlate delivery delays with lost revenue and calculate GMV leakage.
-- -------------------------------------------------------------------------------------
SELECT 
    CASE WHEN is_sla_breached = 1 THEN 'Breached (>15 Mins)' ELSE 'On-Time (<=15 Mins)' END AS delivery_category,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN order_value_inr ELSE 0 END), 2) AS lost_revenue_gmv_inr,
    ROUND(AVG(order_value_inr), 2) AS avg_order_value_inr
FROM delivery_orders
GROUP BY is_sla_breached;


-- -------------------------------------------------------------------------------------
-- QUERY 7: Weather & Traffic Impact on Rider Transit Velocity
-- Business Objective: Determine how monsoons and traffic gridlocks affect rider delivery speed.
-- -------------------------------------------------------------------------------------
SELECT 
    weather,
    traffic_condition,
    COUNT(*) AS orders_count,
    ROUND(AVG(delivery_distance_km), 2) AS avg_distance_km,
    ROUND(AVG(transit_time_minutes), 2) AS avg_transit_time_mins,
    ROUND(AVG(delivery_distance_km / (transit_time_minutes / 60.0)), 2) AS avg_rider_speed_kmh,
    ROUND(100.0 * SUM(is_sla_breached) / COUNT(*), 2) AS breach_rate_pct
FROM delivery_orders
GROUP BY weather, traffic_condition
ORDER BY breach_rate_pct DESC;
