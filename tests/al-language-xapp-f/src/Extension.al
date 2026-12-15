reportextension 69511 "NR 0 Member K" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColK; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('K');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69531 "NR 1 Member K" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColK; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('K');
    end;
    var Log: Codeunit "NR Report Order Log";
}
