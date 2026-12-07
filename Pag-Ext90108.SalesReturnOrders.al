pageextension 90108 SalesReturnOrders extends "Sales Return Order List"
{
    layout
    {
        addafter(Amount)
        {
            field("Reason Code"; Rec."Reason Code")
            {

                ApplicationArea = all;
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

