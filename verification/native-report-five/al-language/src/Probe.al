// Each observation names only synthetic columns and trigger markers.
codeunit 69607 "NR Report Batch Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ObserveOrder()
    var
        Log: Codeunit "NR Report Order Log";
        Buffer: Codeunit "Temp Blob";
        Output: OutStream;
        Input: InStream;
        Document: XmlDocument;
        Columns: XmlNodeList;
        Column: XmlNode;
        Attr: XmlAttribute;
        Element: XmlElement;
        XmlOrder: Text;
        Observe: Text;
    begin
        Log.Take();
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(Report::"NR Report Order", '', ReportFormat::Xml, Output) then
            Error('Neutral report save failed. %1', GetLastErrorText());
        Buffer.CreateInStream(Input);
        XmlDocument.ReadFrom(Input, Document);
        Document.SelectNodes('//*[local-name()="Column"]', Columns);
        foreach Column in Columns do begin
            Element := Column.AsXmlElement();
            if Element.Attributes().Get('name', Attr) and Attr.Value().StartsWith('Col') then
                XmlOrder += Attr.Value().Substring(4);
        end;
        Observe := Log.Take();
        if (Observe <> 'BEADCBEADC') or (XmlOrder <> 'BEADC') then
            Error('Neutral order assertion failed. Triggers %1, columns %2.', Observe, XmlOrder);
    end;

    [Test]
    procedure FourApps()
    begin
        SaveXml(Report::"NR Four App Report Order");
    end;

    [Test]
    procedure PlainReport()
    begin
        SaveXml(Report::"NR Plain Report");
    end;

    [Test]
    procedure FiveAppsWithLabels()
    begin
        SaveXml(Report::"NR Five Apps Labels");
    end;

    [Test]
    procedure FiveAppsWithTwoExtensionsInOneApp()
    begin
        SaveXml(Report::"NR Five Apps Twice");
    end;

    local procedure SaveXml(ReportId: Integer)
    var
        Buffer: Codeunit "Temp Blob";
        Output: OutStream;
    begin
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(ReportId, '', ReportFormat::Xml, Output) then
            Error('Neutral report save failed. %1', GetLastErrorText());
    end;
}
