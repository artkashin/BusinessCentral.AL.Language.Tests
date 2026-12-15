// BC versions: 27.5, 28.5, 29.0
codeunit 69500 "NR Report Order Log"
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

table 69500 "NR Detail"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Batch; Integer) { }
        field(3; Flag; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } key(Secondary; Batch, Id) { } }
}
report 69501 "NR Layout 13"
{
    DefaultRenderingLayout = ReportWord;
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TopNumber; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(2));
                column(AnchorNumber; Number) { }
            }
            trigger OnAfterGetRecord()
            begin
                if CurrReport.Preview() or CurrReport.UseRequestPage() then
                    Error('Expected Preview and UseRequestPage both false.');
            end;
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
report 69502 "NR Layout 11"
{
    DefaultRenderingLayout = ReportWord;
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TopNumber; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(2));
                column(AnchorNumber; Number) { }
            }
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
