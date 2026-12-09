// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: one extension in an independent app contributes a column and logs both triggers.

reportextension 56311 "RPT XA Five Order F" extends "RPT XA Five App Order"
{
    dataset
    {
        add(Head)
        {
            column(FFiveCol; Number) { }
        }
        modify(Head)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('F:row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('F:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}

reportextension 61199 "RPT XA Five Places F" extends "RPT XA Five App Placements"
{
    trigger OnPreReport()
    begin
        Log.Add('F:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}
