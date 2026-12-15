reportextension 69519 "NR 0 Member I" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColI; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('I');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69539 "NR 1 Member I" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColI; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('I');
    end;
    var Log: Codeunit "NR Report Order Log";
}
