codeunit 69630 "NR Undefined Date Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure UndefinedDateWithLengthNine()
    var
        Seen: Text;
    begin
        Seen := Format(0D, 9, 0);
        if (StrLen(Seen) <> 9) or (DelChr(Seen, '=', ' ') <> '') then
            Error('Expected nine spaces from the undefined date.');
    end;
}
