// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the committing worker stores a header and writes the linked value its extension FlowField reads.

table 69910 "PAG Doc Action Header"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Description; Text[50]) { }
        field(3; Saves; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    begin
        Saves += 1;
    end;
}

tableextension 69911 "PAG Doc Action Link Ext" extends "PAG Doc Action Header"
{
    fields
    {
        field(4; "Related Code"; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("PAG Doc Action Detail"."Related Code" where(Id = field(Id)));
        }
    }
}

table 69912 "PAG Doc Action Detail"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Related Code"; Code[20]) { }
        field(3; LabelText; Text[30]) { }
        field(4; SequenceNo; Integer) { }
        field(5; LinkText; Text[50]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the host owns the linked list part and read-only fact boxes, and opens a separate modal Document.

page 69847 "PAG Doc Action Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

page 69848 "PAG Doc Action Facts"
{
    PageType = CardPart;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(LabelText; Rec.LabelText) { }
        }
    }
}

page 69849 "PAG Doc Action Host"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra1; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra2; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra3; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra4; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra5; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra6; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra7; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Extra8; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra9; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
            part(Extra10; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                Visible = false;
            }
        }
    }
}

page 69850 "PAG Doc Action Modal"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: a page extension action calculates the host field and a worker commits the change through a separate record.

codeunit 69917 "PAG Doc Action Worker"
{
    procedure ChangeDocument(var Host: Record "PAG Doc Action Header"; ShowModal: Boolean)
    var
        Writer: Record "PAG Doc Action Header";
        Detail: Record "PAG Doc Action Detail";
        Workspace: Page "PAG Doc Action Modal";
    begin
        Detail.Get(Host.Id);
        Detail."Related Code" := 'LINKED';
        Detail.Modify();
        Host.CalcFields("Related Code");
        Host.TestField("Related Code", 'LINKED');
        Commit();

        if ShowModal then begin
            Detail.SetRange(Id, Host.Id);
            Workspace.SetTableView(Detail);
            Workspace.RunModal();
        end;

        Writer.Get(Host.Id);
        Writer.Description := 'Stored by action';
        Writer.Modify(true);
        Commit();
    end;
}

pageextension 69918 "PAG Doc Action Host Ext" extends "PAG Doc Action Host"
{
    actions
    {
        addlast(Processing)
        {
            action(WriteWithModal)
            {
                Caption = 'Write with modal';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Rec.Description := Rec.Description;
                    Worker.ChangeDocument(Rec, true);
                end;
            }
            action(WriteAfterRestoringField)
            {
                Caption = 'Write after restoring a field';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                    PreviousDescription: Text[50];
                begin
                    PreviousDescription := Rec.Description;
                    Rec.Description := 'Temporary action value';
                    Rec.Description := PreviousDescription;
                    Worker.ChangeDocument(Rec, false);
                end;
            }
            action(WriteWithoutModal)
            {
                Caption = 'Write without modal';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: the ListPart reads the same header the action commits.
page 69000 "PAG Doc Header Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Description; Rec.Description) { }
            }
        }
    }
}

// local object: the One Fact Document fixes the part layout and link at compile time.
page 69001 "PAG Doc One Fact"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
            action(RestoreCounter)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                    Previous: Integer;
                begin
                    Previous := Rec.Saves;
                    Rec.Saves := 42;
                    Rec.Saves := Previous;
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Two Lists Document fixes the part layout and link at compile time.
page 69002 "PAG Doc Two Lists"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
            part(SecondLines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Other Link Document fixes the part layout and link at compile time.
page 69003 "PAG Doc Other Link"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Saves);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the Header Link Document fixes the part layout and link at compile time.
page 69004 "PAG Doc Header Link"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Header Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
        area(FactBoxes)
        {
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// local object: the List Only Document fixes the part layout and link at compile time.
page 69005 "PAG Doc List Only"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Id; Rec.Id) { }
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// Fixtures used: local behavior-defining objects
// BC versions: 27.5+
// Committed header writes survive a clean Document refresh with or without a modal, including restored assignments.
// The edited host saves first. Layout cases vary list count, source, link matches and adjacent CardParts.

// local object: the unlinked list in the mixed layout has an empty source view.
page 69006 "PAG Doc Empty Lines"
{
    PageType = ListPart;
    SourceTable = "PAG Doc Action Detail";
    SourceTableView = where(Id = const(-1));
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LabelText; Rec.LabelText) { }
            }
        }
    }
}

// local object: four content lists and eight FactBoxes exercise mixed link kinds and hidden parts together.
page 69007 "PAG Doc Mixed Parts"
{
    PageType = Document;
    SourceTable = "PAG Doc Action Header";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(Main)
            {
                field(Description; Rec.Description) { }
            }
            part(Lines; "PAG Doc Action Lines")
            {
                SubPageLink = Id = field(Id);
            }
            part(Pair; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = field(Saves), Id = field(Id);
            }
            part(Restricted; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = field(Saves), Id = field(Id), LabelText = const('Absent');
            }
            part(Unlinked; "PAG Doc Empty Lines") { }
        }
        area(FactBoxes)
        {
            part(Sorted; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
                SubPageView = sorting(Id);
            }
            part(Filtered; "PAG Doc Action Facts")
            {
                SubPageLink = LabelText = const('Absent'), Id = field(Id), SequenceNo = field(Saves);
            }
            part(Details; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id);
            }
            part(Triple; "PAG Doc Action Facts")
            {
                SubPageLink = Id = field(Id), SequenceNo = field(Saves), LinkText = field(Description);
            }
            part(RestrictedLines; "PAG Doc Action Lines")
            {
                SubPageLink = SequenceNo = const(2), Id = field(Id), LabelText = const('Absent');
            }
            part(HiddenDetails; "PAG Doc Action Facts")
            {
                Visible = ShowAdditional;
                SubPageLink = Id = field(Id);
            }
            part(HiddenLines; "PAG Doc Empty Lines") { Visible = ShowAdditional; }
            part(OtherHiddenLines; "PAG Doc Empty Lines") { Visible = ShowAdditional; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(WriteHeader)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Rec.Description := Rec.Description;
                    Worker.ChangeDocument(Rec, true);
                end;
            }
        }
    }

    var
        ShowAdditional: Boolean;
}

codeunit 51723 "PAG DocumentFlowField Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        PartDetail: Record "PAG Doc Action Detail";
        PartHeader: Record "PAG Doc Action Header";
    begin
        PartDetail.DeleteAll();
        PartHeader.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure CleanViewDocumentWithPartsAndModalKeepsCommittedWrite()
    // CLAIM: A view-mode Document with linked parts retains the committed header write and refreshes the header after a modal action.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 1);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    procedure CleanViewDocumentWithPartsKeepsCommittedWriteWithoutModal()
    // CLAIM: The same separate-buffer commit and header refresh also work without a modal page.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 2);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteWithoutModal.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure DirtyDocumentWithPartsSavesEditBeforeAction()
    // CLAIM: An edited Document saves the client edit before the action writes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 3);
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
    // CLAIM: An action that restores an assigned stored field to its old value leaves the independent commit intact.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Action Host";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 4);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteAfterRestoringField.Invoke();
        VerifySaved(Header, Host);
    end;

    [Test]
    procedure DocumentOneCardPartKeepsCommittedWrite()
    // CLAIM: The One Fact Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc One Fact";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 11);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(11);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentTwoListPartsKeepsCommittedWrite()
    // CLAIM: The Two Lists Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Two Lists";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 12);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(12);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.SecondLines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentNonKeyLinkKeepsCommittedWrite()
    // CLAIM: The Other Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Other Link";
        Other: Record "PAG Doc Action Detail";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 13);
        Other.Id := 0;
        Other.LabelText := 'Other line';
        Other.Insert();
        Commit();
        Clear(Other);
        Other.Id := 1;
        Other.LabelText := 'Updated link';
        Other.Insert();
        Commit();
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(13);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Updated link');
        Host.Close();
    end;

    [Test]
    procedure DocumentSameTableListKeepsCommittedWrite()
    // CLAIM: The Header Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Header Link";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 14);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(14);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.Description.AssertEquals('Stored by action');
        Host.Close();
    end;

    [Test]
    procedure DocumentNoCardPartsKeepsCommittedWrite()
    // CLAIM: The List Only Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc List Only";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 15);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(15);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    procedure DocumentEmptyListKeepsCommittedWrite()
    // CLAIM: The Other Link Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Other Link";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 16);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(16);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        if Host.Lines.First() then
            Error('Expected no linked detail.');
        Host.Close();
    end;

    [Test]
    procedure DocumentRestoredCounterKeepsCommittedWrite()
    // CLAIM: The One Fact Document keeps the worker's single write and refreshes the header.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc One Fact";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 17);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.RestoreCounter.Invoke();
        Header.Get(17);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [Test]
    [HandlerFunctions('CloseWorkspace')]
    procedure DocumentMixedPartsKeepsCommittedWrite()
    // CLAIM: Mixed field links, constant filters and hidden parts do not cause a second save after a modal.
    var
        Header: Record "PAG Doc Action Header";
        Host: TestPage "PAG Doc Mixed Parts";
    begin
        Initialize();
        SeedActionSaveHeader(Header, 18);
        Host.OpenView();
        Host.GoToRecord(Header);
        Host.WriteHeader.Invoke();
        Header.Get(18);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    [ModalPageHandler]
    procedure CloseWorkspace(var Workspace: TestPage "PAG Doc Action Modal")
    begin
        Workspace.LabelText.AssertEquals('Existing line');
        Workspace.OK().Invoke();
    end;

    local procedure VerifySaved(var Header: Record "PAG Doc Action Header"; var Host: TestPage "PAG Doc Action Host")
    begin
        Header.Get(Header.Id);
        Header.TestField(Description, 'Stored by action');
        Header.TestField(Saves, 1);
        Host.Description.AssertEquals('Stored by action');
        Host.Lines.LabelText.AssertEquals('Existing line');
        Host.Close();
    end;

    local procedure SeedActionSaveHeader(var Header: Record "PAG Doc Action Header"; Id: Integer)
    var
        Detail: Record "PAG Doc Action Detail";
    begin
        Header.Id := Id;
        Header.Description := 'Original';
        Header.Insert();
        Detail.Id := Id;
        Detail.LabelText := 'Existing line';
        Detail.Insert();
        Commit();
    end;
}
