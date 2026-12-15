codeunit 69598 "NR Layout Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    [Test]
    procedure OrderWith13Apps()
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
        if not Report.SaveAs(Report::"NR Layout 13", '', ReportFormat::Xml, Output) then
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
        if (Observe <> 'DEBIFGCJLHAKM7') or (XmlOrder <> 'DEBIFGCJLHAKM') then
            Error('Neutral order assertion failed. Triggers %1, columns %2.', Observe, XmlOrder);
    end;

    [Test]
    procedure OrderWith11Apps()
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
        if not Report.SaveAs(Report::"NR Layout 11", '', ReportFormat::Xml, Output) then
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
        if (Observe <> 'DEBICFJLHAK7') or (XmlOrder <> 'DEBICFJLHAK') then
            Error('Neutral order assertion failed. Triggers %1, columns %2.', Observe, XmlOrder);
    end;

}
