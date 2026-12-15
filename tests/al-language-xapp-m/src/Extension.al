reportextension 69515 "NR 0 Member A" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColA; Number) { } }
        add(Stored) { column(SeenStoredA; Id) { } }
        modify(Stored)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('A' + Format(Stored.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('A');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69535 "NR 1 Member A" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColA; Number) { } }
    }
    trigger OnPreReport()
    begin
        Log.Put('A');
    end;
    var Log: Codeunit "NR Report Order Log";
}
