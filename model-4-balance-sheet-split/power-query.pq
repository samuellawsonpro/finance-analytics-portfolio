section Section1;

shared TrialBalance = let
    Source = TB_Clean,
    #"Added Custom2" = Table.AddColumn(Source, "Entry Type", each "As recorded"),
    #"Changed Type3" = Table.TransformColumnTypes(#"Added Custom2",{{"Entry Type", type text}}),
    #"Appended Query" = Table.Combine({#"Changed Type3", Eliminations, Alloc_In, Alloc_Out})
in
    #"Appended Query";

shared Ref_Entity = let
    Source = Csv.Document(File.Contents(DataFolder & "04_Ref_Entity_Mapping.csv"),[Delimiter=",", Columns=4, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Changed Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Changed Type", [PromoteAllScalars=true]),
    #"Changed Type1" = Table.TransformColumnTypes(#"Promoted Headers",{{"Company", type text}, {"Company Name", type text}, {"Vertical", type text}, {"Note", type text}})
in
    #"Changed Type1";

shared TB_Clean = let
    Source = Csv.Document(File.Contents(DataFolder & "30_Workday_Trial_Balance_Consolidated_Oct2026.csv"),[Delimiter=",", Columns=9, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    #"Removed Top Rows" = Table.Skip(Source,4),
    #"Promoted Headers" = Table.PromoteHeaders(#"Removed Top Rows", [PromoteAllScalars=true]),
    #"Changed Type" = Table.TransformColumnTypes(#"Promoted Headers",{{"Company", type text}, {"Ledger Account", type text}, {"Ledger Account Name", type text}, {"Statement", type text}, {"Fund", type text}, {"Intercompany Affiliate", type text}, {"Debit Balance", type number}, {"Credit Balance", type number}, {"Net Balance", type number}}),
    #"Added Custom" = Table.AddColumn(#"Changed Type", "Section", each if [Statement] = "Activities" then "Net assets"
else if Text.Start([Ledger Account], 1) = "1" then "Assets"
else if Text.Start([Ledger Account], 1) = "2" then "Liabilities"
else "Net assets"),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom",{{"Section", type text}}),
    #"Added Custom1" = Table.AddColumn(#"Changed Type1", "Line Item", each if [Statement] = "Activities" then "Change in net assets, year to date"
else [Ledger Account] & " " & [Ledger Account Name]),
    #"Changed Type2" = Table.TransformColumnTypes(#"Added Custom1",{{"Line Item", type text}})
in
    #"Changed Type2";

shared Eliminations = let
    Source = TB_Clean,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Intercompany Affiliate] <> "")),
    #"Merged Queries" = Table.NestedJoin(#"Filtered Rows", {"Company"}, Ref_Entity, {"Company"}, "Ref_Entity", JoinKind.LeftOuter),
    #"Expanded Ref_Entity" = Table.ExpandTableColumn(#"Merged Queries", "Ref_Entity", {"Vertical"}, {"Ref_Entity.Vertical"}),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded Ref_Entity",{{"Ref_Entity.Vertical", "Company Vertical"}}),
    #"Merged Queries1" = Table.NestedJoin(#"Renamed Columns", {"Intercompany Affiliate"}, Ref_Entity, {"Company"}, "Ref_Entity", JoinKind.LeftOuter),
    #"Expanded Ref_Entity1" = Table.ExpandTableColumn(#"Merged Queries1", "Ref_Entity", {"Vertical"}, {"Ref_Entity.Vertical"}),
    #"Renamed Columns1" = Table.RenameColumns(#"Expanded Ref_Entity1",{{"Ref_Entity.Vertical", "Affiliate Vertical"}}),
    #"Added Custom" = Table.AddColumn(#"Renamed Columns1", "Same Vertical", each [Company Vertical] = [Affiliate Vertical]),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"Same Vertical", type logical}}),
    #"Filtered Rows1" = Table.SelectRows(#"Changed Type", each ([Same Vertical] = true)),
    #"Multiplied Column" = Table.TransformColumns(#"Filtered Rows1", {{"Net Balance", each _ * -1, type number}}),
    #"Removed Columns" = Table.RemoveColumns(#"Multiplied Column",{"Debit Balance", "Credit Balance", "Company Vertical", "Affiliate Vertical", "Same Vertical"}),
    #"Added Custom1" = Table.AddColumn(#"Removed Columns", "Entry Type", each "Eliminations"),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom1",{{"Entry Type", type text}})
in
    #"Changed Type1";

shared Alloc_Basis = let
    Source = TB_Clean,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Statement] = "Activities") and ([Company] <> "C050")),
    #"Filtered Rows1" = Table.SelectRows(#"Filtered Rows", each Text.StartsWith([Ledger Account], "5")),
    #"Merged Queries" = Table.NestedJoin(#"Filtered Rows1", {"Company"}, Ref_Entity, {"Company"}, "Ref_Entity", JoinKind.LeftOuter),
    #"Expanded Ref_Entity" = Table.ExpandTableColumn(#"Merged Queries", "Ref_Entity", {"Vertical"}, {"Ref_Entity.Vertical"}),
    #"Renamed Columns" = Table.RenameColumns(#"Expanded Ref_Entity",{{"Ref_Entity.Vertical", "Vertical"}}),
    #"Grouped Rows" = Table.Group(#"Renamed Columns", {"Vertical"}, {{"Expense", each List.Sum([Net Balance]), type nullable number}}),
    #"Added Custom" = Table.AddColumn(#"Grouped Rows", "Receiving Company", each if [Vertical] = "Gables/Rosenstiel" then "C100" else "C200"),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"Receiving Company", type text}}),
    #"Added Custom1" = Table.AddColumn(#"Changed Type", "Share", each [Expense] / List.Sum(#"Grouped Rows"[Expense])),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom1",{{"Share", type number}})
in
    #"Changed Type1";

shared Alloc_In = let
    Source = TB_Clean,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Company] = "C050")),
    #"Added Custom" = Table.AddColumn(#"Filtered Rows", "Basis", each Alloc_Basis),
    #"Expanded Basis" = Table.ExpandTableColumn(#"Added Custom", "Basis", {"Receiving Company", "Share"}, {"Receiving Company", "Share"}),
    #"Added Custom1" = Table.AddColumn(#"Expanded Basis", "Allocated", each [Net Balance] * [Share]),
    #"Removed Columns" = Table.RemoveColumns(#"Added Custom1",{"Company", "Net Balance", "Share", "Debit Balance", "Credit Balance"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Columns",{{"Receiving Company", "Company"}, {"Allocated", "Net Balance"}}),
    #"Changed Type" = Table.TransformColumnTypes(#"Renamed Columns",{{"Net Balance", type number}}),
    #"Added Custom2" = Table.AddColumn(#"Changed Type", "Entry Type", each "Shared allocation"),
    #"Changed Type1" = Table.TransformColumnTypes(#"Added Custom2",{{"Entry Type", type text}})
in
    #"Changed Type1";

shared Alloc_Out = let
    Source = TB_Clean,
    #"Filtered Rows" = Table.SelectRows(Source, each ([Company] = "C050")),
    #"Multiplied Column" = Table.TransformColumns(#"Filtered Rows", {{"Net Balance", each _ * -1, type number}}),
    #"Removed Columns" = Table.RemoveColumns(#"Multiplied Column",{"Debit Balance", "Credit Balance"}),
    #"Added Custom" = Table.AddColumn(#"Removed Columns", "Entry Type", each "Shared allocation"),
    #"Changed Type" = Table.TransformColumnTypes(#"Added Custom",{{"Entry Type", type text}})
in
    #"Changed Type";

shared DataFolder = "C:\Data\" meta [IsParameterQuery=true, Type="Text", IsParameterQueryRequired=true];
