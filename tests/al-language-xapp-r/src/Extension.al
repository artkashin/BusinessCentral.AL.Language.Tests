reportextension 69522 "NR 0 Member H" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColH; Number) { } }
        add(Buffered) { column(SeenBufferedH; Id) { } }
        modify(Buffered)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('H' + Format(Buffered.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('H');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69542 "NR 1 Member H" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColH; Number) { } }
        add(Buffered) { column(SeenBufferedH; Id) { } }
        modify(Buffered)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('H' + Format(Buffered.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('H');
    end;
    var Log: Codeunit "NR Report Order Log";
}
