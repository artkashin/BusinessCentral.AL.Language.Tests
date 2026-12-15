using System.Reflection;
// The observe-only helper of the probe workflow: a probe test calls Observe / ObserveError for every question and Finish() at the end;
// Finish raises Error('OBSERVE:' + name, value pairs) so the failure message carries the values BC produced. A script then turns each test's
// Finish() into Assert.AreEqual on the observed values.
//   pair separator: U+241E, name/value separator: U+241F (printable, so the failure message stays valid XML)
//   a value is the text as given with CR, LF and TAB written as \r, \n and \t and the two separators as ?
//   ObserveError(Name) records GetLastErrorText() as Name|text and GetLastErrorCode() as Name|code, then clears the last error.
// A failure message keeps about 2000 characters: Finish() raises at most 1800 characters of pairs, ends a cut message with the marker
// <MORE> and keeps the rest in the Observer variable of the test codeunit; a test named <Test>_More1, _More2 ... that calls More() raises the next
// piece (the tests of a codeunit run in one session, in declaration order). Not a test codeunit.
codeunit 69160 "Probe Observer"
{
    var
        Pairs: Text;
        Expected: Text;
        Ignored: List of [Text];
        Remaining: Text;

    procedure Observe(ObservedName: Text; ObservedValue: Text)
    var
        Rs: Text[1];
        Us: Text[1];
        Cr: Text[1];
        Lf: Text[1];
        Tab: Text[1];
        Escaped: Text;
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Cr[1] := 13;
        Lf[1] := 10;
        Tab[1] := 9;
        Escaped := Scrub(ObservedValue).Replace(Rs, '?').Replace(Us, '?').Replace(Cr, '\r').Replace(Lf, '\n').Replace(Tab, '\t');
        Escaped := EscapeControl(Escaped);
        Pairs += ObservedName + Us + Escaped + Rs;
    end;

    // Control characters (and the non characters U+FFFE / U+FFFF) are not valid in the junit XML the runner writes: show them as \uXXXX.
    local procedure EscapeControl(Value: Text): Text
    var
        i: Integer;
        Code: Integer;
        Result: Text;
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if (Code < 32) or (Code = 65534) or (Code = 65535) or ((Code >= 55296) and (Code <= 57343)) then
                Result += '\u' + CopyStr(Hex, (Code div 4096) + 1, 1) + CopyStr(Hex, ((Code div 256) mod 16) + 1, 1) + CopyStr(Hex, ((Code div 16) mod 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1)
            else
                Result += CopyStr(Value, i, 1);
        end;
        exit(Result);
    end;

    // Replaces what changes from run to run (the app version, the run time, the company id, the runner) by a fixed placeholder, so an
    // observed text can be asserted: <ExtensionVersion>, <DateAndTime>, <CompanyId>, <Year>, <MonthNumber>, <DayNumber>, <Hour>, <Minute>,
    // <UserName>, <TenantEntraId>, <EnvironmentName>, <EnvironmentType>, <CompanyName> and <CompanyDisplayName> elements of a report dataset header, and the app version at the end of a call stack frame.
    local procedure Scrub(Value: Text): Text
    begin
        Value := ReplaceBetween(Value, '<ExtensionVersion>', '</ExtensionVersion>', 'x');
        Value := ReplaceBetween(Value, '<DateAndTime>', '</DateAndTime>', 'x');
        Value := ReplaceBetween(Value, '<CompanyId>', '</CompanyId>', 'x');
        Value := ReplaceBetween(Value, '<Year>', '</Year>', 'x');
        Value := ReplaceBetween(Value, '<MonthNumber>', '</MonthNumber>', 'x');
        Value := ReplaceBetween(Value, '<DayNumber>', '</DayNumber>', 'x');
        Value := ReplaceBetween(Value, '<Hour>', '</Hour>', 'x');
        Value := ReplaceBetween(Value, '<Minute>', '</Minute>', 'x');
        Value := ReplaceBetween(Value, '<UserName>', '</UserName>', 'x');
        Value := ReplaceBetween(Value, '<TenantEntraId>', '</TenantEntraId>', 'x');
        Value := ReplaceBetween(Value, '<EnvironmentName>', '</EnvironmentName>', 'x');
        Value := ReplaceBetween(Value, '<EnvironmentType>', '</EnvironmentType>', 'x');
        Value := ReplaceBetween(Value, '<CompanyName>', '</CompanyName>', 'x');
        Value := ReplaceBetween(Value, '<CompanyDisplayName>', '</CompanyDisplayName>', 'x');
        Value := ReplaceBetween(Value, 'AL Language Coverage Tests by AL Language version ', '\', 'x');
        Value := ReplaceBetween(Value, '<BCReportInformation>', '</BCReportInformation>', 'x');
        Value := ReplaceBetween(Value, 'Correlation ID: ', '\', 'x');
        Value := ReplaceBetween(Value, 'with ID = ', ' ', 'n');
        Value := ReplaceBetween(Value, 'compiled with emit version ', '.', 'n');
        Value := ReplaceBetween(Value, 'could not be found in app ''AL Language Coverage Tests by AL Language ', '''', 'x');
        if CompanyName() <> '' then begin
            Value := Value.Replace(CompanyName(), '<Company>');
            Value := Value.Replace(CompanyName().Replace(' ', '%20'), '<Company>');
        end;
        Value := ReplaceBetween(Value, 'Identification fields and values: {', '}', 'x');
        Value := ReplaceBetween(Value, 'App Package ID={', '}', 'x');
        Value := ReplaceBetween(Value, 'App Runtime Package ID={', '}', 'x');
        Value := ReplaceBetween(Value, 'Originating Package ID={', '}', 'x');
        Value := ReplaceBetween(Value, 'Link ID=', ' |', 'x');
        Value := ReplaceBetween(Value, 'Created=', ' |', 'x');
        exit(Value);
    end;

    // Every occurrence of Start ... End becomes Start + With + End (End = '\' also matches the end of the text).
    local procedure ReplaceBetween(Value: Text; StartTag: Text; EndTag: Text; Replacement: Text): Text
    var
        Result: Text;
        Rest: Text;
        StartAt: Integer;
        EndAt: Integer;
    begin
        Rest := Value;
        while true do begin
            StartAt := Rest.IndexOf(StartTag);
            if StartAt = 0 then
                break;
            Result += Rest.Substring(1, StartAt + StrLen(StartTag) - 1);
            Rest := Rest.Substring(StartAt + StrLen(StartTag));
            EndAt := Rest.IndexOf(EndTag);
            if EndAt = 0 then begin
                Result += Replacement;
                Rest := '';
                break;
            end;
            Result += Replacement;
            Rest := Rest.Substring(EndAt);
        end;
        exit(Result + Rest);
    end;

    procedure ObserveError(ObservedName: Text)
    begin
        Observe(ObservedName + '|text', GetLastErrorText());
        Observe(ObservedName + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    // The final form of an observed test: the script that turns Finish() into Expect(...) calls and Verify() writes the values BC produced.
    procedure Expect(ExpectedName: Text; ExpectedValue: Text)
    var
        Rs: Text[1];
        Us: Text[1];
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Expected += ExpectedName + Us + ExpectedValue + Rs;
    end;

    local procedure KeepAsserted(All: List of [Text]) Kept: List of [Text]
    var
        Pair: Text;
        Us: Text[1];
    begin
        Us[1] := 9247;
        foreach Pair in All do
            if not Ignored.Contains(CopyStr(Pair, 1, StrPos(Pair + Us, Us) - 1)) then
                Kept.Add(Pair);
    end;

    // Names of observations that are computed but not asserted (a dump, environment data).
    procedure Ignore(IgnoredName: Text)
    begin
        Ignored.Add(IgnoredName);
    end;

    procedure Verify()
    var
        Rs: Text[1];
        Us: Text[1];
        Got: Text;
        Want: Text;
        GotPair: Text;
        WantPair: Text;
        GotList: List of [Text];
        WantList: List of [Text];
        Index: Integer;
    begin
        Rs[1] := 9246;
        Us[1] := 9247;
        Got := Pairs;
        Want := Expected;
        Pairs := '';
        Expected := '';
        if (Ignored.Count() = 0) and (Got = Want) then
            exit;
        GotList := KeepAsserted(Got.Split(Rs));
        Clear(Ignored);
        WantList := Want.Split(Rs);
        for Index := 1 to WantList.Count() do begin
            WantPair := WantList.Get(Index);
            if Index > GotList.Count() then
                Error('observation %1 missing: expected [%2]', Index, WantPair.Replace(Us, ' = '));
            GotPair := GotList.Get(Index);
            if GotPair <> WantPair then
                Error('observation %1: expected [%2] but was [%3]', Index, Around(WantPair.Replace(Us, ' = '), GotPair.Replace(Us, ' = ')), Around(GotPair.Replace(Us, ' = '), WantPair.Replace(Us, ' = ')));
        end;
        if GotList.Count() > WantList.Count() then
            Error('%1 more observation(s) than expected, the first [%2]', GotList.Count() - WantList.Count(), GotList.Get(WantList.Count() + 1).Replace(Us, ' = '));
    end;

    // The part of Value around the first character that differs from Other (a long observation would be cut by the message limit).
    local procedure Around(Value: Text; Other: Text): Text
    var
        At: Integer;
    begin
        if (StrLen(Value) <= 300) and (StrLen(Other) <= 300) then
            exit(Value);
        At := 1;
        while (At <= StrLen(Value)) and (At <= StrLen(Other)) and (Value[At] = Other[At]) do
            At += 1;
        exit('(at ' + Format(At) + ') ' + CopyStr(Value, Maximum(1, At - 100), 300));
    end;

    local procedure Maximum(A: Integer; B: Integer): Integer
    begin
        if A > B then
            exit(A);
        exit(B);
    end;

    // For a test whose values depend on the tier (they are recorded, not asserted).
    procedure Discard()
    begin
        Clear(Ignored);
        Pairs := '';
        Expected := '';
    end;

    procedure Finish()
    var
        State: Codeunit "Probe Observer State";
    begin
        Remaining := Pairs;
        Pairs := '';
        State.Raise('OBSERVE', Remaining);
    end;

    procedure More()
    var
        State: Codeunit "Probe Observer State";
    begin
        State.Raise('OBSERVEMORE', Remaining);
    end;
}

// Plain helper (not SingleInstance: the rest of a long observation lives in the Observer variable of the test codeunit, so no state is shared
// between test codeunits).
codeunit 69163 "Probe Observer State"
{
    procedure Raise(Prefix: Text; var Rest: Text)
    var
        Piece: Text;
    begin
        Piece := CopyStr(Rest, 1, 1800);
        Rest := CopyStr(Rest, 1801);
        if Rest <> '' then
            Error('%1:%2<MORE>', Prefix, Piece);
        Error('%1:%2', Prefix, Piece);
    end;
}

// Kept from an earlier version of Finish() that stored the text here (a test run rolls the rows back, so it never worked); removing it
// would be a destructive schema change for databases that have the earlier app version.
table 69162 "Probe Observer Entry"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Pending;
    ObsoleteReason = 'Not used.';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Content; Blob) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own log and OnResolveCaptionClass subscriber 62400 (SingleInstance, used only by test codeunit 62409),
//   tables 62400 to 62402, pages 62400 to 62403, test codeunit 62409
// local object: the CaptionClass expression of the table fields is the thing under test, so the tables and pages are own objects (standing rule 2)
// Probe: al-runner issues 7431 (a field caption whose CaptionClass area is not a number, an app's own area resolved by an
//   OnResolveCaptionClass subscriber, built with StrSubstNo over a label: 'AREA,2,1,, mandatory' and 'AREA,2,1, Fixed ') and 7410 (Caption() read
//   twice on a TestPage control over a table field whose CaptionClass a subscriber resolves).
// Area: a TABLE FIELD CaptionClass whose area is the app's own text, with a static subscriber of Caption Class.OnResolveCaptionClass.
//   Text forms (each read through every reader): the two texts of issue 7431, 'AREA,' (nothing after the comma), 'AREA' (no comma),
//   'AREA,,x', an area with a leading space, with a trailing space, in lower case, with a space inside, an area the subscriber sees but does not
//   claim (with spaces in the rest), an area the subscriber resolves to an empty caption, to a caption with spaces around it, an empty area
//   (',text') and a rest that holds %1.
//   Readers: FieldCaption, FieldRef.Caption, CaptionClassTranslate, a Card control (the open, Caption() twice, FieldCaption after), a List
//   control. Per read: the caption in brackets and every OnResolveCaptionClass call as (area|rest|language), language s = the session language.
//   The literal of issue 7410 on a Card: the open, Caption() twice, a SetValue, Caption() again, Close, a second open, FieldCaption and
//   CaptionClassTranslate of the same text afterwards.
// Neighbours (not repeated here): R6985FieldCaptionArea.al (FieldCaption and FieldRef.Caption of a LITERAL own area, claimed and unclaimed, second
//   read), testpage/W2CaptionClass.al (a PAGE CONTROL's own CaptionClass in an own area), CaptionExpressionPlainText.al (an own area with no
//   subscriber), types/PSCaptionClass.al (CaptionClassTranslate), WcExtFieldAfterResolve.al (OnAfterCaptionClassResolve).
// BC resolves a caption class text once per session, so every reader uses its own texts: '#' in a template becomes the reader's letter.
// Observe form: every test ends with Finish(), which reports the observed values.
// BC versions: 27, 28, 29 (corpus CI)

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

// One field whose CaptionClass expression gives the text the test set in the log codeunit.
table 62400 "CCA Own Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Dyn; Decimal) { Caption = 'Dyn Caption'; CaptionClass = DynCc(); }
    }

    keys { key(PK; Id) { Clustered = true; } }

    var
        Log: Codeunit "CCA Own Log";

    local procedure DynCc(): Text
    begin
        exit(Log.Expr());
    end;
}

// The shape of al-runner issue 7431: StrSubstNo over a label of the table, and a text that ends with a space.
table 62401 "CCA Own Issue Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Mandatory; Boolean)
        {
            Caption = 'Dimension 1 mandatory';
            CaptionClass = StrSubstNo(MandatoryTxt, 'CCAOC' + Log.Tag() + ',2,1,');
        }
        field(3; "Fixed Value"; Decimal)
        {
            Caption = 'Dimension 1';
            CaptionClass = 'CCAOC' + Log.Tag() + ',2,1, Fixed ';
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    var
        Log: Codeunit "CCA Own Log";
        MandatoryTxt: Label '%1, mandatory';
}

// The shape of al-runner issue 7410: a literal own area. Field 3 has no control on the card.
table 62402 "CCA Own Literal Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "Dimension 1"; Decimal) { CaptionClass = 'CCAOCL,2,1'; }
        field(3; "Not Shown"; Decimal) { CaptionClass = 'CCAOCM,2,1'; }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 62400 "CCA Own Card"
{
    PageType = Card;
    SourceTable = "CCA Own Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Dyn; Rec.Dyn) { ApplicationArea = All; }
        }
    }
}

page 62401 "CCA Own List"
{
    PageType = List;
    SourceTable = "CCA Own Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Dyn; Rec.Dyn) { ApplicationArea = All; }
            }
        }
    }
}

page 62402 "CCA Own Issue Card"
{
    PageType = Card;
    SourceTable = "CCA Own Issue Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Mandatory; Rec.Mandatory) { ApplicationArea = All; }
            field(FixedValue; Rec."Fixed Value") { ApplicationArea = All; }
        }
    }
}

page 62403 "CCA Own Literal Card"
{
    PageType = Card;
    SourceTable = "CCA Own Literal Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field("Dimension 1"; Rec."Dimension 1") { ApplicationArea = All; }
        }
    }
}

codeunit 62409 "CCA Own Area Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "CCA Own Log";

    // The text forms of the area. '#' becomes the reader's letter, so no two readers share a text.
    local procedure Template(Index: Integer): Text
    begin
        case Index of
            1:
                exit('CCAOC#,2,1,, mandatory');
            2:
                exit('CCAOC#,2,1, Fixed ');
            3:
                exit('CCAOC#,');
            4:
                exit('CCAOC#');
            5:
                exit('CCAOC#,,x');
            6:
                exit(' CCAOC#,lead');
            7:
                exit('CCAOC# ,trail');
            8:
                exit('ccaoc#,lower');
            9:
                exit('CCAOU#,2,1, unclaimed ');
            10:
                exit('CCAOE#,empty');
            11:
                exit('CCAOS#,spaces');
            12:
                exit(',ccao# noarea');
            13:
                exit('CCAOC#,%1 percent');
            14:
                exit('CCAO C#,space in area');
        end;
    end;

    local procedure ExprText(Index: Integer; Reader: Text): Text
    begin
        exit(Template(Index).Replace('#', Reader));
    end;

    local procedure Seed()
    var
        Row: Record "CCA Own Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
    end;

    local procedure ReadFieldCaption(Index: Integer; Reader: Text): Text
    var
        Row: Record "CCA Own Row";
        Got: Text;
    begin
        Log.SetExpr(ExprText(Index, Reader));
        Log.Take();
        Got := Row.FieldCaption(Dyn);
        exit('cap=[' + Got + '] ev=' + Log.Take());
    end;

    local procedure ReadFieldRefCaption(Index: Integer; Reader: Text): Text
    var
        RecRef: RecordRef;
        Got: Text;
    begin
        Log.SetExpr(ExprText(Index, Reader));
        RecRef.Open(Database::"CCA Own Row");
        Log.Take();
        Got := RecRef.Field(2).Caption();
        exit('cap=[' + Got + '] ev=' + Log.Take());
    end;

    local procedure ReadTranslate(Index: Integer; Reader: Text): Text
    var
        Got: Text;
    begin
        Log.Take();
        Got := CaptionClassTranslate(ExprText(Index, Reader));
        exit('cap=[' + Got + '] ev=' + Log.Take());
    end;

    local procedure ReadCard(Index: Integer; Reader: Text): Text
    var
        Row: Record "CCA Own Row";
        Card: TestPage "CCA Own Card";
        Got: Text;
        CaptionText: Text;
    begin
        Seed();
        Log.SetExpr(ExprText(Index, Reader));
        Log.Take();
        Card.OpenEdit();
        Got := 'open=' + Log.Take();
        CaptionText := Card.Dyn.Caption();
        Got += ' cap1=[' + CaptionText + '] ev=' + Log.Take();
        CaptionText := Card.Dyn.Caption();
        Got += ' cap2=[' + CaptionText + '] ev=' + Log.Take();
        Card.Close();
        Got += ' close=' + Log.Take();
        CaptionText := Row.FieldCaption(Dyn);
        Got += ' fc=[' + CaptionText + '] ev=' + Log.Take();
        exit(Got);
    end;

    local procedure ReadList(Index: Integer; Reader: Text): Text
    var
        List: TestPage "CCA Own List";
        Got: Text;
        CaptionText: Text;
    begin
        Seed();
        Log.SetExpr(ExprText(Index, Reader));
        Log.Take();
        List.OpenView();
        Got := 'open=' + Log.Take();
        CaptionText := List.Dyn.Caption();
        Got += ' cap1=[' + CaptionText + '] ev=' + Log.Take();
        CaptionText := List.Dyn.Caption();
        Got += ' cap2=[' + CaptionText + '] ev=' + Log.Take();
        List.Close();
        Got += ' close=' + Log.Take();
        exit(Got);
    end;

    [Test]
    procedure OwnArea_FieldCaption_TextForms()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 1 to 14 do
            Observer.Observe(Format(Index), ReadFieldCaption(Index, 'A'));
        Observer.Expect('1', 'cap=[R[2,1,, mandatory]] ev=(CCAOCA|2,1,, mandatory|s)');
        Observer.Expect('2', 'cap=[R[2,1, Fixed ]] ev=(CCAOCA|2,1, Fixed |s)');
        Observer.Expect('3', 'cap=[R[]] ev=(CCAOCA||s)');
        Observer.Expect('4', 'cap=[CCAOCA] ev=none');
        Observer.Expect('5', 'cap=[R[,x]] ev=(CCAOCA|,x|s)');
        Observer.Expect('6', 'cap=[R[lead]] ev=( CCAOCA|lead|s)');
        Observer.Expect('7', 'cap=[R[trail]] ev=(CCAOCA |trail|s)');
        Observer.Expect('8', 'cap=[R[lower]] ev=(ccaocA|lower|s)');
        Observer.Expect('9', 'cap=[CCAOUA,2,1, unclaimed ] ev=(CCAOUA|2,1, unclaimed |s)');
        Observer.Expect('10', 'cap=[Dyn Caption] ev=(CCAOEA|empty|s)');
        Observer.Expect('11', 'cap=[  padded spaces  ] ev=(CCAOSA|spaces|s)');
        Observer.Expect('12', 'cap=[,ccaoA noarea] ev=(|ccaoA noarea|s)');
        Observer.Expect('13', 'cap=[R[%1 percent]] ev=(CCAOCA|%1 percent|s)');
        Observer.Expect('14', 'cap=[CCAO CA,space in area] ev=(CCAO CA|space in area|s)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_FieldCaption_SecondReadOfTheSameText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('first', ReadFieldCaption(1, 'H'));
        Observer.Observe('second', ReadFieldCaption(1, 'H'));
        Observer.Observe('unclaimed first', ReadFieldCaption(9, 'H'));
        Observer.Observe('unclaimed second', ReadFieldCaption(9, 'H'));
        Observer.Expect('first', 'cap=[R[2,1,, mandatory]] ev=(CCAOCH|2,1,, mandatory|s)');
        Observer.Expect('second', 'cap=[R[2,1,, mandatory]] ev=none');
        Observer.Expect('unclaimed first', 'cap=[CCAOUH,2,1, unclaimed ] ev=(CCAOUH|2,1, unclaimed |s)');
        Observer.Expect('unclaimed second', 'cap=[CCAOUH,2,1, unclaimed ] ev=none');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_FieldRefCaption_TextForms()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 1 to 14 do
            Observer.Observe(Format(Index), ReadFieldRefCaption(Index, 'E'));
        Observer.Expect('1', 'cap=[R[2,1,, mandatory]] ev=(CCAOCE|2,1,, mandatory|s)');
        Observer.Expect('2', 'cap=[R[2,1, Fixed ]] ev=(CCAOCE|2,1, Fixed |s)');
        Observer.Expect('3', 'cap=[R[]] ev=(CCAOCE||s)');
        Observer.Expect('4', 'cap=[CCAOCE] ev=none');
        Observer.Expect('5', 'cap=[R[,x]] ev=(CCAOCE|,x|s)');
        Observer.Expect('6', 'cap=[R[lead]] ev=( CCAOCE|lead|s)');
        Observer.Expect('7', 'cap=[R[trail]] ev=(CCAOCE |trail|s)');
        Observer.Expect('8', 'cap=[R[lower]] ev=(ccaocE|lower|s)');
        Observer.Expect('9', 'cap=[CCAOUE,2,1, unclaimed ] ev=(CCAOUE|2,1, unclaimed |s)');
        Observer.Expect('10', 'cap=[Dyn Caption] ev=(CCAOEE|empty|s)');
        Observer.Expect('11', 'cap=[  padded spaces  ] ev=(CCAOSE|spaces|s)');
        Observer.Expect('12', 'cap=[,ccaoE noarea] ev=(|ccaoE noarea|s)');
        Observer.Expect('13', 'cap=[R[%1 percent]] ev=(CCAOCE|%1 percent|s)');
        Observer.Expect('14', 'cap=[CCAO CE,space in area] ev=(CCAO CE|space in area|s)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_CaptionClassTranslate_TextForms()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 1 to 14 do
            Observer.Observe(Format(Index), ReadTranslate(Index, 'B'));
        Observer.Expect('1', 'cap=[R[2,1,, mandatory]] ev=(CCAOCB|2,1,, mandatory|s)');
        Observer.Expect('2', 'cap=[R[2,1, Fixed ]] ev=(CCAOCB|2,1, Fixed |s)');
        Observer.Expect('3', 'cap=[R[]] ev=(CCAOCB||s)');
        Observer.Expect('4', 'cap=[CCAOCB] ev=none');
        Observer.Expect('5', 'cap=[R[,x]] ev=(CCAOCB|,x|s)');
        Observer.Expect('6', 'cap=[R[lead]] ev=( CCAOCB|lead|s)');
        Observer.Expect('7', 'cap=[R[trail]] ev=(CCAOCB |trail|s)');
        Observer.Expect('8', 'cap=[R[lower]] ev=(ccaocB|lower|s)');
        Observer.Expect('9', 'cap=[CCAOUB,2,1, unclaimed ] ev=(CCAOUB|2,1, unclaimed |s)');
        Observer.Expect('10', 'cap=[] ev=(CCAOEB|empty|s)');
        Observer.Expect('11', 'cap=[  padded spaces  ] ev=(CCAOSB|spaces|s)');
        Observer.Expect('12', 'cap=[,ccaoB noarea] ev=(|ccaoB noarea|s)');
        Observer.Expect('13', 'cap=[R[%1 percent]] ev=(CCAOCB|%1 percent|s)');
        Observer.Expect('14', 'cap=[CCAO CB,space in area] ev=(CCAO CB|space in area|s)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_CardControl_TextForms1To5()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 1 to 5 do
            Observer.Observe(Format(Index), ReadCard(Index, 'C'));
        Observer.Expect('1', 'open=(CCAOCC|2,1,, mandatory|s) cap1=[R[2,1,, mandatory]] ev=none cap2=[R[2,1,, mandatory]] ev=none close=none fc=[R[2,1,, mandatory]] ev=none');
        Observer.Expect('2', 'open=(CCAOCC|2,1, Fixed |s) cap1=[R[2,1, Fixed ]] ev=none cap2=[R[2,1, Fixed ]] ev=none close=none fc=[R[2,1, Fixed ]] ev=none');
        Observer.Expect('3', 'open=(CCAOCC||s) cap1=[R[]] ev=none cap2=[R[]] ev=none close=none fc=[R[]] ev=none');
        Observer.Expect('4', 'open=none cap1=[CCAOCC] ev=none cap2=[CCAOCC] ev=none close=none fc=[CCAOCC] ev=none');
        Observer.Expect('5', 'open=(CCAOCC|,x|s) cap1=[R[,x]] ev=none cap2=[R[,x]] ev=none close=none fc=[R[,x]] ev=none');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_CardControl_TextForms6To10()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 6 to 10 do
            Observer.Observe(Format(Index), ReadCard(Index, 'C'));
        Observer.Expect('6', 'open=( CCAOCC|lead|s) cap1=[R[lead]] ev=none cap2=[R[lead]] ev=none close=none fc=[R[lead]] ev=none');
        Observer.Expect('7', 'open=(CCAOCC |trail|s) cap1=[R[trail]] ev=none cap2=[R[trail]] ev=none close=none fc=[R[trail]] ev=none');
        Observer.Expect('8', 'open=(ccaocC|lower|s) cap1=[R[lower]] ev=none cap2=[R[lower]] ev=none close=none fc=[R[lower]] ev=none');
        Observer.Expect('9', 'open=(CCAOUC|2,1, unclaimed |s) cap1=[CCAOUC,2,1, unclaimed ] ev=none cap2=[CCAOUC,2,1, unclaimed ] ev=none close=none fc=[CCAOUC,2,1, unclaimed ] ev=none');
        Observer.Expect('10', 'open=(CCAOEC|empty|s) cap1=[] ev=none cap2=[] ev=none close=none fc=[Dyn Caption] ev=none');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_CardControl_TextForms11To14()
    var
        Observer: Codeunit "Probe Observer";
        Index: Integer;
    begin
        for Index := 11 to 14 do
            Observer.Observe(Format(Index), ReadCard(Index, 'C'));
        Observer.Expect('11', 'open=(CCAOSC|spaces|s) cap1=[  padded spaces  ] ev=none cap2=[  padded spaces  ] ev=none close=none fc=[  padded spaces  ] ev=none');
        Observer.Expect('12', 'open=(|ccaoC noarea|s) cap1=[,ccaoC noarea] ev=none cap2=[,ccaoC noarea] ev=none close=none fc=[,ccaoC noarea] ev=none');
        Observer.Expect('13', 'open=(CCAOCC|%1 percent|s) cap1=[R[%1 percent]] ev=none cap2=[R[%1 percent]] ev=none close=none fc=[R[%1 percent]] ev=none');
        Observer.Expect('14', 'open=(CCAO CC|space in area|s) cap1=[CCAO CC,space in area] ev=none cap2=[CCAO CC,space in area] ev=none close=none fc=[CCAO CC,space in area] ev=none');
        Observer.Verify();
    end;

    [Test]
    procedure OwnArea_ListControl_TextForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('1', ReadList(1, 'D'));
        Observer.Observe('2', ReadList(2, 'D'));
        Observer.Observe('3', ReadList(3, 'D'));
        Observer.Observe('4', ReadList(4, 'D'));
        Observer.Observe('9', ReadList(9, 'D'));
        Observer.Observe('10', ReadList(10, 'D'));
        Observer.Expect('1', 'open=(CCAOCD|2,1,, mandatory|s) cap1=[R[2,1,, mandatory]] ev=none cap2=[R[2,1,, mandatory]] ev=none close=none');
        Observer.Expect('2', 'open=(CCAOCD|2,1, Fixed |s) cap1=[R[2,1, Fixed ]] ev=none cap2=[R[2,1, Fixed ]] ev=none close=none');
        Observer.Expect('3', 'open=(CCAOCD||s) cap1=[R[]] ev=none cap2=[R[]] ev=none close=none');
        Observer.Expect('4', 'open=none cap1=[CCAOCD] ev=none cap2=[CCAOCD] ev=none close=none');
        Observer.Expect('9', 'open=(CCAOUD|2,1, unclaimed |s) cap1=[CCAOUD,2,1, unclaimed ] ev=none cap2=[CCAOUD,2,1, unclaimed ] ev=none close=none');
        Observer.Expect('10', 'open=(CCAOED|empty|s) cap1=[] ev=none cap2=[] ev=none close=none');
        Observer.Verify();
    end;

    // al-runner issue 7431: FieldCaption of the two fields, read twice.
    [Test]
    procedure OwnArea_Issue7431_FieldCaption_StrSubstNoOverLabel()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CCA Own Issue Row";
        Got: Text;
    begin
        Log.SetTag('F');
        Log.Take();
        Got := Row.FieldCaption(Mandatory);
        Observer.Observe('mandatory', '[' + Got + '] ev=' + Log.Take());
        Got := Row.FieldCaption("Fixed Value");
        Observer.Observe('fixed', '[' + Got + '] ev=' + Log.Take());
        Got := Row.FieldCaption(Mandatory);
        Observer.Observe('mandatory again', '[' + Got + '] ev=' + Log.Take());
        Got := Row.FieldCaption("Fixed Value");
        Observer.Observe('fixed again', '[' + Got + '] ev=' + Log.Take());
        Observer.Expect('mandatory', '[R[2,1,, mandatory]] ev=(CCAOCF|2,1,, mandatory|s)');
        Observer.Expect('fixed', '[R[2,1, Fixed ]] ev=(CCAOCF|2,1, Fixed |s)');
        Observer.Expect('mandatory again', '[R[2,1,, mandatory]] ev=none');
        Observer.Expect('fixed again', '[R[2,1, Fixed ]] ev=none');
        Observer.Verify();
    end;

    // al-runner issue 7431: a card that shows the two fields.
    [Test]
    procedure OwnArea_Issue7431_Card_StrSubstNoOverLabel()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CCA Own Issue Row";
        Card: TestPage "CCA Own Issue Card";
        Got: Text;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.SetTag('G');
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card.Mandatory.Caption();
        Observer.Observe('mandatory', '[' + Got + '] ev=' + Log.Take());
        Got := Card.FixedValue.Caption();
        Observer.Observe('fixed', '[' + Got + '] ev=' + Log.Take());
        Got := Card.Mandatory.Caption();
        Observer.Observe('mandatory again', '[' + Got + '] ev=' + Log.Take());
        Got := Card.FixedValue.Caption();
        Observer.Observe('fixed again', '[' + Got + '] ev=' + Log.Take());
        Card.Mandatory.SetValue(true);
        Observer.Observe('after SetValue', Log.Take());
        Got := Card.Mandatory.Caption();
        Observer.Observe('mandatory after SetValue', '[' + Got + '] ev=' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Got := Row.FieldCaption(Mandatory);
        Observer.Observe('FieldCaption after the page', '[' + Got + '] ev=' + Log.Take());
        Observer.Expect('open', '(CCAOCG|2,1,, mandatory|s)(CCAOCG|2,1, Fixed |s)');
        Observer.Expect('mandatory', '[R[2,1,, mandatory]] ev=none');
        Observer.Expect('fixed', '[R[2,1, Fixed ]] ev=none');
        Observer.Expect('mandatory again', '[R[2,1,, mandatory]] ev=none');
        Observer.Expect('fixed again', '[R[2,1, Fixed ]] ev=none');
        Observer.Expect('after SetValue', 'none');
        Observer.Expect('mandatory after SetValue', '[R[2,1,, mandatory]] ev=none');
        Observer.Expect('close', 'none');
        Observer.Expect('FieldCaption after the page', '[R[2,1,, mandatory]] ev=none');
        Observer.Verify();
    end;

    // al-runner issue 7410: Caption() read twice on the control of a field with a literal own area.
    [Test]
    procedure OwnArea_Issue7410_Card_LiteralCaptionReadTwice()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "CCA Own Literal Row";
        Card: TestPage "CCA Own Literal Card";
        Got: Text;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Take();
        Card.OpenEdit();
        Observer.Observe('open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('first read', '[' + Got + '] ev=' + Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('second read', '[' + Got + '] ev=' + Log.Take());
        Card."Dimension 1".SetValue(5);
        Observer.Observe('after SetValue', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('read after SetValue', '[' + Got + '] ev=' + Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Card.OpenView();
        Observer.Observe('second open', Log.Take());
        Got := Card."Dimension 1".Caption();
        Observer.Observe('read on the second open', '[' + Got + '] ev=' + Log.Take());
        Card.Close();
        Log.Take();
        Got := Row.FieldCaption("Dimension 1");
        Observer.Observe('FieldCaption after the page', '[' + Got + '] ev=' + Log.Take());
        Got := Row.FieldCaption("Not Shown");
        Observer.Observe('FieldCaption of the field without a control', '[' + Got + '] ev=' + Log.Take());
        Got := CaptionClassTranslate('CCAOCL,2,1');
        Observer.Observe('CaptionClassTranslate of the same text', '[' + Got + '] ev=' + Log.Take());
        Observer.Expect('open', '(CCAOCL|2,1|s)(CCAOCM|2,1|s)');
        Observer.Expect('first read', '[R[2,1]] ev=none');
        Observer.Expect('second read', '[R[2,1]] ev=none');
        Observer.Expect('after SetValue', 'none');
        Observer.Expect('read after SetValue', '[R[2,1]] ev=none');
        Observer.Expect('close', 'none');
        Observer.Expect('second open', 'none');
        Observer.Expect('read on the second open', '[R[2,1]] ev=none');
        Observer.Expect('FieldCaption after the page', '[R[2,1]] ev=none');
        Observer.Expect('FieldCaption of the field without a control', '[R[2,1]] ev=none');
        Observer.Expect('CaptionClassTranslate of the same text', '[R[2,1]] ev=none');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_SetValue_SecondDecimalRow_NoRepeatResolution()
    var
        Doc: TestPage "REC Caption Document";
        Line: Record "REC Caption Line";
        AfterHeader: Text;
        AtFirst: Text;
        AtSecond: Text;
        Value: Decimal;
    begin
        Initialize();
        Log.Take();
        Doc.OpenNew();
        Doc.Id.SetValue('D01');
        AfterHeader := Log.Take();
        Value := 10;
        Doc.Lines.Token.SetValue('ONE');
        Doc.Lines.Amount.SetValue(Value);
        Doc.Lines.Price.SetValue(Value);
        AtFirst := Log.Take();
        Doc.Lines.New();
        Value := 20;
        Doc.Lines.Token.SetValue('TWO');
        Doc.Lines.Amount.SetValue(Value);
        Doc.Lines.Price.SetValue(Value);
        AtSecond := Log.Take();
        Doc.Lines.New();
        Doc.Close();

        if (AfterHeader <> '(CCAOCDoc|Amount|s)(CCAOCDoc|Price|s)') or (AtFirst <> 'none') or (AtSecond <> 'none') then
            Error('Resolver after header entry [%1], first line [%2], second line [%3].', AfterHeader, AtFirst, AtSecond);
        Line.SetRange(Parent, 'D01');
        if Line.Count() <> 2 then
            Error('Expected two lines, got %1.', Line.Count());
        Line.FindFirst();
        if (Line.Amount <> 10) or (Line.Price <> 10) then
            Error('First line amounts were %1 and %2.', Line.Amount, Line.Price);
        Line.FindLast();
        if (Line.Amount <> 20) or (Line.Price <> 20) then
            Error('Second line amounts were %1 and %2.', Line.Amount, Line.Price);
    end;

    local procedure Initialize()
    var
        Row: Record "CCA Own Row";
        IssueRow: Record "CCA Own Issue Row";
        LiteralRow: Record "CCA Own Literal Row";
        Header: Record "REC Caption Header";
        Line: Record "REC Caption Line";
    begin
        Line.DeleteAll();
        Header.DeleteAll();
        Row.DeleteAll();
        IssueRow.DeleteAll();
        LiteralRow.DeleteAll();
    end;
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: a new Document hosts the linked ListPart during writes.
page 69983 "REC Caption Document"
{
    PageType = Document;
    PopulateAllFields = true;
    SourceTableView = where(Active = const(true));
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

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the Document key supplies the link while the first line is entered.
table 69983 "REC Caption Header"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Active; Boolean) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: two Decimal fields carry different literal classes resolved by CCA Own Log.
table 69984 "REC Caption Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Parent; Code[20]) { }
        field(5; Token; Code[20]) { }
        field(2; Id; Integer) { }
        field(3; Amount; Decimal) { CaptionClass = 'CCAOCDoc,Amount'; }
        field(4; Price; Decimal) { CaptionClass = 'CCAOCDoc,Price'; }
    }
    keys { key(PK; Parent, Id) { Clustered = true; } }
}

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5, 28.5, 29.0

// local object: the second write follows New on a delayed-insert ListPart.
page 69984 "REC Caption Lines"
{
    PageType = ListPart;
    SourceTable = "REC Caption Line";
    DelayedInsert = true;
    AutoSplitKey = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Token; Rec.Token) { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Price; Rec.Price) { ApplicationArea = All; }
            }
        }
    }
}
