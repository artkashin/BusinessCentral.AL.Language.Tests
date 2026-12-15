reportextension 69605 "NR Order C" extends "NR Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColC; Number) { }
        }
        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('C');
            end;
        }

    }
    trigger OnPreReport()
    begin
        Log.Put('C');
    end;
    var Log: Codeunit "NR Report Order Log";
}

reportextension 69617 "NR Four App Order C" extends "NR Four App Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColC; Number) { }
        }
    }
}

reportextension 69672 "NR Labels C" extends "NR Five Apps Labels"
{
    dataset
    {
        add(Core)
        {
            column(CLabelsCol; Number) { }
        }
    }
}

reportextension 69682 "NR Twice C" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(CTwiceCol; Number) { }
        }
    }
}

reportextension 69692 "NR Places C" extends "NR Five App Placements"
{
    trigger OnPreReport()
    begin
    end;
}
