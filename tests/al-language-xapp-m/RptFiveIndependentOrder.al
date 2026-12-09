// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: one extension in an independent app contributes a column and logs both triggers.

reportextension 61196 "RPT XA Five Order E" extends "RPT XA Five App Order"
{
    dataset
    {
        add(Head)
        {
            column(EFiveCol; Number) { }
        }
        modify(Head)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('E:row');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('E:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}

reportextension 61197 "RPT XA Five Places E" extends "RPT XA Five App Placements"
{
    dataset
    {
        addfirst(Root)
        {
            dataitem(FirstChild; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(FirstChildNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('E:pre');
    end;

    var
        Log: Codeunit "RPT XA Indep Log";
}
