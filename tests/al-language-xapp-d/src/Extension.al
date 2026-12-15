reportextension 69518 "NR 0 Member E" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColE; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('E');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69538 "NR 1 Member E" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColE; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('E');
    end;
    var Log: Codeunit "NR Report Order Log";
}
