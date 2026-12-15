reportextension 69510 "NR 0 Member C" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColC; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('C');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69530 "NR 1 Member C" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColC; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('C');
    end;
    var Log: Codeunit "NR Report Order Log";
}
