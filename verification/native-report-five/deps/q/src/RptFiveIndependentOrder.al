// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: one extension in an independent app contributes a column and logs both triggers.

reportextension 54463 "RPT XA Five Order Q" extends "RPT XA Five App Order"
{
    dataset
    {
        add(Head)
        {
            column(QFiveCol; Number) { }
        }
        modify(Head)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('Q:row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Q:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}

reportextension 54464 "RPT XA Five Places Q" extends "RPT XA Five App Placements"
{
    trigger OnPreReport()
    begin
        Log.Add('Q:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}
