reportextension 69511 "NR 0 Member K" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColK; Number) { } }
        add(Stored) { column(SeenStoredK; Id) { } }
        modify(Stored)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('K' + Format(Stored.Id));
            end;
        }
        add(Buffered) { column(SeenBufferedK; Id) { } }
        modify(Buffered)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('K' + Format(Buffered.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('K');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69531 "NR 1 Member K" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColK; Number) { } }
        add(Stored) { column(SeenStoredK; Id) { } }
        modify(Stored)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('K' + Format(Stored.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('K');
    end;
    var Log: Codeunit "NR Report Order Log";
}
