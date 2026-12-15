table 69650 "NF Report Row"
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
codeunit 69650 "NF Dataset Observations"
{
    SingleInstance = true;
    var TextValue: Text;

    procedure Add(Id: Integer; IsTemp: Boolean)
    begin
        TextValue += StrSubstNo('%1/%2;', Id, IsTemp);
    end;

    procedure Take(): Text
    var Value: Text;
    begin
        Value := TextValue;
        Clear(TextValue);
        exit(Value);
    end;
}
report 69650 "NF Temporary Owner Report"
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
                column(SiblingValue; Number) { }
            }
        }
    }
}
