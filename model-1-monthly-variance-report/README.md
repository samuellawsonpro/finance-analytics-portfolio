# Model 1 – Monthly Variance Report

Year-to-date actual vs. budget by division and department, with variances flagged for explanation.

**Question it answers:** Where are we over or under budget, and what needs explaining?

**Built with:** Power Query, Power Pivot, DAX, CUBE formulas

## How it was built

Power Query imports the GL actuals and budget exports, unpivots the month-by-month budget, standardizes month labels and appends both into one fact table. A Power Pivot data model relates it to cost center, account and period tables. DAX measures calculate year-to-date actual, budget, variance, variance % and an over-threshold flag; PivotTables with a period slicer and CUBE formulas present the results.

## Code

- [power-query.pq](power-query.pq): 6 queries
- [measures.dax](measures.dax): 13 measures

The data is simulated. The `DataFolder` parameter in the Power Query file holds the path to the source files.
