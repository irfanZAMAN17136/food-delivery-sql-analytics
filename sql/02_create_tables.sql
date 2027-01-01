USE Food_Delivery_Analytics;
GO
SET NOCOUNT ON;

-- Keep the original column order for BULK INSERT. Add relationships in 04.
SET ANSI_NULL_DFLT_ON ON;

CREATE TABLE dbo.hubs (
    hub_id int PRIMARY KEY,
    hub_name nvarchar(100),
    hub_city nvarchar(80),
    hub_state char(2),
    hub_latitude decimal(12,9),
    hub_longitude decimal(12,9)
);

CREATE TABLE dbo.stores (
    store_id int PRIMARY KEY,
    hub_id int NOT NULL,
    store_name nvarchar(150),
    store_segment varchar(20),
    store_plan_price decimal(12,2),
    store_latitude decimal(12,9),
    store_longitude decimal(12,9)
);

CREATE TABLE dbo.channels (
    channel_id int PRIMARY KEY,
    channel_name nvarchar(100),
    channel_type varchar(40)
);

CREATE TABLE dbo.orders (
    order_id int PRIMARY KEY,
    store_id int NOT NULL,
    channel_id int NOT NULL,
    payment_order_id int,
    delivery_order_id int,
    order_status varchar(20),
    order_amount decimal(14,2),
    order_delivery_fee decimal(14,2),
    order_delivery_cost decimal(14,2),
    order_created_hour int,
    order_created_minute int,
    order_created_day int,
    order_created_month int,
    order_created_year int,
    order_moment_created datetime2(0),
    order_moment_accepted datetime2(0),
    order_moment_ready datetime2(0),
    order_moment_collected datetime2(0),
    order_moment_in_expedition datetime2(0),
    order_moment_delivering datetime2(0),
    order_moment_delivered datetime2(0),
    order_moment_finished datetime2(0),
    order_metric_collected_time decimal(14,4),
    order_metric_paused_time decimal(14,4),
    order_metric_production_time decimal(14,4),
    order_metric_walking_time decimal(14,4),
    order_metric_expediton_speed_time decimal(14,4),
    order_metric_transit_time decimal(14,4),
    order_metric_cycle_time decimal(14,4)
);
