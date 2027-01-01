# Results and validation

The numbered CSVs are the 18 aggregate result sets from the SQL Server run. The prefix is the question number. Empty comparison fields in Q9 mean the previous month is unavailable. Month dates represent the first day of the reporting month. All amount columns use the source monetary units.

| Script | Questions | Rows per file, in order |
|---|---|---|
| [Business overview](../sql/05_business_overview.sql) | 1–5 | 1, 2, 1, 1, 1 |
| [Sales](../sql/06_sales_analysis.sql) | 6–9 | 4, 4, 24, 4 |
| [Restaurants](../sql/07_restaurant_analysis.sql) | 10–13 | 10, 10, 10, 355 |
| [Operations](../sql/08_delivery_analysis.sql) | 14–16 | 1, 10, 4 |
| [Cities and channels](../sql/09_city_and_channel_analysis.sql) | 17–18 | 4, 27 |

## Checks performed

- Source rows, unique IDs and SQL counts matched for all four tables. All 45 source columns had matching blank and SQL NULL counts.
- No duplicate IDs or missing parents. All three foreign keys are enabled and trusted. The independent FOOD filter and view both returned 321,775 unique orders.
- 310,814 finished + 10,961 canceled = 321,775. Cancellation percentage rounds to 3.41. Completed value divided by finished count rounds to 84.41.
- Status, month, hour, city and channel counts each sum to 321,775. Monthly, ranked restaurant, city and channel completed values each total 26,235,435.78. Top-ten lists are partial rankings.
- The 384 active FOOD stores include 355 with at least one finished order. Q13 excludes stores with no finished order. The four cities and 27 active FOOD channels reflect this extract only.
- Q16 includes 14,276 valid delivery pairs. See [timing sensitivity](../docs/business_insights.md) and rerun [validation](../sql/11_data_validation.sql) to check coverage and long intervals.
