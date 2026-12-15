reportextension 69513 "NR 0 Member M" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColM; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('M');
    end;
    var Log: Codeunit "NR Report Order Log";
}
