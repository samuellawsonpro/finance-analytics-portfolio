section Section1;

shared Ref_CostCenters = let
    Source = Csv.Document(File.Contents(DataFolder & "01_Ref_Cost_Centers.csv"),[Delimiter=",", Columns=4, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Cost Center", type text}, {"Cost Center Name", type text}, {"Company", type text}, {"Division", type text}})
in
    #"Changed Type1";

shared Ref_Accounts = let
    Source = Csv.Document(File.Contents(DataFolder & "02_Ref_Ledger_Accounts.csv"),[Delimiter=",", Columns=5, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Ledger Account", type text}, {"Ledger Account Name", type text}, {"Account Type", type text}, {"Statement", type text}, {"Normal Balance", type text}})
in
    #"Changed Type";

shared Actuals = let
    Source = Csv.Document(File.Contents(DataFolder & "10_Workday_GL_Actuals_FY2027_P01-P05.csv"),[Delimiter=",", Columns=11, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Fiscal Year", type text}, {"Period", type text}, {"Company", type text}, {"Cost Center", type text}, {"Cost Center Name", type text}, {"Fund", type text}, {"Ledger Account", Int64.Type}, {"Ledger Account Name", type text}, {"Debit Amount", type number}, {"Credit Amount", type number}, {"Net Amount", type number}}),
    #"Filtered Rows" = Table.SelectRows(#"Changed Type", each ([Company] = "C100")),
    #"Inserted Text Between Delimiters" = Table.AddColumn(#"Filtered Rows", "Text Between Delimiters", each Text.BetweenDelimiters([Period], "(", ")"), type text),
    #"Renamed Columns" = Table.RenameColumns(#"Inserted Text Between Delimiters",{{"Text Between Delimiters", "Month"}}),
    #"Removed Columns" = Table.RemoveColumns(#"Renamed Columns",{"Fiscal Year", "Period", "Company", "Cost Center Name", "Ledger Account Name", "Debit Amount", "Credit Amount"}),
    #"Changed Type1" = Table.TransformColumnTypes(#"Removed Columns",{{"Ledger Account", type text}, {"Net Amount", type number}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type1", {"Ledger Account"}, Ref_Accounts, {"Ledger Account"}, "Ref_Accounts", JoinKind.LeftOuter),
    #"Expanded Ref_Accounts" = Table.ExpandTableColumn(#"Merged Queries", "Ref_Accounts", {"Account Type"}, {"Account Type"}),
    #"Added Custom" = Table.AddColumn(#"Expanded Ref_Accounts", "Amount", each if[Account Type] = "Revenue" then -[Net Amount] else [Net Amount]),
    #"Changed Type2" = Table.TransformColumnTypes(#"Added Custom",{{"Amount", type number}}),
    #"Removed Columns1" = Table.RemoveColumns(#"Changed Type2",{"Net Amount"}),
    #"Added Custom1" = Table.AddColumn(#"Removed Columns1", "Measure", each "Actual")
in
    #"Added Custom1";

shared Budget = let
    Source = Csv.Document(File.Contents(DataFolder & "11_Anaplan_Budget_FY2027.csv"),[Delimiter=",", Columns=17, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}, {"Column5", type text}, {"Column6", type text}, {"Column7", type text}, {"Column8", type text}, {"Column9", type text}, {"Column10", type text}, {"Column11", type text}, {"Column12", type text}, {"Column13", type text}, {"Column14", type text}, {"Column15", type text}, {"Column16", type text}, {"Column17", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Cost Center", type text}, {"Fund", type text}, {"Account", Int64.Type}, {"Account Type", type text}, {"26-Jun", Int64.Type}, {"26-Jul", Int64.Type}, {"26-Aug", Int64.Type}, {"26-Sep", Int64.Type}, {"26-Oct", Int64.Type}, {"26-Nov", Int64.Type}, {"26-Dec", Int64.Type}, {"27-Jan", Int64.Type}, {"27-Feb", Int64.Type}, {"27-Mar", Int64.Type}, {"27-Apr", Int64.Type}, {"27-May", Int64.Type}, {"FY2027 Total", Int64.Type}}),
    #"Removed Columns" = Table.RemoveColumns(#"Changed Type1",{"FY2027 Total"}),
    #"Changed Type2" = Table.TransformColumnTypes(#"Removed Columns",{{"Cost Center", type text}, {"Fund", type text}, {"Account", type text}}),
    #"Renamed Columns" = Table.RenameColumns(#"Changed Type2",{{"Account", "Ledger Account"}}),
    #"Unpivoted Other Columns" = Table.UnpivotOtherColumns(#"Renamed Columns", {"Cost Center", "Fund", "Ledger Account", "Account Type"}, "Attribute", "Value"),
    #"Renamed Columns1" = Table.RenameColumns(#"Unpivoted Other Columns",{{"Attribute", "Month"}, {"Value", "Amount"}}),
    #"Added Custom" = Table.AddColumn(#"Renamed Columns1", "Month Fixed", each Text.AfterDelimiter([Month], "-") & "-" & Text.BeforeDelimiter([Month], "-")),
    #"Removed Columns1" = Table.RemoveColumns(#"Added Custom",{"Month"}),
    #"Renamed Columns2" = Table.RenameColumns(#"Removed Columns1",{{"Month Fixed", "Month"}}),
    #"Changed Type3" = Table.TransformColumnTypes(#"Renamed Columns2",{{"Month", type text}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type3", {"Cost Center"}, Ref_CostCenters, {"Cost Center"}, "Ref_CostCenters", JoinKind.LeftOuter),
    #"Expanded Ref_CostCenters" = Table.ExpandTableColumn(#"Merged Queries", "Ref_CostCenters", {"Company"}, {"Company"}),
    #"Filtered Rows" = Table.SelectRows(#"Expanded Ref_CostCenters", each ([Company] = "C100")),
    #"Removed Columns2" = Table.RemoveColumns(#"Filtered Rows",{"Company"}),
    #"Merged Queries1" = Table.NestedJoin(#"Removed Columns2", {"Ledger Account"}, Ref_Accounts, {"Ledger Account"}, "Ref_Accounts", JoinKind.LeftOuter),
    #"Expanded Ref_Accounts" = Table.ExpandTableColumn(#"Merged Queries1", "Ref_Accounts", {"Normal Balance"}, {"Normal Balance"}),
    #"Added Custom1" = Table.AddColumn(#"Expanded Ref_Accounts", "Budget Amount", each if [Account Type] = "Revenue" and [Normal Balance] = "Debit" then -[Amount] else [Amount]),
    #"Changed Type4" = Table.TransformColumnTypes(#"Added Custom1",{{"Budget Amount", type number}}),
    #"Removed Columns3" = Table.RemoveColumns(#"Changed Type4",{"Amount", "Normal Balance"}),
    #"Renamed Columns3" = Table.RenameColumns(#"Removed Columns3",{{"Budget Amount", "Amount"}}),
    #"Added Custom2" = Table.AddColumn(#"Renamed Columns3", "Measure", each "Budget")
in
    #"Added Custom2";

shared PriorYear = let
    Source = Csv.Document(File.Contents(DataFolder & "12_Workday_GL_Actuals_FY2026_PriorYear.csv"),[Delimiter=",", Columns=11, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Fiscal Year", type text}, {"Period", type text}, {"Company", type text}, {"Cost Center", type text}, {"Cost Center Name", type text}, {"Fund", type text}, {"Ledger Account", Int64.Type}, {"Ledger Account Name", type text}, {"Debit Amount", type number}, {"Credit Amount", type number}, {"Net Amount", type number}}),
    #"Filtered Rows" = Table.SelectRows(#"Changed Type", each ([Company] = "C100")),
    #"Inserted Text Between Delimiters" = Table.AddColumn(#"Filtered Rows", "Text Between Delimiters", each Text.BetweenDelimiters([Period], "P", " "), type text),
    #"Renamed Columns" = Table.RenameColumns(#"Inserted Text Between Delimiters",{{"Text Between Delimiters", "Fiscal Period"}}),
    #"Changed Type1" = Table.TransformColumnTypes(#"Renamed Columns",{{"Fiscal Period", Int64.Type}}),
    #"Removed Columns" = Table.RemoveColumns(#"Changed Type1",{"Fiscal Year", "Period", "Company", "Cost Center Name", "Ledger Account Name", "Debit Amount", "Credit Amount"}),
    #"Changed Type2" = Table.TransformColumnTypes(#"Removed Columns",{{"Ledger Account", type text}, {"Fund", type text}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type2", {"Ledger Account"}, Ref_Accounts, {"Ledger Account"}, "Ref_Accounts", JoinKind.LeftOuter),
    #"Expanded Ref_Accounts" = Table.ExpandTableColumn(#"Merged Queries", "Ref_Accounts", {"Account Type"}, {"Ref_Accounts.Account Type"}),
    #"Renamed Columns1" = Table.RenameColumns(#"Expanded Ref_Accounts",{{"Ref_Accounts.Account Type", "Account Type"}}),
    #"Added Custom" = Table.AddColumn(#"Renamed Columns1", "Amount", each if [Account Type] = "Revenue" then -[Net Amount] else [Net Amount]),
    #"Changed Type3" = Table.TransformColumnTypes(#"Added Custom",{{"Amount", type number}}),
    #"Removed Columns1" = Table.RemoveColumns(#"Changed Type3",{"Net Amount"})
in
    #"Removed Columns1";

shared Accounts_All = let
    Source = Csv.Document(File.Contents(DataFolder & "02_Ref_Ledger_Accounts.csv"),[Delimiter=",", Columns=5, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Ledger Account", type text}, {"Ledger Account Name", type text}, {"Account Type", type text}, {"Statement", type text}, {"Normal Balance", type text}})
in
    #"Changed Type";

shared Entity_All = let
    Source = Csv.Document(File.Contents(DataFolder & "04_Ref_Entity_Mapping.csv"),[Delimiter=",", Columns=4, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Company", type text}, {"Company Name", type text}, {"Vertical", type text}, {"Note", type text}})
in
    #"Changed Type1";

shared Budget_All = let
    Source = Csv.Document(File.Contents(DataFolder & "11_Anaplan_Budget_FY2027.csv"),[Delimiter=",", Columns=17, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}, {"Column5", type text}, {"Column6", type text}, {"Column7", type text}, {"Column8", type text}, {"Column9", type text}, {"Column10", type text}, {"Column11", type text}, {"Column12", type text}, {"Column13", type text}, {"Column14", type text}, {"Column15", type text}, {"Column16", type text}, {"Column17", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Cost Center", type text}, {"Fund", type text}, {"Account", type text}, {"Account Type", type text}, {"26-Jun", Int64.Type}, {"26-Jul", Int64.Type}, {"26-Aug", Int64.Type}, {"26-Sep", Int64.Type}, {"26-Oct", Int64.Type}, {"26-Nov", Int64.Type}, {"26-Dec", Int64.Type}, {"27-Jan", Int64.Type}, {"27-Feb", Int64.Type}, {"27-Mar", Int64.Type}, {"27-Apr", Int64.Type}, {"27-May", Int64.Type}, {"FY2027 Total", Int64.Type}}),
    #"Removed Other Columns" = Table.SelectColumns(#"Changed Type1",{"Cost Center", "Account", "Account Type", "FY2027 Total"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Other Columns",{{"Account", "Ledger Account"}}),
    #"Merged Queries" = Table.NestedJoin(#"Renamed Columns", {"Ledger Account"}, Accounts_All, {"Ledger Account"}, "Accounts_All", JoinKind.LeftOuter),
    #"Expanded Accounts_All" = Table.ExpandTableColumn(#"Merged Queries", "Accounts_All", {"Normal Balance"}, {"Normal Balance"}),
    #"Added Custom" = Table.AddColumn(#"Expanded Accounts_All", "Amount", each if [Account Type] = "Revenue" and [Normal Balance] = "Debit" then -[FY2027 Total] else [FY2027 Total]),
    #"Removed Columns" = Table.RemoveColumns(#"Added Custom",{"FY2027 Total", "Normal Balance"}),
    #"Changed Type2" = Table.TransformColumnTypes(#"Removed Columns",{{"Amount", type number}}),
    #"Added Custom1" = Table.AddColumn(#"Changed Type2", "Year", each "FY2027 Budget"),
    #"Changed Type3" = Table.TransformColumnTypes(#"Added Custom1",{{"Year", type text}})
in
    #"Changed Type3";

shared PriorYear_All = let
    Source = Csv.Document(File.Contents(DataFolder & "12_Workday_GL_Actuals_FY2026_PriorYear.csv"),[Delimiter=",", Columns=11, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Fiscal Year", type text}, {"Period", type text}, {"Company", type text}, {"Cost Center", type text}, {"Cost Center Name", type text}, {"Fund", type text}, {"Ledger Account", type text}, {"Ledger Account Name", type text}, {"Debit Amount", type number}, {"Credit Amount", type number}, {"Net Amount", type number}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type", {"Ledger Account"}, Accounts_All, {"Ledger Account"}, "Accounts_All", JoinKind.LeftOuter),
    #"Expanded Accounts_All" = Table.ExpandTableColumn(#"Merged Queries", "Accounts_All", {"Account Type"}, {"Account Type"}),
    #"Added Custom" = Table.AddColumn(#"Expanded Accounts_All", "Amount", each if [Account Type] = "Revenue" then -[Net Amount] else [Net Amount]),
    #"Added Custom1" = Table.AddColumn(#"Added Custom", "Year", each "FY2026 Actual"),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom1",{{"Year", type text}}),
    #"Removed Other Columns" = Table.SelectColumns(#"Changed Type1",{"Year", "Cost Center", "Ledger Account", "Account Type", "Amount"}),
    #"Changed Type2" = Table.TransformColumnTypes(#"Removed Other Columns",{{"Amount", type number}})
in
    #"Changed Type2";

shared DataFolder = "C:\Data\" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true];

shared Fact_C100 = let
    Source = Table.Combine({Actuals, Budget}),
    #"Merged Queries" = Table.NestedJoin(Source, {"Cost Center"}, Ref_CostCenters, {"Cost Center"}, "Ref_CostCenters", JoinKind.LeftOuter),
    #"Expanded Ref_CostCenters" = Table.ExpandTableColumn(#"Merged Queries", "Ref_CostCenters", {"Cost Center Name", "Division"}, {"Ref_CostCenters.Cost Center Name", "Ref_CostCenters.Division"}),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded Ref_CostCenters",{{"Ref_CostCenters.Cost Center Name", "Cost Center Name"}, {"Ref_CostCenters.Division", "Division"}}),
    #"Merged Queries1" = Table.NestedJoin(#"Renamed Columns", {"Ledger Account"}, Ref_Accounts, {"Ledger Account"}, "Ref_Accounts", JoinKind.LeftOuter),
    #"Expanded Ref_Accounts" = Table.ExpandTableColumn(#"Merged Queries1", "Ref_Accounts", {"Ledger Account Name"}, {"Ledger Account Name"}),
    #"Added Custom" = Table.AddColumn(#"Expanded Ref_Accounts", "Fiscal Month", each List.PositionOf({"Jun-26","Jul-26","Aug-26","Sep-26","Oct-26","Nov-26","Dec-26","Jan-27","Feb-27","Mar-27","Apr-27","May-27"}, [Month]) + 1),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"Fiscal Month", Int64.Type}}),
    #"Reordered Columns" = Table.ReorderColumns(#"Changed Type",{"Cost Center", "Fund", "Ledger Account", "Month", "Fiscal Month", "Account Type", "Amount", "Measure", "Cost Center Name", "Division", "Ledger Account Name"}),
    #"Removed Columns" = Table.RemoveColumns(#"Reordered Columns",{"Fiscal Month"}),
    #"Added Custom1" = Table.AddColumn(#"Removed Columns", "Period Date", each Date.FromText("1-" & [Month], [Culture="en-US"])),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom1",{{"Period Date", type date}, {"Measure", type text}})
in
    #"Changed Type1";

shared Period = let
    Source = Fact_C100,
    #"Removed Other Columns" = Table.SelectColumns(Source,{"Period Date"}),
    #"Removed Duplicates" = Table.Distinct(#"Removed Other Columns"),
    #"Sorted Rows" = Table.Sort(#"Removed Duplicates",{{"Period Date", Order.Ascending}}),
    #"Added Custom" = Table.AddColumn(#"Sorted Rows", "Period Label", each Date.ToText([Period Date], "MMM-yy")),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"Period Label", type text}}),
    #"Added Custom1" = Table.AddColumn(#"Changed Type", "Month Name", each Date.MonthName([Period Date])),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom1",{{"Month Name", type text}}),
    #"Added Custom2" = Table.AddColumn(#"Changed Type1", "Mon", each Text.Start(Date.MonthName([Period Date]), 3)),
    #"Added Custom3" = Table.AddColumn(#"Added Custom2", "Month Number", each Date.Month([Period Date])),
    #"Changed Type2" = Table.TransformColumnTypes(#"Added Custom3",{{"Month Number", Int64.Type}, {"Mon", type text}}),
    #"Added Custom4" = Table.AddColumn(#"Changed Type2", "Fiscal Period", each if Date.Month([Period Date]) >= 6 then Date.Month([Period Date]) - 5 else Date.Month([Period Date]) + 7),
    #"Changed Type3" = Table.TransformColumnTypes(#"Added Custom4",{{"Fiscal Period", Int64.Type}}),
    #"Added Custom5" = Table.AddColumn(#"Changed Type3", "Fiscal Year", each "FY" & Text.From(if Date.Month([Period Date]) >= 6 then Date.Year([Period Date]) + 1 else Date.Year([Period Date]))),
    #"Changed Type4" = Table.TransformColumnTypes(#"Added Custom5",{{"Fiscal Year", type text}})
in
    #"Changed Type4";

shared Forecast = let
    // 1. Start from Model 1's fact table (actuals Jun-Oct, budget Jun-May) and number the fiscal months (June = 1)
    Source = Table.AddColumn(Fact_C100, "Fiscal Period", each if Date.Month([Period Date]) >= 6 then Date.Month([Period Date]) - 5 else Date.Month([Period Date]) + 7, Int64.Type),
    // 2. Last closed month = the latest month with actuals (5 at October). It moves on its own each month.
    LastClosed = List.Max(Table.SelectRows(Source, each [Measure] = "Actual")[Fiscal Period]),
    // 3. A budget line = Cost Center + Fund + Ledger Account (41 lines)
    Keys = {"Cost Center", "Fund", "Ledger Account"},
    // 4. This year's actuals to date, per line
    ActualYTD = Table.Group(Table.SelectRows(Source, each [Measure] = "Actual"), Keys, {{"Actual YTD", each List.Sum([Amount]), type number}}),
    // 5. Last year's actuals for the same closed months, per line
    PriorYTD = Table.Group(Table.SelectRows(PriorYear, each [Fiscal Period] <= LastClosed), Keys, {{"Prior YTD", each List.Sum([Amount]), type number}}),
    // 6. Last year's amount in each open month, per line
    PriorMonth = Table.Group(Table.SelectRows(PriorYear, each [Fiscal Period] > LastClosed), Keys & {"Fiscal Period"}, {{"Prior Month", each List.Sum([Amount]), type number}}),
    // 7. One row per line and open month, copied from the budget rows (41 x 7 = 287 at October)
    OpenRows = Table.SelectRows(Source, each [Measure] = "Budget" and [Fiscal Period] > LastClosed),
    // 8. Bring the three amounts onto those rows
    Join1 = Table.NestedJoin(OpenRows, Keys, ActualYTD, Keys, "A", JoinKind.LeftOuter),
    Add1 = Table.ExpandTableColumn(Join1, "A", {"Actual YTD"}),
    Join2 = Table.NestedJoin(Add1, Keys, PriorYTD, Keys, "P", JoinKind.LeftOuter),
    Add2 = Table.ExpandTableColumn(Join2, "P", {"Prior YTD"}),
    Join3 = Table.NestedJoin(Add2, Keys & {"Fiscal Period"}, PriorMonth, Keys & {"Fiscal Period"}, "M", JoinKind.LeftOuter),
    Add3 = Table.ExpandTableColumn(Join3, "M", {"Prior Month"}),
    // 9. The forecast: this year's pace x last year's shape
    Calc = Table.AddColumn(Add3, "Forecast", each [Actual YTD] * [Prior Month] / [Prior YTD], type number),
    // 10. Tidy to the same columns as Fact_C100, tagged Forecast
    Tidy = Table.RemoveColumns(Calc, {"Amount", "Measure", "Actual YTD", "Prior YTD", "Prior Month"}),
    Renamed = Table.RenameColumns(Tidy, {{"Forecast", "Amount"}}),
    ForecastRows = Table.AddColumn(Renamed, "Measure", each "Forecast", type text),
    // 11. Stack the forecast rows under the actual and budget rows (697 + 287 = 984)
    Result = Table.Combine({Source, ForecastRows})
in
    Result;

shared Plan_CostCenters = let
    Source = Csv.Document(File.Contents(DataFolder & "01_Ref_Cost_Centers.csv"),[Delimiter=",", Columns=4, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Cost Center", type text}, {"Cost Center Name", type text}, {"Company", type text}, {"Division", type text}}),
    #"Merged Queries" = Table.NestedJoin(#"Changed Type1", {"Company"}, Entity_All, {"Company"}, "Entity_All", JoinKind.LeftOuter),
    #"Expanded Entity_All" = Table.ExpandTableColumn(#"Merged Queries", "Entity_All", {"Company Name", "Vertical"}, {"Entity_All.Company Name", "Entity_All.Vertical"}),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded Entity_All",{{"Entity_All.Vertical", "Vertical"}, {"Entity_All.Company Name", "Company Name"}})
in
    #"Renamed Columns";

shared Plan_vs_PY = let
    Source = Table.Combine({Budget_All, PriorYear_All})
in
    Source;
