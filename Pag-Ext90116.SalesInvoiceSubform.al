pageextension 90116 "Sales Invoice Subform" extends "Sales Invoice Subform"
{
    layout
    {

        modify(Description)
        {
            Editable = Editable;
        }
        modify("Unit Price")
        {
            Editable = Editable;
        }

        modify("Line Amount")
        {
            Editable = Editable;
        }
    }
    trigger OnOpenPage()
    var

    begin
        Editable := true;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Editable := false;
    end;

    var
        Editable: Boolean;
        UserSetup: Record "User Setup";
}
