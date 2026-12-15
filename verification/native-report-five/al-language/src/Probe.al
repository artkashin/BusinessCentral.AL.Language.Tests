codeunit 69676 "NF Report Sibling Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ModifyOnlyBeforeItem()
    var
        Input: Record "NF Sibling Input";
        Observation: Codeunit "NF Sibling Observation";
        Doc: XmlDocument;
    begin
        Input.DeleteAll();
        Input.Id := 21;
        Input.Batch := 1;
        Input.MarkedForDataset := true;
        Input.Insert();
        Input.Id := 22;
        Input.Batch := 2;
        Input.Insert();
        Input.Id := 23;
        Input.Batch := 1;
        Input.MarkedForDataset := false;
        Input.Insert();
        Observation.Take();
        SaveReport(Report::"NF Before Child Report", Doc);
        AssertColumn(Doc, 'BeforeValue', '21');
        if Observation.Take() <> 'owner=21;consumer=21;' then
            Error('The owner and consumer did not see the same linked row in order.');
    end;

    [Test]
    procedure AddColumnOnlyAfterItem()
    var
        Doc: XmlDocument;
    begin
        SaveReport(Report::"NF After Child Report", Doc);
        AssertColumn(Doc, 'AfterValue', '7');
        AssertColumn(Doc, 'ConsumerValue', '7');
    end;


    [Test]
    procedure PlacesBeforeAndAfterForeignNestedItem()
    var
        Input: Record "NF Sibling Input";
        Doc: XmlDocument;
        Rows: XmlNodeList;
        First: XmlNode;
        Second: XmlNode;
        Third: XmlNode;
        Fourth: XmlNode;
        WrittenOrder: Text;
    begin
        Input.DeleteAll();
        Input.Id := 31;
        Input.Batch := 1;
        Input.Insert();
        Input.Id := 32;
        Input.Batch := 31;
        Input.Insert();
        Input.Id := 33;
        Input.Insert();
        SaveReport(Report::"NF Nested Sibling Report", Doc);
        AssertColumn(Doc, 'NestedValue', '32');
        AssertColumn(Doc, 'ConsumerParentValue', '31');
        AssertColumn(Doc, 'BeforeNestedValue', '2');
        AssertColumn(Doc, 'AfterNestedValue', '33');
        AssertColumn(Doc, 'AfterUnlinkedValue', '4');
        Doc.SelectNodes('//*[local-name()="Column"][@name="BeforeNestedValue" or @name="NestedValue" or @name="AfterNestedValue" or @name="AfterUnlinkedValue"]', Rows);
        if (Rows.Count <> 4) or not Rows.Get(1, First) or not Rows.Get(2, Second) or not Rows.Get(3, Third) or not Rows.Get(4, Fourth) then
            Error('The neutral report did not return four sibling columns.');
        WrittenOrder := First.AsXmlElement().InnerText() + '/' + Second.AsXmlElement().InnerText() + '/' + Third.AsXmlElement().InnerText() + '/' + Fourth.AsXmlElement().InnerText();
        if WrittenOrder <> '2/32/33/4' then
            Error('The neutral report wrote its sibling columns in a different order.');
    end;


    [Test]
    procedure PlacesBeforeForeignIntegerWhenOwnerBreaks()
    var
        Doc: XmlDocument;
        Rows: XmlNodeList;
        First: XmlNode;
        Second: XmlNode;
        Order: Text;
    begin
        SaveReport(Report::"NF Top Sibling Report", Doc);
        AssertColumn(Doc, 'AnchorValue', '3');
        AssertColumn(Doc, 'BeforeOwnedValue', '5');
        Doc.SelectNodes('//*[local-name()="Column"][@name="AnchorValue" or @name="BeforeOwnedValue" or @name="OwnedIntegerValue"]', Rows);
        if (Rows.Count <> 2) or not Rows.Get(1, First) or not Rows.Get(2, Second) then
            Error('The neutral report did not return two sibling columns.');
        Order := First.AsXmlElement().InnerText() + '/' + Second.AsXmlElement().InnerText();
        if Order <> '3/5' then
            Error('The neutral report wrote its sibling columns in a different order.');
    end;

    local procedure SaveReport(Id: Integer; var Doc: XmlDocument)
    var
        Blob: Codeunit "Temp Blob";
        Writer: OutStream;
        Reader: InStream;
    begin
        Blob.CreateOutStream(Writer);
        if not Report.SaveAs(Id, '', ReportFormat::Xml, Writer) then
            Error('The neutral report could not be saved.');
        Blob.CreateInStream(Reader);
        XmlDocument.ReadFrom(Reader, Doc);
    end;

    local procedure AssertColumn(Doc: XmlDocument; Name: Text; Expected: Text)
    var
        Nodes: XmlNodeList;
        Value: XmlNode;
    begin
        Doc.SelectNodes(StrSubstNo('//*[local-name()="Column"][@name="%1"]', Name), Nodes);
        if (Nodes.Count <> 1) or not Nodes.Get(1, Value) then
            Error('The neutral report returned a different number of rows for %1.', Name);
        if Value.AsXmlElement().InnerText() <> Expected then
            Error('The neutral report column %1 had a different value.', Name);
    end;
}
