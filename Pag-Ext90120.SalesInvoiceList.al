pageextension 90120 "Sales Invoice List" extends "Sales Invoice List"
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
            field("Delivery Status"; Rec."Completely Delivered")
            {
                ApplicationArea = all;
                Editable = true;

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
            Rec.SetRange("Salesperson Code", UserSetup."Salespers./Purch. Code");
            Rec.SetFilter("Posting Date", '%1..%2', Today - 7, Today);
        end;
    end;

    var
        UserSetup: Record "User Setup";

}
