pageextension 90125 "Posted Sales Invoices" extends "Posted Sales Invoices"
{
    layout
    {
        addafter(Closed)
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

        addafter(Print)
        {
            action(CreateCashRec)
            {
                ApplicationArea = all;
                Caption = 'Create Cash Receipt';
                Promoted = true;
                Image = Payment;
                trigger OnAction()
                var
                    CashReceiptTble: Record "Cash Receipt";
                    CashReceiptPge: Page "Cash Reciept Card";
                    PaymentOn: Label 'Payment from %1 On %2 %3';
                    ClosedInvoice: Label 'This Invoice Is Totally Paid \The Payement Will Apply to the Customer Balance';
                    CashNo: Code[20];
                begin
                    if Rec.Closed then
                        Message(ClosedInvoice);
                    CashReceiptTble.Init();
                    CashReceiptTble.Validate("Customer No.", Rec."Sell-to Customer No.");
                    CashReceiptTble.Description := StrSubstNo(PaymentOn, Rec."Sell-to Customer Name", Rec.GetDocTypeTxt(), Rec."No.");
                    CashReceiptTble.Validate("Posting Date", Today);
                    CashReceiptTble.Validate("Currecy Code", Rec."Currency Code");
                    if (Rec."Completely Delivered") and (not Rec.Closed) then
                        CashReceiptTble."Apply-To Entry" := Rec."No.";
                    CashReceiptTble.Insert(true);
                    CashNo := CashReceiptTble."Receipt No.";
                    Clear(CashReceiptTble);
                    CashReceiptTble.SetRange("Receipt No.", CashNo);
                    CashReceiptPge.SetTableView(CashReceiptTble);
                    CashReceiptPge.Run();
                    Clear(CashReceiptPge);
                end;
            }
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
            Rec.FilterGroup(1);
            Rec.SetFilter("Salesperson Code", '=%1', UserSetup."Salespers./Purch. Code");
            Rec.FilterGroup(0);
            // Rec.SetFilter("Posting Date", '%1..%2', Today - 7, Today);
        end;
    end;


    var
        UserSetup: Record "User Setup";
}
