pageextension 90111 "Item Card Ext" extends "Item Card"
{
    layout
    {
        addafter(Description)
        {
            //
            field("Item ID"; Rec."Item ID")
            {
                ApplicationArea = All;
            }

        }
        modify(InventoryGrp)
        {
            Visible = Visible;
        }
        modify("Costs & Posting")
        {
            Visible = Visible;
        }
        modify("Prices & Sales")
        {
            Visible = Visible;
        }
        modify(Replenishment)
        {
            Visible = Visible;
        }
        modify(Planning)
        {
            Visible = Visible;
        }
        modify(ItemTracking)
        {
            Visible = Visible;
        }
        modify(Warehouse)
        {
            Visible = Visible;
        }
    }
    trigger OnOpenPage()
    var
    begin
        Visible := true;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Visible := false;
    end;

    var
        UserSetup: Record "User Setup";
        Visible: Boolean;
}
