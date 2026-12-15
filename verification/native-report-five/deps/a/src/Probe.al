table 69670 "NF Sibling Input"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Batch; Integer) { }
        field(3; MarkedForDataset; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
codeunit 69670 "NF Sibling Observation"
{
    SingleInstance = true;
    var Output: Text;

    procedure Seen(Prefix: Text; Id: Integer)
    begin
        Output += Prefix + Format(Id) + ';';
    end;

    procedure Take(): Text
    var Result: Text;
    begin
        Result := Output;
        Clear(Output);
        exit(Result);
    end;
}

report 69670 "NF Before Child Report"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(ParentValue; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AnchorValue; Number) { }
            }
        }
    }
}

report 69671 "NF After Child Report"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(ParentValue; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AnchorValue; Number) { }
            }
        }
    }
}


report 69677 "NF Nested Sibling Report"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(ParentValue; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AnchorValue; Number) { }
            }
        }
    }
}

report 69680 "NF Top Sibling Report"
{
    dataset
    {
        dataitem(Core; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(ParentValue; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(3));
                column(AnchorValue; Number) { }
            }
        }
    }
}
