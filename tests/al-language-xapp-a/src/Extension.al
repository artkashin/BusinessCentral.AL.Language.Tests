reportextension 69521 "NR 0 Member D" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColD; Number) { } }
        addbefore(Anchor)
        {
            dataitem(Stored; "NR Detail")
            {
                DataItemTableView = sorting(Id);
                DataItemLink = Batch = field(Number);
                column(StoredValue; Id) { }
                
            }
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('D');
    end;
    var Log: Codeunit "NR Report Order Log";
}
reportextension 69541 "NR 1 Member D" extends "NR Layout 11"
{
    dataset
    {
        add(Core) { column(ColD; Number) { } }
        addbefore(Anchor)
        {
            dataitem(Stored; "NR Detail")
            {
                DataItemTableView = sorting(Id);
                DataItemLink = Batch = field(Number);
                column(StoredValue; Id) { }
                trigger OnPreDataItem() begin SetRange(Id, 7, 8); end;
            }
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('D');
    end;
    var Log: Codeunit "NR Report Order Log";
}
