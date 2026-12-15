reportextension 69674 "NF Before Item Consumer" extends "NF Before Child Report"
{
    dataset
    {
        modify(BeforeItem)
        {
            trigger OnAfterAfterGetRecord()
            var
                Observation: Codeunit "NF Sibling Observation";
            begin
                Observation.Seen('consumer=', BeforeItem.Id);
            end;
        }
    }
}
reportextension 69675 "NF After Item Consumer" extends "NF After Child Report"
{
    dataset
    {
        add(AfterItem)
        {
            column(ConsumerValue; Number) { }
        }
    }
}


reportextension 69679 "NF Nested Sibling Consumer" extends "NF Nested Sibling Report"
{
    dataset
    {
        add(AddedParent)
        {
            column(ConsumerParentValue; Id) { }
        }
        addbefore(NestedItem)
        {
            dataitem(BeforeNested; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(2));
                column(BeforeNestedValue; Number) { }
            }
        }
        addafter(NestedItem)
        {
            dataitem(AfterNested; "NF Sibling Input")
            {
                DataItemTableView = sorting(Id) where(Id = const(33));
                DataItemLink = Batch = field(Id);
                DataItemLinkReference = AddedParent;
                column(AfterNestedValue; Id) { }
            }

            dataitem(AfterUnlinked; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(4));
                column(AfterUnlinkedValue; Number) { }
            }
        }
    }
}

reportextension 69682 "NF Top Sibling Consumer" extends "NF Top Sibling Report"
{
    dataset
    {
        addbefore(OwnedInteger)
        {
            dataitem(BeforeOwned; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(5));
                column(BeforeOwnedValue; Number) { }
            }
        }
    }
}
