# Model 5 – Executive Summary Dashboard

Page 1: monthly results vs. budget and the forecast. Page 2: the FY2027 plan vs. last year.

**Question it answers:** What does leadership need to see at a glance?

**Built with:** Power BI, Power Query, DAX

## How it was built

Power BI imports Model 2’s data model, adds a DAX calculated table for divisions, and uses Power Query merges and an append to compare the next-year plan with last year. Cards, bar and line charts, a matrix and a slicer present results; an About page explains the model.

## Code

- [power-query.pq](power-query.pq): 14 queries
- [measures.dax](measures.dax): 34 measures

The data is simulated. The `DataFolder` parameter in the Power Query file holds the path to the source files.
