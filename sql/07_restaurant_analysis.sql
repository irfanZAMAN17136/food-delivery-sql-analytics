USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Q10. Which ten restaurants generated the most completed value?
SELECT TOP (10) store_id, restaurant, city, SUM(order_amount) AS completed_value
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
GROUP BY store_id, restaurant, city
ORDER BY completed_value DESC, store_id;

-- Q11. Which ten restaurants received the most orders?
SELECT TOP (10) store_id, restaurant, city, COUNT(*) AS orders
FROM dbo.food_orders
GROUP BY store_id, restaurant, city
ORDER BY orders DESC, store_id;

-- Q12. Which restaurants had the highest cancellation rates?
-- Require 100 orders so a single cancellation adds at most one percentage point.
SELECT TOP (10) store_id, restaurant, city, COUNT(*) AS orders,
    SUM(CASE WHEN order_status = 'CANCELED' THEN 1 ELSE 0 END) AS canceled,
    CAST(100.0 * SUM(CASE WHEN order_status = 'CANCELED' THEN 1 ELSE 0 END)
        / COUNT(*) AS decimal(9,5)) AS cancellation_pct
FROM dbo.food_orders
GROUP BY store_id, restaurant, city
HAVING COUNT(*) >= 100
ORDER BY cancellation_pct DESC, store_id;

-- Q13. How do restaurants rank within their own city?
WITH totals AS (
    SELECT city, store_id, restaurant, SUM(order_amount) AS completed_value
    FROM dbo.food_orders
    WHERE order_status = 'FINISHED'
    GROUP BY city, store_id, restaurant
)
SELECT city, store_id, restaurant, completed_value,
    RANK() OVER (PARTITION BY city ORDER BY completed_value DESC) AS city_rank
FROM totals
ORDER BY city, city_rank, store_id;
