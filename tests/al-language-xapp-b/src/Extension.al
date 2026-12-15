reportextension 69516 "NR 0 Member B" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColB; Number) { } }
        addafter(Anchor)
        {
            dataitem(Buffered; "NR Detail")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Batch, Id);
                DataItemLinkReference = Core;
                DataItemLink = Batch = field(Number);
                column(BufferedValue; Id) { }
                trigger OnPreDataItem()
                begin
                    Buffered.Id := 9;
                    Buffered.Batch := 1;
                    Buffered.Insert();
                    Buffered.Id := 10;
                    Buffered.Batch := 2;
                    Buffered.Insert();
                    Buffered.SetCurrentKey(Batch, Flag);
                    Buffered.SetRange(Id, 9);
                    Buffered.SetRange(Flag, false);
                end;
            }
            dataitem(LinkedStored; "NR Detail")
            {
                DataItemLink = Batch = field(Number);
                DataItemLinkReference = Core;
                DataItemTableView = sorting(Id) where(Id = filter(7..8));
                column(LinkedStoredId; Id) { }
            }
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
        addafter(Anchor)
        {
            dataitem(Buffered; "NR Detail")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Batch, Id);
                DataItemLinkReference = Core;
                DataItemLink = Batch = field(Number);
                column(BufferedValue; Id) { }
                trigger OnPreDataItem()
                begin
                    Buffered.Id := 9;
                    Buffered.Batch := 1;
                    Buffered.Insert();
                    Buffered.Id := 10;
                    Buffered.Batch := 2;
                    Buffered.Insert();
                    Buffered.SetCurrentKey(Batch, Flag);
                end;
            }
            dataitem(LinkedStored; "NR Detail")
            {
                DataItemLink = Batch = field(Number);
                DataItemLinkReference = Core;
                DataItemTableView = sorting(Id) where(Id = filter(7..8));
                column(LinkedStoredId; Id) { }
            }
        }

        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                CollectRows();
            end;
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('B');
    end;
    var Log: Codeunit "NR Report Order Log";

    local procedure CollectRows()
    var
        Detail: Record "NR Detail";
        Pointer: RecordRef;
    begin
        Detail.SetRange(Batch, 1);
        if not Detail.FindSet() then
            Error('Missing input.');
        Pointer.GetTable(Detail);
        CopyRow(Detail);
        if (Detail.Count() <> 1) or (Detail.GetFilter(Batch) = '') then
            Error('Caller lost filter.');
    end;

    local procedure CopyRow(RowValue: Record "NR Detail")
    var
        BufferRow: Record "NR Detail" temporary;
    begin
        BufferRow.Copy(RowValue);
        BufferRow.Insert();
        BufferRow.SetRange(Id);
        if (BufferRow.Id <> 7) or (BufferRow.Count() <> 1) or (BufferRow.GetFilter(Batch) <> '') then
            Error('Unexpected copied row %1, filters [%2].', BufferRow.Id, BufferRow.GetFilters());
    end;
}

tableextension 69561 "NR Detail Event" extends "NR Detail"
{
    procedure ReadBuffer(): Boolean
    var
        Seen: Boolean;
        Valid: Boolean;
    begin
        OnReading(Rec, Seen, Valid);
        exit(Seen and Valid);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReading(Detail: Record "NR Detail"; var Seen: Boolean; var Valid: Boolean)
    begin
    end;
}
