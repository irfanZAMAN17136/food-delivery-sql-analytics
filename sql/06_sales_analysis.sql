USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Q6. How many orders were placed each month?
SELECT order_month, COUNT(*) AS orders
FROM dbo.food_orders
GROUP BY order_month
ORDER BY order_month;

-- Q7. How much completed value came from each placement month?
SELECT order_month, SUM(order_amount) AS completed_value
FROM dbo.food_orders
WHERE order_status = 'FINISHED'
GROUP BY order_month
ORDER BY order_month;

-- Q8. Which creation hours were busiest?
SELECT DATEPART(hour, created_at) AS order_hour, COUNT(*) AS orders
FROM dbo.food_orders
GROUP BY DATEPART(hour, created_at)
ORDER BY orders DESC, order_hour;

-- Q9. How did completed value change month over month?
-- One row per month before LAG. All four months are present.
WITH monthly AS (
    SELECT order_month, SUM(order_amount) AS completed_value
    FROM dbo.food_orders
    WHERE order_status = 'FINISHED'
    GROUP BY order_month
),
comparison AS (
    SELECT order_month, completed_value,
        LAG(completed_value) OVER (ORDER BY order_month) AS previous_value
    FROM monthly
)
SELECT order_month, completed_value, previous_value,
    CAST(100.0 * (completed_value - previous_value)
        / NULLIF(previous_value, 0) AS decimal(10,2)) AS growth_pct
FROM comparison
ORDER BY order_month;
