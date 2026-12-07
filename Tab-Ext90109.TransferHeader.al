tableextension 90109 "Transfer Header Ext" extends "Transfer Header"
{
    fields
    {

    }
    trigger OnInsert()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId);
        if UserSetup."Defualt Location" <> '' then
            Rec.Validate("Transfer-to Code", UserSetup."Defualt Location");
    end;
}
