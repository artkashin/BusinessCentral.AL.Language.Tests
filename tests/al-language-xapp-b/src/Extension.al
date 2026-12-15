reportextension 69516 "NR 0 Member B" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColB; Number) { } }
        add(Added) { column(SeenNumber; Number) { } }
        modify(Added)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put(Format(Added.Number));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('B');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69536 "NR 1 Member B" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColB; Number) { } }
        add(Added) { column(SeenNumber; Number) { } }
        modify(Added)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put(Format(Added.Number));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('B');
    end;
    var Log: Codeunit "NR Report Order Log";
}
