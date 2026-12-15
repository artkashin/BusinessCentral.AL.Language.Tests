// BC versions: 27.5, 28.5, 29.0
codeunit 69600 "NR Report Order Log"
{
    SingleInstance = true;
    var Log: Text;

    procedure Put(Token: Text)
    begin
        Log += Token;
    end;

    procedure Take(): Text
    var Result: Text;
    begin
        Result := Log;
        Clear(Log);
        exit(Result);
    end;
}
report 69600 "NR Report Order"
{
    DefaultRenderingLayout = ReportWord;

    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(BaseColumn; Number) { }
        }
    }

    rendering
    {
        layout(ReportWord)
        {
            Type = Word;
            LayoutFile = './src/ReportOrder.docx';
        }
    }
}

report 69608 "NR Four App Report Order"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(BaseColumn; Number) { }
        }
    }
}

report 69609 "NR Plain Report"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(BaseColumn; Number) { }
        }
    }
}

report 69623 "NR Five Apps Labels"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(BaseColumn; Number) { }
        }
    }
}

report 69624 "NR Five Apps Twice"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(BaseColumn; Number) { }
        }
    }
}

report 69625 "NR Five App Placements"
{
    dataset
    {
        dataitem(Root; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(RootNo; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AnchorNo; Number) { }
            }
        }
    }
}
