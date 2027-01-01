USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Q1. How many FOOD orders were placed?
SELECT COUNT(*) AS total_orders
FROM dbo.food_orders;

-- Q2. How many finished and how many were canceled?
SELECT order_status, COUNT(*) AS orders
FROM dbo.food_orders
GROUP BY order_status
ORDER BY orders DESC;

-- Q3. What is the completed-order value?
SELECT SUM(order_amount) AS completed_value
FROM dbo.food_orders
WHERE order_status = 'FINISHED';

-- Q4. What is the average finished order worth?
SELECT CAST(AVG(order_amount) AS decimal(14,2)) AS average_value
FROM dbo.food_orders
WHERE order_status = 'FINISHED';

-- Q5. What percentage of orders were canceled?
SELECT CAST(100.0 * SUM(CASE WHEN order_status = 'CANCELED' THEN 1 ELSE 0 END)
    / NULLIF(COUNT(*), 0) AS decimal(6,2)) AS cancellation_pct
FROM dbo.food_orders;
