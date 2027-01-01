USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Run after 04 and BEFORE 05. One row per FOOD order, including cancellations.
GO
CREATE OR ALTER VIEW dbo.food_orders AS
SELECT
    o.order_id,
    s.store_id,
    TRIM(s.store_name) AS restaurant,
    TRIM(h.hub_city) AS city,
    c.channel_id,
    TRIM(c.channel_name) AS channel_name,
    UPPER(TRIM(o.order_status)) AS order_status,
    o.order_amount,
    o.order_moment_created AS created_at,
    DATEFROMPARTS(YEAR(o.order_moment_created), MONTH(o.order_moment_created), 1) AS order_month,
    o.order_moment_accepted AS accepted_at,
    o.order_moment_ready AS ready_at,
    o.order_moment_delivering AS delivering_at,
    o.order_moment_delivered AS delivered_at,
    o.order_moment_finished AS finished_at
FROM dbo.orders o
INNER JOIN dbo.stores s ON o.store_id = s.store_id
INNER JOIN dbo.hubs h ON s.hub_id = h.hub_id
INNER JOIN dbo.channels c ON o.channel_id = c.channel_id
WHERE UPPER(TRIM(s.store_segment)) = 'FOOD';
GO
