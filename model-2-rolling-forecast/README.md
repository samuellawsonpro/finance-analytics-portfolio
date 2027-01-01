# Model 2 – Rolling Forecast

Actuals to date plus a forecast for the rest of the year.

**Question it answers:** Where will the year end?

**Built with:** Power Query, Power Pivot, DAX, CUBE formulas

## How it was built

Extends Model 1’s data model. A Power Query forecast query projects each open month by seasonality (year-to-date actual × the prior year’s month ÷ the prior year’s same closed months) and stacks actuals, budget and forecast. DAX measures give the full-year projection and projected variance; HASONEVALUE guards keep totals correct, and GETPIVOTDATA feeds the headline figures.

## Code

- [power-query.pq](power-query.pq): 8 queries
- [measures.dax](measures.dax): 19 measures

The data is simulated. The `DataFolder` parameter in the Power Query file holds the path to the source files.
