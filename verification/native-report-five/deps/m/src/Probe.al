reportextension 69603 "NR Order E" extends "NR Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColE; Number) { }
        }
        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('E');
            end;
        }

    }
    trigger OnPreReport()
    begin
        Log.Put('E');
    end;
    var Log: Codeunit "NR Report Order Log";
}

reportextension 69674 "NR Labels E" extends "NR Five Apps Labels"
{
    dataset
    {
        add(Core)
        {
            column(ELabelsCol; Number) { }
        }
    }
}

reportextension 69684 "NR Twice E" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(ETwiceCol; Number) { }
        }
    }
}

reportextension 69694 "NR Places E" extends "NR Five App Placements"
{
    trigger OnPreReport()
    begin
    end;
}
