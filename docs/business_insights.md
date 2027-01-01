# Business review · January–April 2021

## April generated more value from fewer orders

| Month | Placed | Finished | Avg finished value | Completed value | Monthly change |
|---|---:|---:|---:|---:|---:|
| January | 70,515 | 68,152 | 84.55 | 5,762,318.73 | — |
| February | 66,467 | 64,168 | 82.19 | 5,273,692.36 | −8.48% |
| March | 93,525 | 89,875 | 83.08 | 7,466,858.42 | +41.59% |
| April | 91,268 | 88,619 | 87.26 | 7,732,566.27 | +3.56% |

April had 1,256 fewer finished orders than March. The increase in average basket value more than offset this decline. Compare order mix by channel before attributing the change to prices or promotions. April also had one fewer calendar day. Average daily placements rose from about 3,017 to 3,042.

Use [monthly placements](../results/06_monthly_orders.csv), [growth](../results/09_growth.csv) and the finished-order check in [script 11](../sql/11_data_validation.sql). The displayed averages are rounded.

## Where to focus operations

- **Demand peaks.** [Hour 22](../results/08_peak_hours.csv) had 46,741 placements, only 403 ahead of hour 15. Test both windows when scheduling coverage. Check the timezone first.
- **Locations.** [São Paulo](../results/17_cities.csv) led on volume and completed value. Store 676 led on value, while store 53 led on placements. Use separate priorities for account reviews and intake support.
- **Channel dependence.** [FOOD PLACE](../results/18_channels.csv) handled 285,854 placements, roughly 89% of demand. Check how quickly failed orders can be detected there. Channel costs and profitability remain unknown.
- **Cancellations.** Among [stores with at least 100 orders](../results/12_restaurant_cancellations.csv), store 678 had the highest rate at 67.96%. Store 261 had 225 cancellations compared with 70 at store 678. Investigate both frequency and absolute impact. Ask for reason codes before assigning responsibility.

## What the clocks can tell us

The [order closure average](../results/14_fulfillment.csv) falls from 82.58 to 49.08 minutes when the 3,114 intervals over a day are left out. Review delayed status updates and check whether orders were scheduled. The data cannot distinguish these explanations.

[Store 587](../results/15_preparation.csv) averaged 67.68 minutes between acceptance and ready across 369 observations. Review readiness logging and queueing there. Neither event identifies when cooking began.

| Hub city | Valid delivery pairs | Coverage | Mean minutes | Pairs over a day | Mean for pairs up to a day |
|---|---:|---:|---:|---:|---:|
| Rio de Janeiro | 7,093 | 5.81% | 399.19 | 123 | 28.08 |
| São Paulo | 3,745 | 2.82% | 230.30 | 51 | 27.50 |
| Porto Alegre | 2,635 | 8.56% | 186.23 | 29 | 21.89 |
| Curitiba | 803 | 3.20% | 40.81 | 2 | 23.32 |

Only 14,276 finished orders have a usable [delivery interval](../results/16_delivery.csv). Removing intervals over one day even reverses the relative positions of Curitiba and Porto Alegre. The shorter sample still has missing-data bias risks. Audit event capture by channel and city before using these averages for performance reviews.
