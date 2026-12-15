reportextension 69602 "NR Order B" extends "NR Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColB; Number) { }
        }
        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('B');
            end;
        }

    }
    trigger OnPreReport()
    begin
        Log.Put('B');
    end;
    var Log: Codeunit "NR Report Order Log";
}

reportextension 69616 "NR Four App Order B" extends "NR Four App Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColB; Number) { }
        }
    }
}

reportextension 69671 "NR Labels B" extends "NR Five Apps Labels"
{
    dataset
    {
        add(Core)
        {
            column(BLabelsCol; Number) { }
        }
    }
}

reportextension 69681 "NR Twice B" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(BTwiceCol; Number) { }
        }
    }
}

reportextension 69691 "NR Places B" extends "NR Five App Placements"
{
    dataset
    {
        addbefore(Anchor)
        {
            dataitem(BeforeAnchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(BeforeAnchorNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
    end;
}
