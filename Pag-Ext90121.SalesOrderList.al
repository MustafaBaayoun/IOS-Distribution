pageextension 90121 "Sales Order List" extends "Sales Order List"
{
    layout
    {
        addafter(Status)
        {
            field("Sales Source"; Rec."Sales Source")
            {
                ApplicationArea = all;
                Editable = false;
            }
            field("Completely Delivered"; Rec."Completely Delivered")
            {
                ApplicationArea = all;
            }

        }
    }
    actions
    {
        addafter(Post)
        {
            action("Delivery Status2")
            {
                ApplicationArea = all;
                Caption = 'Delivery Status';
                Image = Status;
                trigger OnAction()
                begin
                    Rec."Completely Delivered" := not Rec."Completely Delivered";
                    Rec.Modify();
                end;
            }
        }
    }
    trigger OnOpenPage()

    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            Rec.SetFilter("Salesperson Code", '%1', UserSetup."Salespers./Purch. Code");
            Rec.SetFilter("Posting Date", '%1..%2', Today - 7, Today);
        end;
    end;

    var
        UserSetup: Record "User Setup";
}
