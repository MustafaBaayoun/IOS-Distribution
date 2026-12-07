pageextension 90117 "Item Lookup" extends "Item Lookup"
{
    trigger OnOpenPage()
    var
        usersetup: Record "User Setup";
    begin
        usersetup.Get(UserId);
        if usersetup."Defualt Location" <> '' then
            Rec.SetFilter("Location Filter", usersetup."Defualt Location");
    end;
}
