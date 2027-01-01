# Model 3 – Accrual Reconciliation

Accrued expenses in the GL tied to their support, with the errors found and correcting entries proposed.

**Question it answers:** Is the accrual balance right, and if not, what fixes it?

**Built with:** Power Query (Left Anti and Full Outer merges)

## How it was built

Built entirely in Power Query. Group By totals the accrued expense journal lines; a Left Anti merge finds accruals that were never reversed, and a Full Outer merge ties the accrual schedule to the GL line by line. Together they isolate the difference to a duplicated accrual and a missed reversal, with correcting entries proposed.

## Code

- [power-query.pq](power-query.pq): 6 queries

The data is simulated. The `DataFolder` parameter in the Power Query file holds the path to the source files.
