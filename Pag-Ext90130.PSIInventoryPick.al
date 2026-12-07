pageextension 90130 "Inventory Pick" extends "Inventory Pick"
{
    layout
    {
        modify("No.")
        {
            Editable = Editable;
        }
        modify("Location Code")
        {
            Editable = Editable;
        }
        modify("Posting Date")
        {
            Editable = Editable;
        }
        modify("Source No.")
        {
            Editable = Editable;
        }
        modify(SourceDocument)
        {
            Editable = Editable;
        }
    }
    trigger OnOpenPage()
    var
        usersetup: Record "User Setup";
    begin
        Editable := true;
        usersetup.Get(UserId);
        if (usersetup."Is HandHeld") OR (usersetup."Block Warehouse Act") then
            Editable := false


    end;

    var
        Editable: Boolean;
}
