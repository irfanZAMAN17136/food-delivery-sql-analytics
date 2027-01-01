# How the analysis works

Start with a practical question. If April had fewer orders than March, why was completed value higher? Read Q6, Q7 and Q9, then compare finished counts and average values in script 11. The count and the average explain the total.

## Follow one order

1. Find order 68412721 in orders. Its store_id is 631. Link this key to stores and check the FOOD segment.
2. The recorded creation was 14:12:11 on January 1. Acceptance was 14:12:17 and readiness was 14:38:15. That gives 1,558 seconds or 25.97 minutes between acceptance and readiness.
3. The order closed at 16:12:36. Its FINISHED status adds 195.05 to January completed value. Its missing delivered timestamp keeps it out of the delivery average. The row still contributes to volume and the delivery coverage denominator.

## Cleaning decisions

| Observation | Decision and reason |
|---|---|
| 368,999 unique IDs and no missing parent keys | Keep all records. Enforce primary keys on load and foreign keys after checking matches. Different IDs can share times and amounts. |
| FOOD and GOOD are distinct store segments | Filter through stores. The 47,224 GOOD orders stay in the database. |
| 887 store names have excess outer spaces, including 348 FOOD names | Trim display labels in the view. Normalize status and segment for comparisons. Preserve source values and use IDs to group stores. |
| No missing or negative amounts. 764 zeros overall, including 18 finished and 23 canceled FOOD orders | Keep zeros because their meaning is unknown. The 18 count toward the finished average. Investigate before excluding them. |
| All populated timestamps parsed with month first. Three creation fields disagree with the full timestamps | Prefer order_moment_created for both hour and month. Affected IDs are 71557811, 73891911 and 87132912. No timezone adjustment. |
| Some canceled orders have finish timestamps | Use status for completion. Dates describe recorded events and do not override status. |
| Missing prices, coordinates, costs and events | Keep NULL. Do not fill blanks with zero or exclude entire orders. See the [column inventory](database_relationships.md). |
| Across both segments, 297 nonpositive creation-to-finish pairs, 7,919 nonpositive acceptance-to-ready pairs, 12 nonpositive delivering-to-delivered pairs and 206 negative transit metrics | Use direct timestamp differences and validate each pair. Avoid assuming a meaning for the supplied metric columns. |
| Very long intervals | Retain positive intervals for the main results. Script 11 shows a separate 24-hour sensitivity check. A day is an illustrative cutoff, not a service target. |

## Timing rules

Only FINISHED FOOD orders qualify. The checks below apply independently so a missing delivery event does not invalidate a preparation observation.

- **Fulfillment proxy** uses creation to finish. Two finish times are missing and 247 intervals are zero or negative. The remaining 310,565 measure time to system closure.
- **Preparation proxy** uses acceptance to ready. Require creation ≤ acceptance < ready ≤ finish. Of 302,584 valid observations, only stores with at least 100 such observations enter Q15. This interval may include queue time.
- **Recorded delivery interval** uses delivering to delivered. Require creation ≤ delivering < delivered ≤ finish. Only 14,276 of 310,814 finished orders qualify. Q16 reports how many can be measured in each city. The event names alone cannot confirm physical handoff or driver travel time.
