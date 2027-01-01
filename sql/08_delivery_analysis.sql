USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Q14. How long did finished orders take from creation to closure?
-- DATEDIFF in seconds preserves partial minutes. Show long cases separately.
SELECT COUNT(*) AS measured_orders,
    CAST(AVG(DATEDIFF(second, created_at, finished_at) / 60.0) AS decimal(12,2)) AS avg_minutes,
    SUM(CASE WHEN DATEDIFF(second, created_at, finished_at) > 86400 THEN 1 ELSE 0 END) AS over_24h
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
    AND finished_at > created_at;

-- Q15. Which restaurants had the longest average acceptance-to-ready interval?
SELECT TOP (10) store_id, restaurant, city, COUNT(*) AS measured_orders,
    CAST(AVG(DATEDIFF(second, accepted_at, ready_at) / 60.0) AS decimal(12,2)) AS avg_minutes
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
    AND accepted_at >= created_at
    AND ready_at > accepted_at
    AND ready_at <= finished_at
GROUP BY store_id, restaurant, city
HAVING COUNT(*) >= 100
ORDER BY avg_minutes DESC, store_id;

-- Q16. Which cities had the longest recorded delivering-to-delivered interval?
-- NULL means unmeasurable. Keep every finished order for the coverage denominator.
WITH delivery AS (
    SELECT city,
        CASE WHEN delivering_at >= created_at
              AND delivered_at > delivering_at
              AND delivered_at <= finished_at
             THEN DATEDIFF(second, delivering_at, delivered_at) / 60.0
        END AS minutes_in_delivery
    FROM dbo.food_orders
    WHERE order_status = 'FINISHED'
)
SELECT city, COUNT(*) AS finished_orders, COUNT(minutes_in_delivery) AS measured_orders,
    CAST(100.0 * COUNT(minutes_in_delivery) / COUNT(*) AS decimal(6,2)) AS coverage_pct,
    CAST(AVG(minutes_in_delivery) AS decimal(12,2)) AS avg_minutes
FROM delivery
GROUP BY city
ORDER BY avg_minutes DESC, city;
