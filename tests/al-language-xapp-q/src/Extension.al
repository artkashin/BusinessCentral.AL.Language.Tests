reportextension 69520 "NR 0 Member L" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColL; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('L');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69540 "NR 1 Member L" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColL; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('L');
    end;
    var Log: Codeunit "NR Report Order Log";
}
