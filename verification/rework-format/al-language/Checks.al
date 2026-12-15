// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

using System.Reflection;

// local object: the Card's key supplies the link while the first line is entered.
table 69983 "REC Caption Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// local object: two Decimal fields carry different literal classes resolved by CCA Own Log.
table 69984 "REC Caption Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Parent; Integer) { }
        field(2; Id; Integer) { }
        field(3; Amount; Decimal) { CaptionClass = 'CCAOCPart,Amount'; }
        field(4; Price; Decimal) { CaptionClass = 'CCAOCPart,Price'; }
    }
    keys { key(PK; Parent, Id) { Clustered = true; } }
}

// local object: the second write follows New on a delayed-insert ListPart.
page 69984 "REC Caption Lines"
{
    PageType = ListPart;
    SourceTable = "REC Caption Line";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Price; Rec.Price) { ApplicationArea = All; }
            }
        }
    }
}

// local object: a new Card hosts the linked ListPart during writes.
page 69983 "REC Caption Card"
{
    PageType = Card;
    SourceTable = "REC Caption Header";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
            part(Lines; "REC Caption Lines")
            {
                ApplicationArea = All;
                SubPageLink = Parent = field(Id);
            }
        }
    }
}

codeunit 62400 "CCA Own Log"
{
    SingleInstance = true;

    var
        Calls: Text;
        CurrentExpr: Text;
        CurrentTag: Text;

    procedure SetExpr(NewExpr: Text)
    begin
        CurrentExpr := NewExpr;
    end;

    procedure Expr(): Text
    begin
        exit(CurrentExpr);
    end;

    procedure SetTag(NewTag: Text)
    begin
        CurrentTag := NewTag;
    end;

    procedure Tag(): Text
    begin
        exit(CurrentTag);
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Calls;
        Calls := '';
        if Result = '' then
            exit('none');
        exit(Result);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        AreaKey: Text;
        LanguageText: Text;
    begin
        AreaKey := CaptionArea.Trim().ToUpper();
        if not (AreaKey.StartsWith('CCAO') or CaptionExpr.Contains('ccao')) then
            exit;
        if Language = GlobalLanguage() then
            LanguageText := 's'
        else
            LanguageText := Format(Language);
        Calls += '(' + CaptionArea + '|' + CaptionExpr + '|' + LanguageText + ')';
        if AreaKey.StartsWith('CCAOC') then begin
            Caption := 'R[' + CaptionExpr + ']';
            Resolved := true;
        end;
        if AreaKey.StartsWith('CCAOE') then begin
            Caption := '';
            Resolved := true;
        end;
        if AreaKey.StartsWith('CCAOS') then begin
            Caption := '  padded ' + CaptionExpr + '  ';
            Resolved := true;
        end;
    end;
}

codeunit 51883 "REC LiteralFieldCapti Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ListPart_SetValue_SecondDecimalRow_NoRepeatResolution()
    var
        Card: TestPage "REC Caption Card";
        Log: Codeunit "CCA Own Log";
        Line: Record "REC Caption Line";
        AtOpen: Text;
        AtFirst: Text;
        AtSecond: Text;
        Value: Decimal;
    begin
        Initialize();
        Log.Take();
        Card.OpenNew();
        Card.Id.SetValue(1);
        AtOpen := Log.Take();
        Value := 10;
        Card.Lines.Id.SetValue(1);
        Card.Lines.Amount.SetValue(Value);
        Card.Lines.Price.SetValue(Value);
        AtFirst := Log.Take();
        Card.Lines.New();
        Value := 20;
        Card.Lines.Id.SetValue(2);
        Card.Lines.Amount.SetValue(Value);
        Card.Lines.Price.SetValue(Value);
        AtSecond := Log.Take();
        Card.Close();

        if (AtOpen <> '(CCAOCPart|Amount|s)(CCAOCPart|Price|s)') or (AtFirst <> 'none') or (AtSecond <> 'none') then
            Error('Resolver at open [%1], first line [%2], second line [%3].', AtOpen, AtFirst, AtSecond);
        Line.Get(1, 1);
        if (Line.Amount <> 10) or (Line.Price <> 10) then
            Error('First line amounts were %1 and %2.', Line.Amount, Line.Price);
        Line.Get(1, 2);
        if (Line.Amount <> 20) or (Line.Price <> 20) then
            Error('Second line amounts were %1 and %2.', Line.Amount, Line.Price);
    end;

    local procedure Initialize()
    var
        Header: Record "REC Caption Header";
        Line: Record "REC Caption Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
    end;
}
