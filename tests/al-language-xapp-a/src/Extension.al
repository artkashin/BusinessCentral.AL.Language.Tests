reportextension 69521 "NR 0 Member D" extends "NR Layout 13"
{
    dataset
    {
        add(Core) { column(ColD; Number) { } }
        addafter(Anchor)
        {
            dataitem(Added; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(7));
                column(OwnedNumber; Number) { }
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
        addafter(Anchor)
        {
            dataitem(Added; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(7));
                column(OwnedNumber; Number) { }
            }
        }
    }
    trigger OnPreReport()
    begin
        Log.Put('D');
    end;
    var Log: Codeunit "NR Report Order Log";
}
