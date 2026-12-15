reportextension 69517 "NR 0 Member G" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColG; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('G');
    end;
    var Log: Codeunit "NR Report Order Log";
}
