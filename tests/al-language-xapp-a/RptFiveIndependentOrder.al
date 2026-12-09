// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible).
// local object: five independent apps extend the same report to measure dataset and row-trigger order.
// Tests: tests/al-language/reports/extensions/IndependentAppsOrderRule.al.

report 97997 "RPT XA Five App Order"
{
    UsageCategory = None;
    DefaultRenderingLayout = FiveWord;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(HeadNo; Number) { }
        }
    }

    rendering
    {
        layout(FiveWord)
        {
            Type = Word;
            // Reuses the static text layout from layouts-html-text/HtDefaults.docx.
            LayoutFile = './RptFiveIndependentOrder.docx';
        }
    }
}

report 97999 "RPT XA Five App Placements"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Root; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(RootNo; Number) { }
            dataitem(Anchor; Integer)
            {
                DataItemTableView = sorting(Number) where(Number = const(1));
                column(AnchorNo; Number) { }
            }
        }
    }
}
