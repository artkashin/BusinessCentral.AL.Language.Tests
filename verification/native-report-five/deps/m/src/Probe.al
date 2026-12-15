reportextension 69652 "NF Temporary Item Consumer" extends "NF Temporary Owner Report"
{
    dataset
    {
        add(Owned)
        {
            column(ConsumerId; Id) { }
        }
        modify(Owned)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Observe.Add(Owned.Id, Owned.IsTemporary());
            end;
        }
    }
    var Observe: Codeunit "NF Dataset Observations";
}
