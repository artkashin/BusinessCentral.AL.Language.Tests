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
                DataItemTableView = sorting(Id);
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
                end;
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
                DataItemTableView = sorting(Id);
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
                end;
            }
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('B');
    end;
    var Log: Codeunit "NR Report Order Log";
}
