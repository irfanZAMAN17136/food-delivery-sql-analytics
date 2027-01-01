# Food Delivery Operations & Sales Analytics

**SQL Server · T-SQL · SSMS | Brazil | January–April 2021**

April recorded 2,257 fewer food orders than March, yet completed-order value grew **3.56%**. The average finished order rose from 83.08 to 87.26, enough to offset fewer completions. This project uses 18 SQL questions to explain that change, identify restaurant and channel priorities, and test whether recorded events support city delivery comparisons.

| FOOD placements | Finished | Canceled | Cancellation rate | Completed value | Average finished value |
|---:|---:|---:|---:|---:|---:|
| 321,775 | 310,814 | 10,961 | 3.41% | 26,235,435.78 | 84.41 |

Completed value sums the recorded order amount for FINISHED orders in source monetary units. Profit and verified platform revenue cannot be inferred from this measure.

[Business findings](docs/business_insights.md) · [Validation](results/README.md)

## Business objectives

- Measure food demand, cancellation rates and monthly value changes.
- Identify high-volume stores, local value leaders and cancellation patterns.
- Compare hub cities and channels while measuring how much timing data is usable.

## Findings and recommendations

| Evidence | Suggested action |
|---|---|
| [22:00 and 15:00](results/08_peak_hours.csv) led demand with 46,741 and 46,338 placements. | Check timezone and day-of-week patterns before staffing both peaks. |
| [Store 678](results/12_restaurant_cancellations.csv) canceled 70 of 103 orders. Store 261 canceled 225 of 670. | Review high rates and high counts together. Request cancellation reasons. |
| [São Paulo](results/17_cities.csv) led with 136,530 placements. [FOOD PLACE](results/18_channels.csv) handled about 89% of demand across cities. | Prioritize capacity reviews in São Paulo and monitor failures on the largest channel. |
| Only 4.59% of finished orders had [usable delivery intervals](results/16_delivery.csv). | Audit event recording before ranking city teams. |

## Data and schema

[Delivery Center: Food & Goods orders in Brazil](https://www.kaggle.com/datasets/nosbielcs/brazilian-delivery-center) supplied 368,999 orders, 951 stores, 32 hubs and 40 channels. The database retains both segments. The analysis view selects FOOD and covers 384 stores, four hub cities and 27 active channels. [Source and license notes](data/README.md) explain why raw files are excluded.

```text
hubs.hub_id          1 ── many stores.hub_id
stores.store_id      1 ── many orders.store_id
channels.channel_id  1 ── many orders.channel_id
```

Each row of dbo.food_orders represents one placement. [Schema and field profile](docs/database_relationships.md) documents keys, SQL types and missing counts.

## SQL skills and project layout

| Folder | Contents |
|---|---|
| [data](data/) | Source details and SSMS import guide |
| [sql](sql/) | 11 scripts for typed tables, import, checks, a reusable view, 18 queries and validation |
| [docs](docs/) | [Cleaning decisions](docs/project_explanation.md), business review and database schema |
| [results](results/) | 18 aggregate CSV exports and verification notes |

The analysis uses INNER JOIN and LEFT JOIN, conditional aggregation, GROUP BY, HAVING, date functions and simple CTEs. LAG compares consecutive months. RANK with PARTITION BY compares stores within each city.

## Run in SSMS

**Run order on a fresh instance is 01 → 02 → 03 → 04 → 10 → 05–09 → 11.** Script 10 defines the view used by all business queries.

1. Connect to SQL Server and follow the [import guide](data/README.md). Use an unsaved copy of 03 for local paths.
2. Check that 04 returns no duplicate IDs or unmatched keys. Create the view with 10.
3. Run [overview](sql/05_business_overview.sql), [sales](sql/06_sales_analysis.sql), [restaurants](sql/07_restaurant_analysis.sql), [operations](sql/08_delivery_analysis.sql) and [cities and channels](sql/09_city_and_channel_analysis.sql).
4. Compare [validation](sql/11_data_validation.sql) with the [saved checks](results/README.md).

All 11 scripts ran against SQL Server 2025 Express using the original four files. For an already loaded database, start at 05. The analysis scripts are read-only.

## Limitations

Four months cannot establish annual seasonality. Hub city locates the operating hub, and customer location is unknown. The files do not specify a timezone or currency field. Creation-to-finish measures system closure. Acceptance-to-ready can include waiting. Missing delivery events and long intervals limit comparisons. [Sensitivity checks](docs/business_insights.md) show how the means change.
