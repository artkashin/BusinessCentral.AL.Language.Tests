// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-boolean-method
// Scope: in-scope
// BC versions: 27, 28, 29
// Local follow-up to the filtered batch copy probe. All new expectations need native verification.
// The tests isolate writes to a different table, with a committed-source control and a post-read control.
// local object: The four-field clustered key lets the scan select a source group while the copied row keeps its slot.
table 59480 "REC Batch Copy Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Kind; Integer) { }
        field(2; Scope; Integer) { }
        field(3; Bucket; Code[20]) { }
        field(4; Slot; Code[10]) { }
        field(5; Qty; Integer) { }
    }

    keys
    {
        key(PK; Kind, Scope, Bucket, Slot) { Clustered = true; }
    }
}

// local object: one unrelated table supplies the write outside the scanned table.
table 59484 "REC Batch Copy Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: This second unrelated table separates two concurrent write histories.
table 59483 "REC Batch Copy Aux"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: This observer enables and counts the Insert and Modify callbacks on the fixture table.
codeunit 59481 "REC Batch Copy Hook Observer"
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
        if TableId <> Database::"REC Batch Copy Row" then
            exit;
        OnDatabaseInsert := true;
        OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure ObserveInsert(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"REC Batch Copy Row" then
            Inserts += 1;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure ObserveModify(RecRef: RecordRef)
    begin
        if RecRef.Number = Database::"REC Batch Copy Row" then
            Modifies += 1;
    end;
}

// local object: This test codeunit owns the committed seed and the separate write histories.
codeunit 59482 "REC Filtered Batch Copy Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure BulkTypedFirstTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        ClearSide(10, true);
        WriteSourceRows(true);
        SideBulk(false);
        WriteTargetRows(true);
        SidePairs(40);
        Observer.Reset();
        CopyRows();
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkTypedSecondTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        ClearSide(10, true);
        WriteSourceRows(true);
        SideBulk(false);
        WriteTargetRows(true);
        SidePairs(40);
        CopyRows();
        SidePairs(50);
        ClearSide(50, true);
        WriteBatch(3, 7, 'SECOND', 300);
        SidePairs(60);
        Observer.Reset();
        CopyBetween(1, 4, 'SOURCE', 3, 7, 'SECOND');
        AssertCopied();
        AssertBatch(3, 7, 'SECOND');
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkTypedPlainFirstTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        ClearSide(10, true);
        WriteSourceRows(true);
        SideBulk(true);
        WriteTargetRows(true);
        SidePairs(40);
        Observer.Reset();
        CopyRows();
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkRefFirstTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        SideReference(10, true);
        ClearSide(10, false);
        WriteSourceRows(true);
        SideBulk(true);
        WriteTargetRows(true);
        SidePairs(40);
        Observer.Reset();
        CopyRows();
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkRefSecondTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        SideReference(10, true);
        ClearSide(10, false);
        WriteSourceRows(true);
        SideBulk(true);
        WriteTargetRows(true);
        SidePairs(40);
        CopyRows();
        SidePairs(50);
        ClearSide(50, true);
        WriteBatch(3, 7, 'SECOND', 300);
        SidePairs(60);
        Observer.Reset();
        CopyBetween(1, 4, 'SOURCE', 3, 7, 'SECOND');
        AssertCopied();
        AssertBatch(3, 7, 'SECOND');
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkRefDeleteFirstTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        SideReference(10, true);
        ClearSide(10, true);
        WriteSourceRows(true);
        SideBulk(true);
        WriteTargetRows(true);
        SidePairs(40);
        Observer.Reset();
        CopyRows();
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure BulkBothRefModesFirstTarget()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        SidePairs(10);
        SideReference(10, true);
        SideReference(11, false);
        ClearSide(10, true);
        WriteSourceRows(true);
        SideBulk(true);
        WriteTargetRows(true);
        SidePairs(40);
        Observer.Reset();
        CopyRows();
        AssertCopied();
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure SideBoundaryThirdBatch()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        // [GIVEN] Another batch was created before two batches whose first two key fields match.
        SidePair(1, false);
        WriteBatch(4, 0, 'OTHER', 400);
        SidePairs(10);
        SideReference(10, true);
        WriteBatch(1, 4, 'SOURCE', 100);
        SidePairs(20);
        SideReference(20, true);
        WriteBatch(1, 4, 'DEST', 200);
        SidePair(30, true);
        Observer.Reset();

        // [WHEN] The scan copies each row to the existing batch under the other header.
        CopyBetween(1, 4, 'SOURCE', 1, 4, 'DEST');

        // [THEN] The destination holds the source quantities and both hooks ran for every row.
        AssertBatch(1, 4, 'DEST');
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure SideBoundaryTwoPairs()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        // [GIVEN] A first source and target were created and copied in this transaction.
        SidePair(1, false);
        WriteBatch(4, 0, 'OTHER', 400);
        SidePairs(10);
        SideReference(10, true);
        WriteBatch(1, 4, 'SOURCE', 100);
        SidePairs(20);
        SideReference(20, true);
        WriteBatch(1, 4, 'DEST', 200);
        SidePair(30, true);
        CopyBetween(1, 4, 'SOURCE', 1, 4, 'DEST');

        // [WHEN] A separate set of three header groups is created and its source is copied.
        SidePairs(40);
        WriteBatch(5, 0, 'UNRELATED', 500);
        SidePairs(50);
        SideReference(50, true);
        ClearSide(50, true);
        WriteBatch(2, 8, 'ANOTHER', 300);
        SidePairs(60);
        SideReference(60, true);
        WriteBatch(2, 8, 'FINAL', 600);
        AddSide(70, false);
        SidePair(71, true);
        Observer.Reset();
        CopyBetween(2, 8, 'ANOTHER', 2, 8, 'FINAL');

        // [THEN] Each new target has the source quantity and each duplicate fired both hooks.
        AssertBatch(1, 4, 'DEST');
        AssertPair(2, 8, 'ANOTHER', 2, 8, 'FINAL', 300);
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure SideBoundaryThreePairs()
    var
        Observer: Codeunit "REC Batch Copy Hook Observer";
    begin
        Initialize();
        RequireBaseApplication();
        // [GIVEN] Two distinct header pairs were copied in the open transaction.
        SidePair(1, false);
        WriteBatch(4, 0, 'OTHER', 400);
        SidePairs(10);
        SideReference(10, true);
        WriteBatch(1, 4, 'SOURCE', 100);
        SidePairs(20);
        SideReference(20, true);
        WriteBatch(1, 4, 'DEST', 200);
        SidePair(30, true);
        CopyBetween(1, 4, 'SOURCE', 1, 4, 'DEST');
        SidePairs(40);
        WriteBatch(5, 0, 'UNRELATED', 500);
        SidePairs(50);
        SideReference(50, true);
        ClearSide(50, true);
        WriteBatch(2, 8, 'ANOTHER', 300);
        SidePairs(60);
        SideReference(60, true);
        WriteBatch(2, 8, 'FINAL', 600);
        AddSide(70, false);
        SidePair(71, true);
        CopyBetween(2, 8, 'ANOTHER', 2, 8, 'FINAL');

        // [WHEN] A third pair is seeded directly and then copied in the same transaction.
        SidePairs(80);
        ClearSide(80, true);
        WriteBatch(3, 10, 'THIRD', 700);
        SidePairs(90);
        SideReference(90, true);
        WriteBatch(3, 10, 'THIRD DEST', 800);
        AddSide(100, false);
        SidePair(101, true);
        Observer.Reset();
        CopyBetween(3, 10, 'THIRD', 3, 10, 'THIRD DEST');

        // [THEN] Each pair kept its source, and the third duplicate copy saved all five targets.
        AssertBatch(1, 4, 'DEST');
        AssertPair(2, 8, 'ANOTHER', 2, 8, 'FINAL', 300);
        AssertPair(3, 10, 'THIRD', 3, 10, 'THIRD DEST', 700);
        Observer.AssertCounts(5, 5);
    end;

    [Test]
    procedure TwoOtherTablesMidScan()
    var
        Source: Record "REC Batch Copy Row";
    begin
        Initialize();
        RequireBaseApplication();
        WriteSourceRows(true);
        WriteTargetRows(true);
        SelectFirstSource(Source);
        SidePairs(200);
        SaveSlot(Source, '1', 101);
    end;

    [Test]
    procedure TwoOtherTablesAfterCommit()
    var
        Target: Record "REC Batch Copy Row";
    begin
        Initialize();
        RequireBaseApplication();
        SeedSources();
        SeedTargets();
        Commit();
        SidePairs(210);
        asserterror CopyRows();
        if GetLastErrorCode() <> 'DB:RecordChanged' then
            Error('Expected DB:RecordChanged, observed %1.', GetLastErrorCode());
        Target.Get(2, 7, 'TARGET', '1');
        Target.TestField(Qty, 201);
    end;

    local procedure RequireBaseApplication()
    var
        Info: ModuleInfo;
    begin
        NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', Info);
        if Info.Name <> 'Base Application' then
            Error('This fixture requires Base Application.');
    end;



    local procedure AddSide(Id: Integer; Triggered: Boolean)
    var
        Other: Record "REC Batch Copy Other";
    begin
        Other.Id := Id;
        Other.Insert(Triggered);
    end;

    local procedure SidePair(Id: Integer; Triggered: Boolean)
    var
        Other: Record "REC Batch Copy Other";
    begin
        AddSide(Id, Triggered);
        Other.Get(Id);
        Other.Qty := 3;
        Other.Modify(Triggered);
    end;

    local procedure SidePairs(Id: Integer)
    var
        Aux: Record "REC Batch Copy Aux";
    begin
        SidePair(Id, false);
        SidePair(Id + 1, true);
        Aux.Id := Id;
        Aux.Insert(false);
        Aux.Qty := 7;
        Aux.Modify(true);
    end;

    local procedure SideReference(Id: Integer; Triggered: Boolean)
    var
        Other: Record "REC Batch Copy Other";
        Ref: RecordRef;
    begin
        Other.Get(Id);
        Other.Qty += 1;
        Ref.GetTable(Other);
        Ref.Modify(Triggered);
        Ref.Close();
        Other.Get(Id);
        Other.TestField(Qty, 4);
    end;

    local procedure ClearSide(Id: Integer; DeleteOne: Boolean)
    var
        Other: Record "REC Batch Copy Other";
    begin
        if DeleteOne then begin
            Other.Get(Id + 1);
            Other.Delete(false);
            Other.SetRange(Id, Id);
        end else
            Other.SetRange(Id, Id + 9);
        Other.DeleteAll(false);
    end;

    local procedure SideBulk(IncludePlainInsert: Boolean)
    var
        Other: Record "REC Batch Copy Other";
    begin
        SidePair(30, true);
        AddSide(31, true);
        if IncludePlainInsert then
            AddSide(32, false);
        Other.Get(31);
        Other.Qty := 1;
        Other.Modify(false);
        Other.SetRange(Id, 30, 32);
        Other.ModifyAll(Qty, 9, true);
        Other.FindFirst();
        Other.TestField(Qty, 9);
        Other.Delete(true);
        Other.DeleteAll(true);
        if not Other.IsEmpty() then
            Error('Rows survived the side delete.');
    end;

    local procedure SelectFirstSource(var Source: Record "REC Batch Copy Row")
    begin
        Source.SetRange(Kind, 1);
        Source.SetRange(Scope, 4);
        Source.SetRange(Bucket, 'SOURCE');
        Source.FindSet();
        Source.TestField(Slot, '1');
    end;

    local procedure SaveSlot(var Source: Record "REC Batch Copy Row"; Slot: Code[10]; Expected: Integer)
    var
        Target: Record "REC Batch Copy Row";
    begin
        Target := Source;
        Target.Kind := 2;
        Target.Scope := 7;
        Target.Bucket := 'TARGET';
        Target.Slot := Slot;
        if Target.Insert(false) then
            Error('Expected a duplicate key.');
        Target.Modify(false);
        Target.Get(2, 7, 'TARGET', Slot);
        Target.TestField(Qty, Expected);
    end;

    local procedure AssertRecordChanged()
    begin
        if GetLastErrorCode() <> 'DB:RecordChanged' then
            Error('Expected DB:RecordChanged, observed %1.', GetLastErrorCode());
        if GetLastErrorText() <> 'Sorry, we just updated this page. Reopen it, and try again.' then
            Error('Unexpected stale-record error text: %1', GetLastErrorText());
    end;

    local procedure Initialize()
    var
        Aux: Record "REC Batch Copy Aux";
        Other: Record "REC Batch Copy Other";
        Row: Record "REC Batch Copy Row";
    begin
        Aux.DeleteAll();
        Row.DeleteAll();
        Other.DeleteAll();
        Commit();
    end;

    local procedure SeedSources()
    var
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do
            InsertRow(1, 4, 'SOURCE', SlotNo, 100 + SlotNo);
    end;

    local procedure SeedTargets()
    var
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do
            InsertRow(2, 7, 'TARGET', SlotNo, 200 + SlotNo);
    end;

    local procedure WriteSourceRows(RunTrigger: Boolean)
    begin
        WriteSources(5, RunTrigger);
    end;

    local procedure WriteSources(LastSlot: Integer; RunTrigger: Boolean)
    var
        Row: Record "REC Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := 1 to LastSlot do begin
            InsertRow(1, 4, 'SOURCE', SlotNo, 0);
            Row.Get(1, 4, 'SOURCE', Format(SlotNo));
            Row.Qty := 50 + SlotNo;
            Row.Modify(RunTrigger);
        end;
        AddSide(25, true);
        for SlotNo := 1 to LastSlot do begin
            Row.Get(1, 4, 'SOURCE', Format(SlotNo));
            Row.Qty := 100 + SlotNo;
            Row.Modify(RunTrigger);
        end;
    end;

    local procedure WriteTargetRows(RunTrigger: Boolean)
    begin
        WriteTargets(1, RunTrigger);
    end;

    local procedure WriteTargets(FirstSlot: Integer; RunTrigger: Boolean)
    var
        Row: Record "REC Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := FirstSlot to FirstSlot + 4 do begin
            InsertRow(2, 7, 'TARGET', SlotNo, 0);
            Row.Get(2, 7, 'TARGET', Format(SlotNo));
            Row.Qty := 200 + SlotNo;
            Row.Modify(RunTrigger);
        end;
    end;

    local procedure SeedWrites()
    var
        Row: Record "REC Batch Copy Row";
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

    local procedure InsertAndModify(var Row: Record "REC Batch Copy Row"; SlotNo: Integer)
    begin
        InsertRow(3, 0, 'OTHER', SlotNo, SlotNo);
        Row.Get(3, 0, 'OTHER', Format(SlotNo));
        Row.Qty := SlotNo + 30;
        Row.Modify(false);
    end;

    local procedure InsertRow(Kind: Integer; Scope: Integer; Bucket: Code[20]; SlotNo: Integer; Qty: Integer)
    var
        Row: Record "REC Batch Copy Row";
    begin
        Row.Kind := Kind;
        Row.Scope := Scope;
        Row.Bucket := Bucket;
        Row.Slot := CopyStr(Format(SlotNo), 1, MaxStrLen(Row.Slot));
        Row.Qty := Qty;
        Row.Insert(false);
    end;

    local procedure WriteBatch(Kind: Integer; Scope: Integer; Bucket: Code[20]; QtyBase: Integer)
    var
        Row: Record "REC Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do begin
            InsertRow(Kind, Scope, Bucket, SlotNo, 0);
            Row.Get(Kind, Scope, Bucket, Format(SlotNo));
            Row.Qty := QtyBase + SlotNo;
            Row.Modify(true);
        end;
    end;

    local procedure CopyRows()
    begin
        CopyBetween(1, 4, 'SOURCE', 2, 7, 'TARGET');
    end;

    local procedure CopyBetween(SourceKind: Integer; SourceScope: Integer; SourceBucket: Code[20]; TargetKind: Integer; TargetScope: Integer; TargetBucket: Code[20])
    var
        Source: Record "REC Batch Copy Row";
        Target: Record "REC Batch Copy Row";
    begin
        Source.SetRange(Kind, SourceKind);
        Source.SetRange(Scope, SourceScope);
        Source.SetRange(Bucket, SourceBucket);
        if Source.FindSet() then
            repeat
                Target := Source;
                Target.Kind := TargetKind;
                Target.Scope := TargetScope;
                Target.Bucket := TargetBucket;
                if not Target.Insert(false) then
                    Target.Modify(false)
                else
                    Error('Expected each target to already exist.');
            until Source.Next() = 0;
    end;

    local procedure AssertCopied()
    begin
        AssertBatch(2, 7, 'TARGET');
    end;

    local procedure AssertBatch(Kind: Integer; Scope: Integer; Bucket: Code[20])
    begin
        AssertPair(1, 4, 'SOURCE', Kind, Scope, Bucket, 100);
    end;

    local procedure AssertPair(SourceKind: Integer; SourceScope: Integer; SourceBucket: Code[20]; TargetKind: Integer; TargetScope: Integer; TargetBucket: Code[20]; QtyBase: Integer)
    var
        Source: Record "REC Batch Copy Row";
        Target: Record "REC Batch Copy Row";
        SlotNo: Integer;
    begin
        for SlotNo := 1 to 5 do begin
            Source.Get(SourceKind, SourceScope, SourceBucket, Format(SlotNo));
            Target.Get(TargetKind, TargetScope, TargetBucket, Format(SlotNo));
            Source.TestField(Qty, QtyBase + SlotNo);
            Target.TestField(Qty, QtyBase + SlotNo);
        end;
    end;
}
