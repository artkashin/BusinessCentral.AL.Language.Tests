// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), W3 Dataset (67703); cross-app fixtures tests/al-language-xapp-a/R7358XaOrderRule.al
//   (report 97996, log 97993) and the extensions R7358X<b,d,e,f>OrderRule.al in apps B, D, E and F
//   (app E is the folder tests/al-language-xapp-m, app name AL Language XApp M; its labels keep the letter E).
// Area: the rule that orders the report extensions of apps with no dependency path between them (al-runner issue 7358). Four
//   apps extend one report; each candidate rule (app id as text, as Guid bytes, as a SQL Server uniqueidentifier, app name,
//   publisher, publish order, extension object id, extension name) predicts another order of the four (see the fixture file
//   of app A). Observed: the columns of the SaveAs Xml dataset in document order, the order of the OnPreReport triggers, the
//   order of the labels in the dataset, and for the request page the OnOpenPage and OnClosePage order and the order of the
//   fields in the parameters text (each app adds one field after the same base field), and the dataset part of
//   Report.WordXmlPart (the elements from Labels on). Report.WordXmlPart lists the labels and the columns of each data item
//   sorted by name, whatever the app order (B, D, E, F here, with the base column HeadNo after FCol).
//   Also the label order of the two-app reports 97994 and 97995 (B and D; their extensions each declare one label).
// Already pinned elsewhere: two apps, B before D, for the dataset, the triggers and the request page
//   (reports/extensions/IndependentAppsReportExtensions.al; it observes Report.WordXmlPart but does not assert it).
// BC versions: 27-29
codeunit 62361 "RPT Order Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Column names of a dataset in document order, each followed by a comma.
    local procedure Columns(Xml: Text): Text
    var
        Dataset: Codeunit "W3 Dataset";
        Line: Text;
        Result: Text;
        At: Integer;
    begin
        foreach Line in Xml.Split(Dataset.Lf()) do begin
            Line := Line.Trim();
            if Line.StartsWith('<Column ') then begin
                At := Line.IndexOf('name="');
                if At > 0 then begin
                    Line := Line.Substring(At + StrLen('name="'));
                    Result += Line.Substring(1, Line.IndexOf('"') - 1) + ',';
                end;
            end;
        end;
        exit(Result);
    end;

    [Test]
    procedure Report_SaveAsXml_FiveIndependentAppsAddsColumnsInAppIdOrder()
    var
        Observer: Codeunit "Probe Observer";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Initialize();
        Observer.Observe('saved', Format(Dataset.Save(Report::"RPT XA Five App Order", '', Xml)));
        Observer.Observe('columns', Columns(Xml));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('columns', 'HeadNo,EFiveCol,QFiveCol,BFiveCol,DFiveCol,FFiveCol,');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXml_FiveIndependentAppsRunsTriggersInAppIdOrder()
    var
        Observer: Codeunit "Probe Observer";
        Dataset: Codeunit "W3 Dataset";
        Xml: Text;
    begin
        Initialize();
        Observer.Observe('saved', Format(Dataset.Save(Report::"RPT XA Five App Order", '', Xml)));
        Observer.Expect('saved', 'Yes');
        ObserveFiveAppLog(Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsXmlWithRecordRef_FiveIndependentAppsRunsTriggersInAppIdOrder()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Codeunit "Temp Blob";
        Head: Record Integer;
        Source: RecordRef;
        Output: OutStream;
    begin
        Initialize();
        Head.SetRange(Number, 1);
        Source.GetTable(Head);
        Buffer.CreateOutStream(Output);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"RPT XA Five App Order", '', ReportFormat::Xml, Output, Source)));
        Source.Close();
        Observer.Expect('saved', 'Yes');
        ObserveFiveAppLog(Observer);
        Observer.Verify();
    end;


    [Test]
    procedure Report_SaveAsXml_FiveIndependentAppsKeepDataItemPlacements()
    var
        Observer: Codeunit "Probe Observer";
        Dataset: Codeunit "W3 Dataset";
        Document: XmlDocument;
        Items: XmlNodeList;
        Item: XmlNode;
        Name: XmlAttribute;
        Xml: Text;
        Order: Text;
    begin
        Initialize();
        Observer.Observe('saved', Format(Dataset.Save(Report::"RPT XA Five App Placements", '', Xml)));
        if not XmlDocument.ReadFrom(Xml, Document) then
            Error('The saved report did not contain XML.');
        Document.SelectNodes('//*[local-name()="DataItem"]', Items);
        foreach Item in Items do
            if Item.AsXmlElement().Attributes().Get('name', Name) then
                Order += Name.Value() + ',';
        Observer.Observe('placement', Order);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('placement', 'Root,FirstChild,BeforeAnchor,Anchor,AfterAnchor,');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SaveAsPdfWithRecordRef_FiveIndependentAppsRunsTriggersInAppIdOrder()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Codeunit "Temp Blob";
        Head: Record Integer;
        Source: RecordRef;
        Output: OutStream;
    begin
        Initialize();
        Head.SetRange(Number, 1);
        Source.GetTable(Head);
        Buffer.CreateOutStream(Output);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"RPT XA Five App Order", '', ReportFormat::Pdf, Output, Source)));
        Source.Close();
        Observer.Observe('has output', Format(Buffer.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('has output', 'Yes');
        ObserveFiveAppLog(Observer);
        Observer.Verify();
    end;

    local procedure ObserveFiveAppLog(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "RPT XA Indep Log";
    begin
        Observer.Observe('trigger order', Log.Take());
        Observer.Expect('trigger order', 'E:pre;Q:pre;B:pre;D:pre;F:pre;E:row;Q:row;B:row;D:row;F:row;');
    end;

    local procedure Initialize()
    var
        Log: Codeunit "RPT XA Indep Log";
    begin
        Log.Take();
    end;
}
