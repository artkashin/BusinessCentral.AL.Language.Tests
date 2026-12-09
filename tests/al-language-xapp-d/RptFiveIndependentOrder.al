// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: one extension in an independent app contributes a column and logs both triggers.

reportextension 61191 "RPT XA Five Order D" extends "RPT XA Five App Order"
{
    dataset
    {
        add(Head)
        {
            column(DFiveCol; Number) { }
        }
        modify(Head)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('D:row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('D:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}

reportextension 61192 "RPT XA Five Places D" extends "RPT XA Five App Placements"
{
    dataset
    {
        addafter(Anchor)
        {
            dataitem(AfterAnchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AfterAnchorNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('D:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}
