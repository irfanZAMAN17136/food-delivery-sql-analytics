# From one order to a city

```text
hubs (1) ----< stores (many)
stores (1) --< orders (many) >-- (1) channels
```

| Parent key | Referencing column | Meaning |
|---|---|---|
| hubs.hub_id | stores.hub_id | Each store belongs to one hub. A hub may serve many stores. |
| stores.store_id | orders.store_id | Each order comes from one store. A store can have many orders. |
| channels.channel_id | orders.channel_id | Each order uses one ordering channel. |

An order is the unit of analysis. Join its store for the segment and restaurant label, then the store's hub for the operating city. Join the channel directly to the order. Joining by restaurant name would merge stores 676 and 707, both labeled IUMPICA in São Paulo. A city can also contain multiple hubs.

## Source profile

Counts include both segments. Each primary key was distinct and populated in the original files. SQL Server returned the same row and missing counts. An empty cell is NULL. Zero is a recorded number. Types below are the SQL Server mappings for the CSV fields. Timestamps use second precision. Monetary fields preserve cents. The spelling of expediton follows the source.

### hubs · 32 rows

| Column | SQL type | Missing | Key |
|---|---|---:|---|
| hub_id | int | 0 | PK |
| hub_name | nvarchar(100) | 0 |  |
| hub_city | nvarchar(80) | 0 |  |
| hub_state | char(2) | 0 |  |
| hub_latitude | decimal(12,9) | 0 |  |
| hub_longitude | decimal(12,9) | 0 |  |

### stores · 951 rows

| Column | SQL type | Missing | Key |
|---|---|---:|---|
| store_id | int | 0 | PK |
| hub_id | int | 0 | FK |
| store_name | nvarchar(150) | 7,205 |  |
| store_segment | varchar(20) | 0 |  |
| store_plan_price | decimal(12,2) | 0 |  |
| store_latitude | decimal(12,9) | 0 |  |
| store_longitude | decimal(12,9) | 0 |  |

### channels · 40 rows

| Column | SQL type | Missing | Key |
|---|---|---:|---|
| channel_id | int | 0 | PK |
| channel_name | nvarchar(100) | 0 |  |
| channel_type | varchar(40) | 9,461 |  |

### orders · 368,999 rows

| Column | SQL type | Missing | Key |
|---|---|---:|---|
| order_id | int | 25,106 | PK |
| store_id | int | 42,894 | FK |
| channel_id | int | 67,429 | FK |
| payment_order_id | int | 25,316 |  |
| delivery_order_id | int | 349,398 |  |
| order_status | varchar(20) | 15,599 |  |
| order_amount | decimal(14,2) | 51,492 |  |
| order_delivery_fee | decimal(14,2) | 71,405 |  |
| order_delivery_cost | decimal(14,2) | 25,107 |  |
| order_created_hour | int | 74,056 |  |
| order_created_minute | int | 34,582 |  |
| order_created_day | int | 25,857 |  |
| order_created_month | int | 15,619 |  |
| order_created_year | int | 0 |  |
| order_moment_created | datetime2(0) | 0 |  |
| order_moment_accepted | datetime2(0) | 0 |  |
| order_moment_ready | datetime2(0) | 0 |  |
| order_moment_collected | datetime2(0) | 115 |  |
| order_moment_in_expedition | datetime2(0) | 16 |  |
| order_moment_delivering | datetime2(0) | 16 |  |
| order_moment_delivered | datetime2(0) | 0 |  |
| order_moment_finished | datetime2(0) | 0 |  |
| order_metric_collected_time | decimal(14,4) | 0 |  |
| order_metric_paused_time | decimal(14,4) | 0 |  |
| order_metric_production_time | decimal(14,4) | 0 |  |
| order_metric_walking_time | decimal(14,4) | 0 |  |
| order_metric_expediton_speed_time | decimal(14,4) | 0 |  |
| order_metric_transit_time | decimal(14,4) | 0 |  |
| order_metric_cycle_time | decimal(14,4) | 0 |  |

Payment and delivery identifiers are retained to match the CSV layout. They have no foreign keys here. Only the four listed tables participate. The view stores a query definition and keeps the same order-level detail.

## How to prove the join worked

Script 04 checks for missing parents using LEFT JOIN and enforces each relationship with WITH CHECK. Script 11 checks trust and compares a store membership filter with the four-table view. Each gives 321,775 FOOD orders. The view has 321,775 distinct order IDs too. With unique parent keys and zero missing matches, each order appears once.
