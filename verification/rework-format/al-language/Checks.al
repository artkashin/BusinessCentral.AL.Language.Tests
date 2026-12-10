table 55190 "Neutral Transfer Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Marker; Integer)
        {
            trigger OnValidate()
            begin
                VerifyPrevious(Rec, xRec);
            end;
        }
        field(3; "Group Code"; Code[10]) { }
        field(4; "Batch Code"; Code[10]) { }
        field(5; Amount; Decimal)
        {
            trigger OnValidate()
            begin
                VerifyCurrent(Rec, xRec);
            end;
        }
    }

    keys
    {
        key(PK; Id, "Group Code", "Batch Code") { Clustered = true; }
    }

    local procedure VerifyPrevious(Current: Record "Neutral Transfer Row"; Previous: Record "Neutral Transfer Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "Neutral Reference Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        Fresh: Record "Neutral Transfer Row";
    begin
        if Current.Marker = Previous.Marker then
            exit;
        if Previous.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value previous row must have a fresh view.');
        Ref.GetTable(Previous);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount);
        if (ObservedId <> Previous.Id) or (Observed <> Previous.Marker) then
            Error('Expected the transferred record to preserve the previous field values.');
        if ObservedView <> Previous.GetView(false) then
            Error('Expected the transferred record to preserve its view. Actual %1, expected %2.', ObservedView, Previous.GetView(false));
    end;

    local procedure VerifyCurrent(Current: Record "Neutral Transfer Row"; Previous: Record "Neutral Transfer Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "Neutral Reference Relay";
        ObservedId: Integer;
        ObservedMarker: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        Fresh: Record "Neutral Transfer Row";
    begin
        if Current.Amount = Previous.Amount then
            exit;
        if Current.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value current row must have a fresh view.');
        Ref.GetTable(Current);
        Relay.ReadThroughEvent(Ref, ObservedId, ObservedMarker, ObservedView, ObservedAmount);
        if (ObservedId <> Current.Id) or (ObservedAmount <> Current.Amount) then
            Error('Expected SetTable to preserve the validated amount and current key.');
        if ObservedView <> Fresh.GetView(false) then
            Error('Expected SetTable to preserve the current copy''s fresh view.');
    end;
}

codeunit 55191 "Neutral Reference Relay"
{
    procedure ReadThroughEvent(Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal)
    begin
        OnReadReference(Ref, ObservedId, Observed, ObservedView, ObservedAmount);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal)
    begin
    end;
}

codeunit 55192 "Neutral Reference Reader"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Neutral Reference Relay", 'OnReadReference', '', false, false)]
    local procedure ReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal)
    var
        CopyRow: Record "Neutral Transfer Row";
    begin
        Ref.SetTable(CopyRow);
        ObservedId := CopyRow.Id;
        Observed := CopyRow.Marker;
        ObservedAmount := CopyRow.Amount;
        ObservedView := CopyRow.GetView(false);
    end;
}

codeunit 55193 "Neutral Runtime Probe Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FilteredUnavailableMessages: Integer;

    [Test]
    procedure RecordRefOfPreviousRowThroughTableProcedureAndVarEvent()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.Get(1);
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowDuringValidateOfNewUnfilteredRow()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowDuringValidateOfLoadedFilteredRow()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowAfterUnfilteredFindLastAndInit()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowDuringValidateOfNewFilteredRow()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.SetRange(Id, 2);
        if Row.IsEmpty() then
            Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowAfterFindLastAndInit()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowUnderTwoKeyRangesWithoutRead()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfPreviousRowUnderTwoKeyRangesAfterFindLastAndInit()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Marker := 12;
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRefOfCurrentRowUnderTwoKeyRangesWithoutRead()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRefOfCurrentRowUnderTwoKeyRangesAfterFindLastAndInit()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRefOfLocalRowThroughVarEvent()
    var
        Row: Record "Neutral Transfer Row";
        Ref: RecordRef;
        Relay: Codeunit "Neutral Reference Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
    begin
        Initialize();
        Row.Get(1);
        Ref.GetTable(Row);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount);
        if Observed <> 12 then
            Error('Expected the reference to preserve the stored marker.');
    end;

    local procedure Initialize()
    var
        Row: Record "Neutral Transfer Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Marker := 12;
        Row.Insert();
    end;
    [Test]
    procedure FormatIntegerWithExactWidth()
    var
        Sample: Integer;
    begin
        Sample := 321;
        if Format(Sample, 3) <> '321' then
            Error('Expected the full value at matching width.');
    end;

    [Test]
    procedure FormatIntegerWithoutWidth()
    var
        Sample: Integer;
    begin
        Sample := 321;
        if Format(Sample) <> '321' then
            Error('Expected the full value with the default width.');
    end;

    [Test]
    procedure FormatIntegerExactWidthExplicitStandardZero()
    var
        Sample: Integer;
        Actual: Text;
    begin
        Sample := -18;
        Actual := Format(Sample, 3, 0);
        if Actual <> '-18' then
            Error('Unexpected width result [%1].', Actual);
    end;

    [Test]
    procedure FormatIntegerExactWidthTwo()
    var
        Sample: Integer;
        Actual: Text;
    begin
        Sample := 43;
        Actual := Format(Sample, 2);
        if Actual <> '43' then
            Error('Unexpected width result [%1].', Actual);
    end;

    [Test]
    procedure FormatIntegerShorterThanWidthPads()
    var
        Sample: Integer;
        Actual: Text;
    begin
        Sample := 42;
        Actual := Format(Sample, 3);
        if Actual <> ' 42' then
            Error('Unexpected width result [%1].', Actual);
    end;

    [Test]
    procedure FormatIntegerLongerThanWidthTruncates()
    var
        Sample: Integer;
        Actual: Text;
    begin
        Sample := 321;
        Actual := Format(Sample, 2);
        if Actual <> '32' then
            Error('Unexpected width result [%1].', Actual);
    end;

    [Test]
    procedure FormatIntegerExactNegativeWidth()
    var
        Sample: Integer;
        Actual: Text;
    begin
        Sample := 321;
        Actual := Format(Sample, -3);
        if Actual <> '321' then
            Error('Unexpected width result [%1].', Actual);
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure CleanViewDocumentWithPartsAndModalKeepsCommittedWrite()
    var
        Header: Record "Neutral Action Header";
        Host: TestPage "Neutral Action Host";
    begin
        InitializeActionSave(Header, 1);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    procedure CleanViewDocumentWithPartsKeepsCommittedWriteWithoutModal()
    var
        Header: Record "Neutral Action Header";
        Host: TestPage "Neutral Action Host";
    begin
        InitializeActionSave(Header, 2);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithoutModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure DirtyDocumentWithPartsSavesEditBeforeAction()
    var
        Header: Record "Neutral Action Header";
        Host: TestPage "Neutral Action Host";
    begin
        InitializeActionSave(Header, 3);
        Host.OpenEdit();
        Host.GoToRecord(Header);
        Host.Description.SetValue('Pending client edit');
        Host.WriteWithModal.Invoke();
        Header.Get(3);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 2);
        Host.Close();
    end;

    [Test]
    procedure CleanViewDocumentKeepsCommittedWriteAfterRestoringAField()
    var
        Header: Record "Neutral Action Header";
        Host: TestPage "Neutral Action Host";
    begin
        InitializeActionSave(Header, 4);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteAfterRestoringField.Invoke();
        VerifySaved(Header, Host);
    end;

    [ModalPageHandler]
    procedure CloseWorkspace(var Workspace: TestPage "Neutral Action Modal")
    begin
        Workspace.LabelText.AssertEquals('Existing line');
        Workspace.OK().Invoke();
    end;

    local procedure VerifySaved(var Header: Record "Neutral Action Header"; var Host: TestPage "Neutral Action Host")
    begin
        Header.Get(Header.Id);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    local procedure InitializeActionSave(var Header: Record "Neutral Action Header"; Id: Integer)
    var
        Detail: Record "Neutral Action Detail";
    begin
        Header.DeleteAll();
        Detail.DeleteAll();
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Detail.Id := Id;
        Detail.LabelText := 'Existing line';
        Detail.Insert();
        Commit();
    end;

    [Test]
    procedure Issue7882DirectLinkedPartKeepsCommittedWrite()
    var
        Header: Record "Action Header Row";
        Document: TestPage "Action Header Document";
    begin
        SeedOlderDocument(Header, 1);
        Document.OpenView();
        Document.GoToRecord(Header);
        Document.CalculateAndWrite.Invoke();
        Header.Get(1);
        Header.TestField(Description, 'Written by action');
        Document.Description.AssertEquals('Written by action');
        Document.Close();
    end;

    local procedure SeedOlderDocument(var Header: Record "Action Header Row"; Id: Integer)
    var
        Link: Record "Action Link Row";
    begin
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Link.Id := Id;
        Link.Code := 'RELATED';
        Link.Insert();
        Commit();
    end;

    [Test]
    [HandlerFunctions('FilteredCardMessage')]
    procedure Card_Close_AfterLeavingView_ObserveCurrentId()
    var
        Row: Record "Probe Filtered Row" temporary;
        Card: TestPage "Probe Filtered Card";
        CurrentId: Text;
    begin
        // [GIVEN] A trapped temporary Card with only one row in the view.
        InitializeFilteredCard(Row);
        Card.Trap();
        Page.Run(Page::"Probe Filtered Card", Row);

        // [WHEN] The action moves the row out of view and requests a close.
        Card.PostAndClose.Invoke();

        // [THEN] Observe the result of reading the ID on the existing TestPage handle.
        CurrentId := Card.Id.Value;
        if CurrentId <> '' then
            Error('The TestPage ID read after the action returned "%1".', CurrentId);
    end;

    [Test]
    [HandlerFunctions('FilteredCardMessage')]
    procedure Card_Close_AfterLeavingView_ShowsUnavailableRecord()
    var
        Row: Record "Probe Filtered Row" temporary;
        Card: TestPage "Probe Filtered Card";
    begin
        // [GIVEN] A trapped temporary Card with one row in the Posted = false view.
        InitializeFilteredCard(Row);
        Card.Trap();
        Page.Run(Page::"Probe Filtered Card", Row);

        // [WHEN] The action posts the row, moving it out of the view, and requests a close.
        Card.PostAndClose.Invoke();

        // [THEN] The unavailable-record message is delivered exactly once.
        if FilteredUnavailableMessages <> 1 then
            Error('Expected one unavailable-record message, got %1.', FilteredUnavailableMessages);
    end;

    [Test]
    procedure Card_Close_AfterRetainingRow_ShowsNoMessage()
    var
        Row: Record "Probe Filtered Row" temporary;
        Card: TestPage "Probe Closing Card";
    begin
        // [GIVEN] The same trapped Card with a view that still includes the row after posting.
        InitializeFilteredCard(Row);
        Card.Trap();
        Page.Run(Page::"Probe Closing Card", Row);

        // [WHEN] The matching action posts the row and requests a close.
        // [THEN] The call completes with no UI message and no message handler registered.
        Card.PostAndClose.Invoke();
    end;

    [Test]
    [HandlerFunctions('FilteredCardMessage')]
    procedure Card_Action_LeavesViewWithoutExplicitClose_ShowsUnavailableRecord()
    var
        Row: Record "Probe Filtered Row" temporary;
        Card: TestPage "Probe Filtered Card";
    begin
        // [GIVEN] A trapped temporary Card with one row in the Posted = false view.
        InitializeFilteredCard(Row);
        Card.Trap();
        Page.Run(Page::"Probe Filtered Card", Row);

        // [WHEN] The action posts the row without explicitly closing the Card.
        Card.PostRow.Invoke();

        // [THEN] The unavailable-record message is already delivered when the action returns.
        if FilteredUnavailableMessages <> 1 then
            Error('Expected one unavailable-record message, got %1.', FilteredUnavailableMessages);
    end;

    [MessageHandler]
    procedure FilteredCardMessage(MessageText: Text[1024])
    begin
        if StrPos(MessageText, 'The record that you tried to open is not available.') = 0 then
            Error('Unexpected message: %1.', MessageText);
        FilteredUnavailableMessages += 1;
    end;

    local procedure InitializeFilteredCard(var Row: Record "Probe Filtered Row" temporary)
    begin
        Row.DeleteAll();
        Clear(FilteredUnavailableMessages);
        Row.Id := 1;
        Row.RowKind := 7;
        Row.Insert();
    end;
}
