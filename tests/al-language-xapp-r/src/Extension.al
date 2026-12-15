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
                CheckRow(); Log.Put('H' + Format(Buffered.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('H');
    end;
    local procedure CheckRow()
    begin
        if not Buffered.ForwardRow() then
            Error('Subscriber skipped.');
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
                CheckRow(); Log.Put('H' + Format(Buffered.Id));
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('H');
    end;
    local procedure CheckRow()
    begin
        if not Buffered.ForwardRow() then
            Error('Subscriber skipped.');
    end;
    var Log: Codeunit "NR Report Order Log";
}

codeunit 69562 "NR Buffer Observer"
{
    [EventSubscriber(ObjectType::Table, Database::"NR Detail", 'OnReading', '', false, false)]
    local procedure Observe(Detail: Record "NR Detail"; var Seen: Boolean; var Valid: Boolean)
    var
        Pointer: RecordRef;
        Back: Record "NR Detail";
    begin
        Pointer.GetTable(Detail);
        Pointer.SetTable(Back);
        Seen := true;
        Valid := (Back.Id = 9) and (Back.Count() = 2) and (Back.GetFilters() = '') and not Back.IsTemporary();
        if not Valid then
            Error('Subscriber row %1 count %2 temp %3 filters [%4].', Back.Id, Back.Count(), Back.IsTemporary(), Back.GetFilters());
    end;
}

tableextension 69563 "NR Detail Relay" extends "NR Detail"
{
    procedure ForwardRow(): Boolean
    begin
        exit(Rec.ReadBuffer());
    end;
}
