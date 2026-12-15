reportextension 69604 "NR Order A" extends "NR Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColA; Number) { }
        }
        modify(Core)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Put('A');
            end;
        }

    }
    trigger OnPreReport()
    begin
        Log.Put('A');
    end;
    var Log: Codeunit "NR Report Order Log";
}

reportextension 69615 "NR Four App Order A" extends "NR Four App Report Order"
{
    dataset
    {
        add(Core)
        {
            column(ColA; Number) { }
        }
    }
}

reportextension 69670 "NR Labels A" extends "NR Five Apps Labels"
{
    dataset
    {
        add(Core)
        {
            column(ALabelsCol; Number) { }
        }
    }
    labels { OrderLabel = 'A'; }
}

reportextension 69680 "NR Twice A" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(ATwiceCol; Number) { }
        }
    }
}

reportextension 69685 "NR Second Extension In A" extends "NR Five Apps Twice"
{
    dataset
    {
        add(Core)
        {
            column(ASecondCol; Number) { }
        }
    }
}

reportextension 69690 "NR Places A" extends "NR Five App Placements"
{
    dataset
    {
        addfirst(Root)
        {
            dataitem(FirstChild; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(FirstChildNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
    end;
}
