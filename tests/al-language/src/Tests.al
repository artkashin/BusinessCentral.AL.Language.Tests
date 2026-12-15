codeunit 69598 "NR Layout Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    [Test]
    procedure StoredOrderWith13Apps()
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
        Seed();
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
        Document.SelectNodes('//*[local-name()="Column"][@name="LinkedStoredId"]', Columns);
        if (Columns.Count <> 1) or not Columns.Get(1, Column) then
            Error('Expected only the linked stored row.');
        if Column.AsXmlElement().InnerText() <> '7' then
            Error('Incorrect linked stored row.');
        Observe := Log.Take();
        if (Observe <> 'DEBIGLHACFJKMA7K7H9J9K9') or (XmlOrder <> 'DEBIGLHACFJKM') then
            Error('Neutral order assertion failed. Triggers %1, columns %2.', Observe, XmlOrder);
    end;

    [Test]
    procedure StoredPdfWith13Apps()
    var
        Log: Codeunit "NR Report Order Log";
        Buffer: Codeunit "Temp Blob";
        Numbers: Record Integer;
        Source: RecordRef;
        Output: OutStream;
    begin
        Seed();
        Log.Take();
        Numbers.SetRange(Number, 1);
        Source.GetTable(Numbers);
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(Report::"NR Layout 13", '', ReportFormat::Pdf, Output, Source) then
            Error('Neutral report save failed.');
        Source.Close();
        if not Buffer.HasValue() then
            Error('The rendered report was empty.');
        if Log.Take() <> 'DEBIGLHACFJKMA7K7H9J9K9' then
            Error('Unexpected report trigger order.');
    end;
    [Test]
    procedure StoredOrderWith11Apps()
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
        Seed();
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
        Document.SelectNodes('//*[local-name()="Column"][@name="LinkedStoredId"]', Columns);
        if (Columns.Count <> 1) or not Columns.Get(1, Column) then
            Error('Expected only the linked stored row.');
        if Column.AsXmlElement().InnerText() <> '7' then
            Error('Incorrect linked stored row.');
        Observe := Log.Take();
        if (Observe <> 'DEBILHACFJKK7H9J9') or (XmlOrder <> 'DEBILHACFJK') then
            Error('Neutral order assertion failed. Triggers %1, columns %2.', Observe, XmlOrder);
    end;

    [Test]
    procedure StoredPdfWith11Apps()
    var
        Log: Codeunit "NR Report Order Log";
        Buffer: Codeunit "Temp Blob";
        Numbers: Record Integer;
        Source: RecordRef;
        Output: OutStream;
    begin
        Seed();
        Log.Take();
        Numbers.SetRange(Number, 1);
        Source.GetTable(Numbers);
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(Report::"NR Layout 11", '', ReportFormat::Pdf, Output, Source) then
            Error('Neutral report save failed.');
        Source.Close();
        if not Buffer.HasValue() then
            Error('The rendered report was empty.');
        if Log.Take() <> 'DEBILHACFJKK7H9J9' then
            Error('Unexpected report trigger order.');
    end;

    local procedure Seed()
    var Detail: Record "NR Detail";
    begin
        Detail.DeleteAll();
        Detail.Id := 7;
        Detail.Batch := 1;
        Detail.Insert();
        Detail.Id := 8;
        Detail.Batch := 2;
        Detail.Insert();
    end;
}
