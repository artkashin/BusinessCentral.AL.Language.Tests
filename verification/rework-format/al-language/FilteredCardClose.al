table 50930 "Probe Filtered Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Posted; Boolean) { }
        field(3; RowKind; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 50931 "Probe Filtered Card"
{
    PageType = Card;
    SourceTable = "Probe Filtered Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    RefreshOnActivate = true;
    SourceTableView = where(RowKind = const(7), Posted = const(false));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Related; "Probe Filtered Related")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Rec.Posted);
    end;
}

page 50934 "Probe Filtered Related"
{
    PageType = ListPart;
    SourceTable = "Probe Filtered Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

pageextension 50932 "Probe Filtered Card Action" extends "Probe Filtered Card"
{
    actions
    {
        addlast(Processing)
        {
            action(PostRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                end;
            }
            action(PostAndClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                    CurrPage.Close();
                end;
            }
        }
    }
}

page 50935 "Probe Closing Card"
{
    PageType = Card;
    SourceTable = "Probe Filtered Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    RefreshOnActivate = true;
    SourceTableView = where(RowKind = const(7));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Related; "Probe Filtered Related")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Rec.Posted);
    end;
}

pageextension 50936 "Probe Closing Card Action" extends "Probe Closing Card"
{
    actions
    {
        addlast(Processing)
        {
            action(PostAndClose)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Posted := true;
                    Rec.Modify();
                    CurrPage.Close();
                end;
            }
        }
    }
}
