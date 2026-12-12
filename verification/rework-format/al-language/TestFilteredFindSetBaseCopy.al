// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-boolean-method
// Scope: in-scope
// BC versions: 27, 28, 29
// Facts: Repeat each five-row copy history with Base Application installed.
// The checks pin the stored quantities and callback counts, not the internal implementation of subscribers.
// local object: isolates the Base Application precondition from the System-only copy tests.
codeunit 59483 "REC Base Batch Copy Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure BaseFilteredFindSetCopiesRowsWrittenInThisTransaction()
    // CLAIM: With Base Application present the copy saves all five targets and fires both hooks for each.
    var
        CopyTests: Codeunit "REC Filtered Batch Copy Tests";
    begin
        Initialize();
        CopyTests.FilteredFindSetCopiesRowsWrittenInThisTransaction();
    end;

    [Test]
    procedure BaseFilteredFindSetCopiesAnotherTargetBatchAfterFirstSave()
    // CLAIM: With Base Application present the copy saves all five targets and fires both hooks for each.
    var
        CopyTests: Codeunit "REC Filtered Batch Copy Tests";
    begin
        Initialize();
        CopyTests.FilteredFindSetCopiesAnotherTargetBatchAfterFirstSave();
    end;

    [Test]
    procedure BaseFilteredFindSetCopiesWithinSameHeaderKindAfterThirdBatch()
    // CLAIM: With Base Application present the copy saves all five targets and fires both hooks for each.
    var
        CopyTests: Codeunit "REC Filtered Batch Copy Tests";
    begin
        Initialize();
        CopyTests.FilteredFindSetCopiesWithinSameHeaderKindAfterThirdBatch();
    end;

    [Test]
    procedure BaseFilteredFindSetCopiesTwoHeaderPairsInOneTransaction()
    // CLAIM: With Base Application present the copy saves all five targets and fires both hooks for each.
    var
        CopyTests: Codeunit "REC Filtered Batch Copy Tests";
    begin
        Initialize();
        CopyTests.FilteredFindSetCopiesTwoHeaderPairsInOneTransaction();
    end;

    [Test]
    procedure BaseFilteredFindSetCopiesAfterTwoCompletedHeaderPairs()
    // CLAIM: With Base Application present the copy saves all five targets and fires both hooks for each.
    var
        CopyTests: Codeunit "REC Filtered Batch Copy Tests";
    begin
        Initialize();
        CopyTests.FilteredFindSetCopiesAfterTwoCompletedHeaderPairs();
    end;

    local procedure Initialize()
    var
        Row: Record "REC Batch Copy Row";
        Other: Record "REC Batch Copy Other";
        Info: ModuleInfo;
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', Info);
        if Info.Name <> 'Base Application' then
            Error('This fixture requires Base Application.');
    end;
}
