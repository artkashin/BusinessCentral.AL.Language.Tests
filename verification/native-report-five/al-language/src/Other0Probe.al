codeunit 69656 "NF Report and Date Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DateWithNoWidth()
    var
        PriorLanguage: Integer;
        Formatted: Text;
    begin
        PriorLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Formatted := Format(20240115D, 0, 0);
        GlobalLanguage(PriorLanguage);
        if Formatted <> '01/15/24' then
            Error('The date without a width was [%1].', Formatted);
    end;

    [Test]
    procedure TemporaryOwnerUsesItsLinkedRow()
    var
        Blob: Codeunit "Temp Blob";
        Log: Codeunit "NF Dataset Observations";
        OutS: OutStream;
        InS: InStream;
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Value: XmlNode;
    begin
        Log.Take();
        Blob.CreateOutStream(OutS);
        if not Report.SaveAs(Report::"NF Temporary Owner Report", '', ReportFormat::Xml, OutS) then
            Error('Neutral temporary report could not be saved.');
        Blob.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Doc);
        Doc.SelectNodes('//*[local-name()="Column"][@name="ConsumerId"]', Nodes);
        if (Nodes.Count <> 1) or not Nodes.Get(1, Value) then
            Error('Expected one linked temporary row in the consumer column.');
        if Value.AsXmlElement().InnerText() <> '101' then
            Error('The consumer column did not read the linked temporary row.');
        if Log.Take() <> '101/Yes;' then
            Error('The consumer trigger did not see the same temporary row once.');
    end;

    [Test]
    procedure DateWithWidthNine()
    var
        PriorLanguage: Integer;
        FirstDate: Date;
        SecondDate: Date;
        One: Text;
        Two: Text;
    begin
        PriorLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        FirstDate := 20240115D;
        SecondDate := 20271103D;
        One := Format(FirstDate, 9, 0);
        Two := Format(SecondDate, 9, 0);
        GlobalLanguage(PriorLanguage);
        if (One <> ' 01/15/24') or (Two <> ' 11/03/27') then
            Error('Neutral Date rendering was [%1] and [%2].', One, Two);
    end;

}
