reportextension 69512 "NR 0 Member F" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColF; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('F');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69532 "NR 1 Member F" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColF; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('F');
    end;
    var Log: Codeunit "NR Report Order Log";
}
