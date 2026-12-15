reportextension 69655 "NF Temporary Item Owner" extends "NF Temporary Owner Report"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(Owned; "NF Report Row")
            {
                UseTemporary = true;
                DataItemTableView = sorting(Id);
                DataItemLinkReference = Core;
                DataItemLink = Batch = field(Number);
                column(OwnerId; Id) { }

                trigger OnPreDataItem()
                begin
                    Owned.Init();
                    Owned.Id := 101;
                    Owned.Batch := 1;
                    Owned.Insert();
                    Owned.Init();
                    Owned.Id := 202;
                    Owned.Batch := 2;
                    Owned.Insert();
                end;
            }
        }
    }
}
