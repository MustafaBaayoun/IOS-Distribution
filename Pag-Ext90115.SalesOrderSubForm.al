pageextension 90115 "Sales Order SubForm" extends "Sales Order Subform"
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
        // modify("Line Discount %")
        // {
        //    // Editable = Editable;
        // }
        modify("Line Amount")
        {
            Editable = Editable;
        }


    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        Editable := true;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Editable := false;
    end;

    var
        Editable: Boolean;
}
