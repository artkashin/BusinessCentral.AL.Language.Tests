// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the table's field trigger and its by-value Rec and xRec arguments are the behavior under test.

table 69853 "REC SetTable Previous Row"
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
        field(6; Token; Code[20])
        {
            trigger OnValidate()
            begin
                VerifyCode(Rec, xRec);
            end;
        }
        field(7; Tag; Code[10])
        {
            trigger OnValidate()
            begin
                VerifyCode(Rec, xRec);
            end;
        }
    }

    keys
    {
        key(PK; Id, "Group Code", "Batch Code") { Clustered = true; }
    }

    procedure VerifyCode(Current: Record "REC SetTable Previous Row"; Previous: Record "REC SetTable Previous Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        Actual: Code[20];
        Id: Integer;
        Marker: Integer;
        Amount: Decimal;
        View: Text;
        Fresh: Record "REC SetTable Previous Row";
    begin
        if Current.Tag <> Previous.Tag then begin
            if (Previous.Tag <> 'OLD') or (Current.Tag <> 'NEW') then
                Error('Expected distinct short codes.');
        end else
            if (Previous.Token <> 'OLD') or (Current.Token <> 'NEW') then
                Error('Expected distinct old and new values.');
        Ref.GetTable(Previous);
        Relay.ReadThroughEvent(Ref, Id, Marker, View, Amount, Actual);
        if (Id <> Previous.Id) or (Actual <> 'OLD') then
            Error('Expected the previous code and key.');
        if View <> Fresh.GetView(false) then
            Error('Expected a fresh view after Code validation.');
    end;

    local procedure VerifyPrevious(Current: Record "REC SetTable Previous Row"; Previous: Record "REC SetTable Previous Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        ObservedToken: Code[20];
        Fresh: Record "REC SetTable Previous Row";
    begin
        if Current.Marker = Previous.Marker then
            Error('Expected validation to change the value.');
        if Previous.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value previous row must have a fresh view.');
        Ref.GetTable(Previous);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount, ObservedToken);
        if (ObservedId <> Previous.Id) or (Observed <> Previous.Marker) then
            Error('Expected the transferred record to preserve the previous field values.');
        if ObservedView <> Previous.GetView(false) then
            Error('Expected the transferred record to preserve its view. Actual %1, expected %2.', ObservedView, Previous.GetView(false));
    end;

    local procedure VerifyCurrent(Current: Record "REC SetTable Previous Row"; Previous: Record "REC SetTable Previous Row")
    var
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        ObservedMarker: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        ObservedToken: Code[20];
        Fresh: Record "REC SetTable Previous Row";
    begin
        if Current.Amount = Previous.Amount then
            Error('Expected validation to change the value.');
        if Current.GetView(false) <> Fresh.GetView(false) then
            Error('A by-value current row must have a fresh view.');
        Ref.GetTable(Current);
        Relay.ReadThroughEvent(Ref, ObservedId, ObservedMarker, ObservedView, ObservedAmount, ObservedToken);
        if (ObservedId <> Current.Id) or (ObservedAmount <> Current.Amount) then
            Error('Expected SetTable to preserve the validated amount and current key.');
        if ObservedView <> Fresh.GetView(false) then
            Error('Expected SetTable to preserve the current copy''s fresh view.');
    end;
}

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the subscriber must call SetTable with the same typed Record to observe the copy.

codeunit 69856 "REC SetTable Reader"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"REC SetTable Relay", 'OnReadReference', '', false, false)]
    local procedure ReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    var
        CopyRow: Record "REC SetTable Previous Row";
    begin
        Ref.SetTable(CopyRow);
        ObservedId := CopyRow.Id;
        Observed := CopyRow.Marker;
        ObservedAmount := CopyRow.Amount;
        if CopyRow.Tag <> '' then
            ObservedToken := CopyRow.Tag
        else
            ObservedToken := CopyRow.Token;
        ObservedView := CopyRow.GetView(false);
    end;
}

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// local object: the publisher carries a var RecordRef from the table procedure to the subscriber.

codeunit 69854 "REC SetTable Relay"
{
    procedure ReadThroughEvent(Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    begin
        OnReadReference(Ref, ObservedId, Observed, ObservedView, ObservedAmount, ObservedToken);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnReadReference(var Ref: RecordRef; var ObservedId: Integer; var Observed: Integer; var ObservedView: Text; var ObservedAmount: Decimal; var ObservedToken: Code[20])
    begin
    end;
}

codeunit 72213 "LT P92 SetTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordRef_SetTable_LoadedXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view for a row loaded by Get without filters.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Get(1);
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_NewXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a new unfiltered row.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredLoadedXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a row loaded under a range.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_UnfilteredXRecAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view after an unfiltered FindLast followed by Init.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredNewXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a new row under a range.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Id, 2);
        if Row.IsEmpty() then
            Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredXRecAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view after a filtered FindLast followed by Init.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecTwoCodeRanges_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and fresh view for an initialized row under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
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
    procedure RecordRef_SetTable_XRecTwoCodeRangesAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and fresh view after FindLast and Init under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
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
    procedure RecordRef_SetTable_RecTwoCodeRanges_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps the validated Decimal value and fresh view for an initialized row under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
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
    procedure RecordRef_SetTable_RecTwoCodeRangesAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps the validated Decimal value and fresh view after FindLast and Init under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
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
    procedure RecordRef_SetTable_LocalRowEvent_KeepsMarker()
    // CLAIM: SetTable returns the stored marker via the same subscriber for an unfiltered local record.
    var
        Row: Record "REC SetTable Previous Row";
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        ObservedToken: Code[20];
    begin
        Initialize();
        Row.Get(1);
        Ref.GetTable(Row);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount, ObservedToken);
        if Observed <> 12 then
            Error('Expected the reference to preserve the stored marker.');
    end;

    [Test]
    procedure RecordRef_SetTable_RecOneCodeRange_KeepsFieldsAndFreshView()
    // CLAIM: A single Code range leaves the validated Decimal value and fresh view on the current copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecGroupTwo_KeepsFieldsAndFreshView()
    // CLAIM: A group-two range leaves the previous fields and fresh view on the copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecOpenEndedFilter_KeepsFieldsAndFreshView()
    // CLAIM: An open-ended filter leaves the previous fields and fresh view on the copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetFilter(Marker, '>=%1', 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateTwoRanges_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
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
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateTwoRangesAfterFindLast_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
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
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateOneRange_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateTwoRanges_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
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
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateTwoRangesAfterFindLast_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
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
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateOneRange_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_SuccessiveCodeValidations_KeepsXRecAndView()
    // CLAIM: Two successive validations each transfer their own previous code and a default view.
    var
        Row: Record "REC SetTable Previous Row";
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
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    local procedure Initialize()
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Marker := 12;
        Row.Insert();
    end;
}
