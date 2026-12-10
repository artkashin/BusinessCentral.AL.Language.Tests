// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-boolean-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: the primary-key prefix and database hooks are the behavior under test.
table 59480 "Batch Copy Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Integer) { }
        field(2; Scope; Integer) { }
        field(3; Bucket; Code[20]) { }
        field(4; Slot; Code[20]) { }
        field(5; Qty; Integer) { }
    }

    keys
    {
        key(PK; Kind, Scope, Bucket, Slot) { Clustered = true; }
    }
}

codeunit 59481 "Batch Copy Hook Observer"
{
    SingleInstance = true;

    var
        Inserts: Integer;
        Modifies: Integer;

    internal procedure Reset()
    begin
        Inserts := 0;
        Modifies := 0;
    end;

    internal procedure AssertCounts(ExpectedInserts: Integer; ExpectedModifies: Integer)
    begin
        if Inserts <> ExpectedInserts then
            Error('Expected %1 insert callbacks, observed %2.', ExpectedInserts, Inserts);
        if Modifies <> ExpectedModifies then
            Error('Expected %1 modify callbacks, observed %2.', ExpectedModifies, Modifies);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Enable(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId <> Database::"Batch Copy Row" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure ObserveInsert(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"Batch Copy Row" then
            Inserts += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure ObserveModify(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"Batch Copy Row" then
            Modifies += 1;
    end;
}

codeunit 59482 "REC Filtered Batch Copy Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FilteredFindSetCopiesFirstAndSuccessiveRows()
    var
        Observer: Codeunit "Batch Copy Hook Observer";
    begin
        Initialize();
        // [GIVEN] Five committed source and target pairs and 25 direct writes to the same table.
        SeedWrites();
        Observer.Reset();

        // [WHEN] A filtered FindSet assigns each row to a duplicate target with the same final key field.
        CopyRows();

        // [THEN] Each pair kept its source, saved its target and invoked both hooks once.
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure FilteredFindSetBeforeSameTableWriteRaises()
    var
        Target: Record "Batch Copy Row";
    begin
        Initialize();
        // [GIVEN] The same committed pairs before the session has written to their table.

        // [WHEN] A duplicate target is modified using the assigned source version.
        asserterror CopyRows();

        // [THEN] BC preserves the target and reports a stale buffer.
        if GetLastErrorCode() <> 'DB:RecordChanged' then
            Error('Expected DB:RecordChanged, observed %1.', GetLastErrorCode());
        Target.Get(2, 7, 'TARGET', '1');
        Target.TestField(Qty, 201);
    end;

    local procedure Initialize()
    var
        Row: Record "Batch Copy Row";
        SlotNo: Integer;
    begin
        Row.DeleteAll();
        for SlotNo := 1 to 5 do
            InsertRow(1, 4, 'SOURCE', SlotNo, 100 + SlotNo);
        for SlotNo := 1 to 5 do
            InsertRow(2, 7, 'TARGET', SlotNo, 200 + SlotNo);
        Commit();
    end;

    local procedure SeedWrites()
    var
        Row: Record "Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do
            InsertAndModify(Row, SlotNo);
        for SlotNo := 1 to 5 do begin
            Row.Get(3, 0, 'OTHER', Format(SlotNo));
            Row.Qty := SlotNo + 40;
            Row.Modify(false);
        end;
        for SlotNo := 6 to 10 do
            InsertAndModify(Row, SlotNo);
    end;

    local procedure InsertAndModify(var Row: Record "Batch Copy Row"; SlotNo: Integer)
    begin
        InsertRow(3, 0, 'OTHER', SlotNo, SlotNo);
        Row.Get(3, 0, 'OTHER', Format(SlotNo));
        Row.Qty := SlotNo + 30;
        Row.Modify(false);
    end;

    local procedure InsertRow(Kind: Integer; Scope: Integer; Bucket: Code[20]; SlotNo: Integer; Qty: Integer)
    var
        Row: Record "Batch Copy Row";
    begin
        Row.Kind := Kind;
        Row.Scope := Scope;
        Row.Bucket := Bucket;
        Row.Slot := CopyStr(Format(SlotNo), 1, MaxStrLen(Row.Slot));
        Row.Qty := Qty;
        Row.Insert(false);
    end;

    local procedure CopyRows()
    var
        Source: Record "Batch Copy Row";
        Target: Record "Batch Copy Row";
    begin
        Source.SetRange(Kind, 1);
        Source.SetRange(Scope, 4);
        Source.SetRange(Bucket, 'SOURCE');
        if Source.FindSet() then
            repeat
                Target := Source;
                Target.Kind := 2;
                Target.Scope := 7;
                Target.Bucket := 'TARGET';
                if not Target.Insert(false) then
                    Target.Modify(false)
                else
                    Error('Expected each target to already exist.');
            until Source.Next() = 0;
    end;

    local procedure AssertCopied()
    var
        Source: Record "Batch Copy Row";
        Target: Record "Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do begin
            Source.Get(1, 4, 'SOURCE', Format(SlotNo));
            Target.Get(2, 7, 'TARGET', Format(SlotNo));
            Source.TestField(Qty, 100 + SlotNo);
            Target.TestField(Qty, 100 + SlotNo);
        end;
    end;
}
