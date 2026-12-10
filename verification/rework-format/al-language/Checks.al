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
        Fresh: Record "Neutral Transfer Row";
    begin
        if Current.Marker = Previous.Marker then
            exit;
        if Previous.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value previous row must have a fresh view.');
        Ref.GetTable(Previous);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView);
        if (ObservedId <> Previous.Id) or (Observed <> Previous.Marker) then
            Error('Expected the transferred record to preserve the previous field values.');
        if ObservedView <> Previous.GetView(false) then
            Error('Expected the transferred record to preserve its view. Actual %1, expected %2.', ObservedView, Previous.GetView(false));
    end;
}

codeunit 55191 "Neutral Reference Relay"
{
    procedure ReadThroughEvent(Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text)
    begin
        OnReadReference(Ref, ObservedId, Observed, ObservedView);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text)
    begin
    end;
}

codeunit 55192 "Neutral Reference Reader"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Neutral Reference Relay", 'OnReadReference', '', false, false)]
    local procedure ReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text)
    var
        CopyRow: Record "Neutral Transfer Row";
    begin
        Ref.SetTable(CopyRow);
        ObservedId := CopyRow.Id;
        Observed := CopyRow.Marker;
        ObservedView := CopyRow.GetView(false);
    end;
}

codeunit 55193 "Neutral Runtime Probe Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
    procedure RecordRefOfLocalRowThroughVarEvent()
    var
        Row: Record "Neutral Transfer Row";
        Ref: RecordRef;
        Relay: Codeunit "Neutral Reference Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
    begin
        Initialize();
        Row.Get(1);
        Ref.GetTable(Row);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView);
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
}
