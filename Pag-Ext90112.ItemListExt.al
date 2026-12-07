pageextension 90112 "Item List Ext" extends "Item List"
{
    layout
    {
        addafter("No.")
        {
            field("Item ID"; Rec."Item ID")
            {
                ApplicationArea = All;
            }
        }

        addfirst(factboxes)
        {
            part(ItemPicture; "Item Picture")
            {
                ApplicationArea = All;
                Caption = 'Picture';
                SubPageLink = "No." = field("No.");
            }
        }

        addlast(Control1)
        {

            field("Qty. on Sales Invoice"; Rec."Qty. on Sales Invoice")
            {
                ApplicationArea = All;
                Caption = 'Qty. on Sales Invoice';
                ToolTip = 'Specifies the quantity on sales invoice of the item.';
                Editable = false;

            }
            field("Qty. on Sales Order"; Rec."Qty. on Sales Order")
            {
                ApplicationArea = All;
                Caption = 'Qty. on Sales Order';
                ToolTip = 'Specifies the quantity on sales order of the item.';
                Editable = false;
            }
        }
    }

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";

    begin
        UserSetup.Get(UserId);
        if UserSetup."Salespers./Purch. Code" <> '' then
            if UserSetup."Defualt Location" <> '' then begin
                Rec.FilterGroup(1);
                Rec.SetFilter("Location Filter", UserSetup."Defualt Location");
                Rec.FilterGroup(0)
            end;
    end;






}
