reportextension 69514 "NR 0 Member J" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColJ; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('J');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69534 "NR 1 Member J" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColJ; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('J');
    end;
    var Log: Codeunit "NR Report Order Log";
}
