codeunit 69626 "NR Five Report Render Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SaveXmlWithPlacements()
    var
        Buffer: Codeunit "Temp Blob";
        Output: OutStream;
        Input: InStream;
        Document: XmlDocument;
        Items: XmlNodeList;
        Item: XmlNode;
        Name: XmlAttribute;
        Order: Text;
    begin
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(Report::"NR Five App Placements", '', ReportFormat::Xml, Output) then
            Error('Neutral report save failed.');
        Buffer.CreateInStream(Input);
        XmlDocument.ReadFrom(Input, Document);
        Document.SelectNodes('//*[local-name()="DataItem"]', Items);
        foreach Item in Items do
            if Item.AsXmlElement().Attributes().Get('name', Name) then
                Order += Name.Value() + ',';
        if Order <> 'Root,FirstChild,BeforeAnchor,Anchor,AfterAnchor,' then
            Error('Unexpected placement %1.', Order);
    end;

    [Test]
    procedure SavePdfWithRecordRef()
    var
        Log: Codeunit "NR Report Order Log";
        Buffer: Codeunit "Temp Blob";
        Numbers: Record Integer;
        Source: RecordRef;
        Output: OutStream;
    begin
        Log.Take();
        Numbers.SetRange(Number, 1);
        Source.GetTable(Numbers);
        Buffer.CreateOutStream(Output);
        if not Report.SaveAs(Report::"NR Report Order", '', ReportFormat::Pdf, Output, Source) then
            Error('Neutral report save failed.');
        Source.Close();
        if not Buffer.HasValue() then
            Error('The rendered report was empty.');
        if Log.Take() <> 'BEADCBEADC' then
            Error('Unexpected report trigger order.');
    end;
}
