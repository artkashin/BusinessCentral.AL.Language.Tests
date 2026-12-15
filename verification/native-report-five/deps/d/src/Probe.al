reportextension 69601 "NR Order D" extends "NR Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColD; Number) { }
        }
        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('D');
            end;
        }

    }
    trigger OnPreReport()
    begin
        Log.Put('D');
    end;
    var Log: Codeunit "NR Report Order Log";
}

reportextension 69618 "NR Four App Order D" extends "NR Four App Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColD; Number) { }
        }
    }
}

reportextension 69673 "NR Labels D" extends "NR Five Apps Labels"
{
    dataset
    {
        add(Core)
        {
            column(DLabelsCol; Number) { }
        }
    }
}

reportextension 69683 "NR Twice D" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(DTwiceCol; Number) { }
        }
    }
}

reportextension 69693 "NR Places D" extends "NR Five App Placements"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(AfterAnchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AfterAnchorNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
    end;
}
