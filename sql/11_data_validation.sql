USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- The imported row count must equal the source and the distinct key count.
SELECT 'hubs' AS source_table, COUNT(*) AS imported, COUNT(DISTINCT hub_id) AS unique_ids FROM dbo.hubs
UNION ALL
SELECT 'stores' AS source_table, COUNT(*) AS imported, COUNT(DISTINCT store_id) AS unique_ids FROM dbo.stores
UNION ALL
SELECT 'channels' AS source_table, COUNT(*) AS imported, COUNT(DISTINCT channel_id) AS unique_ids FROM dbo.channels
UNION ALL
SELECT 'orders' AS source_table, COUNT(*) AS imported, COUNT(DISTINCT order_id) AS unique_ids FROM dbo.orders;

-- Three active, trusted constraints are expected (both flags zero).
SELECT name, is_disabled, is_not_trusted
FROM sys.foreign_keys
WHERE parent_object_id IN (OBJECT_ID('dbo.orders'), OBJECT_ID('dbo.stores'));

-- Independent baseline without hubs or channels. Compare to the view below.
SELECT COUNT(*) AS food_count, COUNT(DISTINCT store_id) AS active_stores,
    MIN(order_moment_created) AS first_order, MAX(order_moment_created) AS last_order
FROM dbo.orders
WHERE store_id IN (SELECT store_id FROM dbo.stores WHERE store_segment = 'FOOD');

SELECT COUNT(*) AS joined_rows, COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT channel_id) AS active_channels,
    COUNT(DISTINCT city) AS cities
FROM dbo.food_orders;

-- Cross-check Q1-Q5 directly from the base tables.
SELECT o.order_status, COUNT(*) AS orders, SUM(o.order_amount) AS amount,
    CAST(SUM(o.order_amount) / COUNT(*) AS decimal(14,2)) AS average_value,
    SUM(CASE WHEN o.order_amount = 0 THEN 1 ELSE 0 END) AS zero_amount
FROM dbo.orders o
INNER JOIN dbo.stores s ON o.store_id = s.store_id
WHERE s.store_segment = 'FOOD'
GROUP BY o.order_status;

-- Compare order mix and average value with monthly totals.
SELECT order_month, COUNT(*) AS completed,
    CAST(AVG(order_amount) AS decimal(14,2)) AS average_value
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
GROUP BY order_month
ORDER BY order_month;

-- Sensitivity check only. The primary averages retain long positive durations.
SELECT COUNT(*) AS finished,
    COUNT(delivered_at) AS recorded_delivery,
    COUNT(*) - COUNT(finished_at) AS missing_finish,
    SUM(CASE WHEN finished_at <= created_at THEN 1 ELSE 0 END) AS nonpositive_cycle,
    CAST(AVG(CASE WHEN finished_at > created_at AND finished_at <= DATEADD(day, 1, created_at)
        THEN DATEDIFF(second, created_at, finished_at) / 60.0 END) AS decimal(12,2)) AS avg_within_day,
    SUM(CASE WHEN accepted_at >= created_at AND ready_at > accepted_at
        AND ready_at <= finished_at THEN 1 ELSE 0 END) AS valid_prep
FROM dbo.food_orders
WHERE order_status = 'FINISHED';

-- Check extreme intervals before interpreting Q16.
SELECT city, COUNT(*) AS valid_pairs,
    SUM(CASE WHEN delivered_at > DATEADD(day, 1, delivering_at) THEN 1 ELSE 0 END) AS over_24h,
    CAST(AVG(CASE WHEN delivered_at <= DATEADD(day, 1, delivering_at)
        THEN DATEDIFF(second, delivering_at, delivered_at) / 60.0 END) AS decimal(12,2)) AS avg_within_day
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
    AND delivering_at >= created_at
    AND delivered_at > delivering_at
    AND delivered_at <= finished_at
GROUP BY city
ORDER BY city;

-- NULL counts by column. Required fields also checked by keys and typed import.
SELECT
    COUNT(*) - COUNT(hub_id) AS hub_id,
    COUNT(*) - COUNT(hub_name) AS hub_name,
    COUNT(*) - COUNT(hub_city) AS hub_city,
    COUNT(*) - COUNT(hub_state) AS hub_state,
    COUNT(*) - COUNT(hub_latitude) AS hub_latitude,
    COUNT(*) - COUNT(hub_longitude) AS hub_longitude
FROM dbo.hubs;

SELECT
    COUNT(*) - COUNT(store_id) AS store_id,
    COUNT(*) - COUNT(hub_id) AS hub_id,
    COUNT(*) - COUNT(store_name) AS store_name,
    COUNT(*) - COUNT(store_segment) AS store_segment,
    COUNT(*) - COUNT(store_plan_price) AS store_plan_price,
    COUNT(*) - COUNT(store_latitude) AS store_latitude,
    COUNT(*) - COUNT(store_longitude) AS store_longitude
FROM dbo.stores;

SELECT
    COUNT(*) - COUNT(channel_id) AS channel_id,
    COUNT(*) - COUNT(channel_name) AS channel_name,
    COUNT(*) - COUNT(channel_type) AS channel_type
FROM dbo.channels;

SELECT
    COUNT(*) - COUNT(order_id) AS order_id,
    COUNT(*) - COUNT(store_id) AS store_id,
    COUNT(*) - COUNT(channel_id) AS channel_id,
    COUNT(*) - COUNT(payment_order_id) AS payment_order_id,
    COUNT(*) - COUNT(delivery_order_id) AS delivery_order_id,
    COUNT(*) - COUNT(order_status) AS order_status,
    COUNT(*) - COUNT(order_amount) AS order_amount,
    COUNT(*) - COUNT(order_delivery_fee) AS order_delivery_fee,
    COUNT(*) - COUNT(order_delivery_cost) AS order_delivery_cost,
    COUNT(*) - COUNT(order_created_hour) AS order_created_hour,
    COUNT(*) - COUNT(order_created_minute) AS order_created_minute,
    COUNT(*) - COUNT(order_created_day) AS order_created_day,
    COUNT(*) - COUNT(order_created_month) AS order_created_month,
    COUNT(*) - COUNT(order_created_year) AS order_created_year,
    COUNT(*) - COUNT(order_moment_created) AS order_moment_created,
    COUNT(*) - COUNT(order_moment_accepted) AS order_moment_accepted,
    COUNT(*) - COUNT(order_moment_ready) AS order_moment_ready,
    COUNT(*) - COUNT(order_moment_collected) AS order_moment_collected,
    COUNT(*) - COUNT(order_moment_in_expedition) AS order_moment_in_expedition,
    COUNT(*) - COUNT(order_moment_delivering) AS order_moment_delivering,
    COUNT(*) - COUNT(order_moment_delivered) AS order_moment_delivered,
    COUNT(*) - COUNT(order_moment_finished) AS order_moment_finished,
    COUNT(*) - COUNT(order_metric_collected_time) AS order_metric_collected_time,
    COUNT(*) - COUNT(order_metric_paused_time) AS order_metric_paused_time,
    COUNT(*) - COUNT(order_metric_production_time) AS order_metric_production_time,
    COUNT(*) - COUNT(order_metric_walking_time) AS order_metric_walking_time,
    COUNT(*) - COUNT(order_metric_expediton_speed_time) AS order_metric_expediton_speed_time,
    COUNT(*) - COUNT(order_metric_transit_time) AS order_metric_transit_time,
    COUNT(*) - COUNT(order_metric_cycle_time) AS order_metric_cycle_time
FROM dbo.orders;
