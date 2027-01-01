USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Q17. How do cities compare on volume and completed value?
SELECT city, COUNT(*) AS orders,
    SUM(CASE WHEN order_status = 'FINISHED' THEN order_amount ELSE 0 END) AS completed_value
FROM dbo.food_orders
GROUP BY city
ORDER BY completed_value DESC, city;

-- Q18. How do channels compare on volume and completed value?
SELECT channel_id, channel_name, COUNT(*) AS orders,
    SUM(CASE WHEN order_status = 'FINISHED' THEN order_amount ELSE 0 END) AS completed_value
FROM dbo.food_orders
GROUP BY channel_id, channel_name
ORDER BY completed_value DESC, channel_id, channel_name;
