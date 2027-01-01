USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Primary keys already reject duplicate IDs. Each check should return no rows.
SELECT hub_id, COUNT(*) AS copies
FROM dbo.hubs
GROUP BY hub_id
HAVING COUNT(*) > 1;

SELECT store_id, COUNT(*) AS copies
FROM dbo.stores
GROUP BY store_id
HAVING COUNT(*) > 1;

SELECT channel_id, COUNT(*) AS copies
FROM dbo.channels
GROUP BY channel_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*) AS copies
FROM dbo.orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Review any missing parent before proceeding. WITH CHECK also enforces this.
SELECT o.order_id, o.store_id, o.channel_id
FROM dbo.orders o
LEFT JOIN dbo.stores s ON o.store_id = s.store_id
LEFT JOIN dbo.channels c ON o.channel_id = c.channel_id
WHERE s.store_id IS NULL OR c.channel_id IS NULL;

SELECT s.store_id, s.hub_id
FROM dbo.stores s
LEFT JOIN dbo.hubs h ON s.hub_id = h.hub_id
WHERE h.hub_id IS NULL;

-- Inspect categories and spacing. Clean labels only in the view.
SELECT store_segment, COUNT(*) AS stores,
    SUM(CASE WHEN DATALENGTH(store_name) <> DATALENGTH(TRIM(store_name)) THEN 1 ELSE 0 END) AS padded_names
FROM dbo.stores
GROUP BY store_segment;

SELECT order_status, COUNT(*) AS orders,
    COUNT(*) - COUNT(order_amount) AS missing_amount,
    SUM(CASE WHEN order_amount = 0 THEN 1 ELSE 0 END) AS zero_amount,
    SUM(CASE WHEN order_amount < 0 THEN 1 ELSE 0 END) AS negative_amount
FROM dbo.orders
GROUP BY order_status;

-- Typed import checks calendar validity. Compare redundant date fields.
SELECT order_id, order_moment_created, order_created_hour, order_created_day
FROM dbo.orders
WHERE order_moment_created IS NULL
   OR YEAR(order_moment_created) <> order_created_year
   OR MONTH(order_moment_created) <> order_created_month
   OR DAY(order_moment_created) <> order_created_day
   OR DATEPART(hour, order_moment_created) <> order_created_hour
   OR DATEPART(minute, order_moment_created) <> order_created_minute;

SELECT
    SUM(CASE WHEN order_moment_finished <= order_moment_created THEN 1 ELSE 0 END) AS invalid_cycle,
    SUM(CASE WHEN order_moment_ready <= order_moment_accepted THEN 1 ELSE 0 END) AS invalid_prep,
    SUM(CASE WHEN order_moment_delivered <= order_moment_delivering THEN 1 ELSE 0 END) AS invalid_delivery,
    SUM(CASE WHEN order_metric_transit_time < 0 THEN 1 ELSE 0 END) AS negative_transit_metric
FROM dbo.orders;

-- Run once after successful import. Existing rows must pass each constraint.
IF OBJECT_ID('dbo.FK_stores_hubs') IS NULL
    ALTER TABLE dbo.stores WITH CHECK ADD CONSTRAINT FK_stores_hubs
        FOREIGN KEY (hub_id) REFERENCES dbo.hubs(hub_id);

IF OBJECT_ID('dbo.FK_orders_stores') IS NULL
    ALTER TABLE dbo.orders WITH CHECK ADD CONSTRAINT FK_orders_stores
        FOREIGN KEY (store_id) REFERENCES dbo.stores(store_id);

IF OBJECT_ID('dbo.FK_orders_channels') IS NULL
    ALTER TABLE dbo.orders WITH CHECK ADD CONSTRAINT FK_orders_channels
        FOREIGN KEY (channel_id) REFERENCES dbo.channels(channel_id);
