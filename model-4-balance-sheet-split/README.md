# Model 4 – Balance Sheet Split

A consolidated trial balance split into balance sheets for the two business lines (main campus and academic medical center), with intercompany eliminated within each and shared services allocated.

**Question it answers:** How would the balance sheet divide between the two business lines?

**Built with:** Power Query, Power Pivot, DAX

## How it was built

Power Query cleans the consolidated trial balance and maps each company to its business line through a reference query. Intercompany eliminations and the shared-services allocation are built as separate queries and appended to the trial balance. A Power Pivot relationship and a DAX SUMX measure handle the sign of each balance sheet section.

## Code

- [power-query.pq](power-query.pq): 7 queries
- [measures.dax](measures.dax): 4 measures

The data is simulated. The `DataFolder` parameter in the Power Query file holds the path to the source files.
