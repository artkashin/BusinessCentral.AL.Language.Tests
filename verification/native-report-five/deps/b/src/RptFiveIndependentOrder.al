// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: one extension in an independent app contributes a column and logs both triggers.

reportextension 61386 "RPT XA Five Order B" extends "RPT XA Five App Order"
{
    dataset
    {
        add(Head)
        {
            column(BFiveCol; Number) { }
        }
        modify(Head)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('B:row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('B:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}

reportextension 61387 "RPT XA Five Places B" extends "RPT XA Five App Placements"
{
    dataset
    {
        addbefore(Anchor)
        {
            dataitem(BeforeAnchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(BeforeAnchorNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('B:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}
