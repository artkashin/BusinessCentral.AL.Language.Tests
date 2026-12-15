reportextension 69672 "NF Before Item Owner" extends "NF Before Child Report"
{
    dataset
    {
        addbefore(Anchor)
        {
            dataitem(BeforeItem; "NF Sibling Input")
            {
                DataItemTableView = sorting(Id);
                DataItemLink = Batch = field(Number);
                column(BeforeValue; Id) { }

                trigger OnPreDataItem()
                begin
                    SetRange(MarkedForDataset, true);
                end;

                trigger OnAfterGetRecord()
                var
                    Observation: Codeunit "NF Sibling Observation";
                begin
                    Observation.Seen('owner=', Id);
                end;
            }
        }
    }
}
reportextension 69673 "NF After Item Owner" extends "NF After Child Report"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(AfterItem; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(7));
                column(AfterValue; Number) { }
            }
        }
    }
}


reportextension 69678 "NF Nested Sibling Owner" extends "NF Nested Sibling Report"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(AddedParent; "NF Sibling Input")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id) where(Id = const(31));
                DataItemLink = Batch = field(Number);
                DataItemLinkReference = Core;
                column(AddedParentValue; Id) { }
                dataitem(NestedItem; "NF Sibling Input")
                {
                    DataItemTableView = sorting(Id) where(Id = const(32));
                    DataItemLink = Batch = field(Id);
                    DataItemLinkReference = AddedParent;
                    column(NestedValue; Id) { }
                }

                trigger OnPreDataItem()
                begin
                    Init();
                    Id := 31;
                    Batch := 1;
                    Insert();
                end;
            }
        }
    }
}

reportextension 69681 "NF Top Sibling Owner" extends "NF Top Sibling Report"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(OwnedInteger; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(7));
                column(OwnedIntegerValue; Number) { }

                trigger OnPreDataItem()
                begin
                    CurrReport.Break();
                end;
            }
        }
    }
}
