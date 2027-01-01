section Section1;

shared JournalLines = let
    Source = Csv.Document(File.Contents(DataFolder & "20_Workday_Journal_Lines_Acct20500_C100_Oct2026.csv")
,[Delimiter=",", Columns=10, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Journal Number", type text}, {"Accounting Date", type date}, {"Period", type text}, {"Company", type text}, {"Ledger Account", type text}, {"Cost Center", type text}, {"Journal Source", type text}, {"Line Memo", type text}, {"Debit Amount", type number}, {"Credit Amount", type number}}),
    #"Added Custom" = Table.AddColumn(#"Changed Type", "Net Credit", each [Credit Amount] - [Debit Amount]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom",{{"Net Credit", type number}}),
    #"Added Custom1" = Table.AddColumn(#"Changed Type1", "Accrual ID", each if Text.StartsWith([Line Memo], "Reverse ") then Text.BetweenDelimiters([Line Memo], "Reverse ", " ") else if Text.StartsWith([Line Memo], "A-") then Text.BeforeDelimiter([Line Memo], " ") else null),
    #"Changed Type2" = Table.TransformColumnTypes(#"Added Custom1",{{"Accrual ID", type text}})
in
    #"Changed Type2";

shared GRNI_C100 = let
    Source = Csv.Document(File.Contents(DataFolder & "21_Workday_Open_PO_Received_Not_Invoiced_Oct2026.csv"),[Delimiter=",", Columns=10, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Purchase Order", type text}, {"Supplier", type text}, {"Company", type text}, {"Cost Center", type text}, {"Ledger Account", Int64.Type}, {"Last Receipt Date", type date}, {"PO Amount", Int64.Type}, {"Received Amount", Int64.Type}, {"Invoiced Amount", Int64.Type}, {"Received Not Invoiced", Int64.Type}}),
    #"Filtered Rows" = Table.SelectRows(#"Changed Type", each ([Company] = "C100")),
    #"Changed Type1" = Table.TransformColumnTypes(#"Filtered Rows",{{"Ledger Account", type text}, {"PO Amount", type number}, {"Received Amount", type number}, {"Invoiced Amount", type number}, {"Received Not Invoiced", type number}})
in
    #"Changed Type1";

shared SepAccruals = let
    Source = Csv.Document(File.Contents(DataFolder & "22_Workday_Accrual_Reversals_Sep2026.csv"),[Delimiter=",", Columns=8, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Accrual ID", type text}, {"Description", type text}, {"Cost Center", type text}, {"Expense Account", type text}, {"Accrual Amount", type number}, {"Accrual Journal (Sep 30)", type text}, {"Auto-Reversal Journal (Oct 1)", type text}, {"Reversal Status", type text}})
in
    #"Changed Type";

shared OctSchedule = let
    Source = Csv.Document(File.Contents(DataFolder & "23_Accrual_Schedule_Oct2026_Support.csv"),[Delimiter=",", Columns=6, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,3),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Accrual ID", type text}, {"Description", type text}, {"Cost Center", type text}, {"Expense Account", type text}, {"Amount", type number}, {"Basis", type text}})
in
    #"Changed Type";

shared Missed_Reversals = let
    Source = SepAccruals,
    #"Merged Queries" = Table.NestedJoin(Source, {"Accrual ID"}, JournalLines, {"Accrual ID"}, "JournalLines", JoinKind.LeftAnti),
    #"Removed Columns" = Table.RemoveColumns(#"Merged Queries",{"JournalLines"})
in
    #"Removed Columns";

shared Oct_Accrual_Check = let
    Source = JournalLines,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Journal Source] = "Manual Accrual")),
    #"Grouped Rows" = Table.Group(#"Filtered Rows", {"Accrual ID"}, {{"GL Amount", each List.Sum([Net Credit]), type nullable number}, {"GL Lines", each Table.RowCount(_), Int64.Type}}),
    #"Merged Queries" = Table.NestedJoin(#"Grouped Rows", {"Accrual ID"}, OctSchedule, {"Accrual ID"}, "OctSchedule", JoinKind.FullOuter),
    #"Expanded OctSchedule" = Table.ExpandTableColumn(#"Merged Queries", "OctSchedule", {"Description", "Amount"}, {"OctSchedule.Description", "OctSchedule.Amount"}),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded OctSchedule",{{"OctSchedule.Description", "Description"}, {"OctSchedule.Amount", "Schedule Amount"}}),
    #"Added Custom" = Table.AddColumn(#"Renamed Columns", "DifferenceCustom", each (if [GL Amount] = null then 0 else [GL Amount]) - (if [Schedule Amount] = null then 0 else [Schedule Amount])),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"DifferenceCustom", type number}}),
    #"Renamed Columns1" = Table.RenameColumns(#"Changed Type",{{"DifferenceCustom", "Difference"}})
in
    #"Renamed Columns1";

shared DataFolder = "C:\Data\" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true];
