pageextension 90110 "PostedSalesInvoice" extends "Posted Sales Invoice"
{
    layout
    {
        addafter("Your Reference")
        {
            field("Delivery Status"; Rec."Completely Delivered")
            {
                ApplicationArea = all;
                Editable = true;
            }
            field("Sales Source"; Rec."Sales Source")
            {
                ApplicationArea = all;
                Editable = false;
            }
        }
        modify("Shipping and Billing")
        {
            Visible = Visible;
        }
        modify("Invoice Details")
        {
            Visible = Visible;
        }
        modify("Foreign Trade")
        {
            Visible = Visible;
        }
        addafter(SalesInvLines)
        {
            group("Paid Amount")
            {
                grid(MyGrid)
                {

                    group("Paid Amounts")
                    {
                        field("Paid Amount USD"; Rec."Paid Amount USD") { ApplicationArea = all; }
                        field("Paid Amount LBP"; Rec."Paid Amount LBP") { ApplicationArea = all; }

                    }
                    group("Exchange Amounts")
                    {
                        field("Exchange Amount USD"; Rec."Exchange Amount USD") { ApplicationArea = all; }
                        field("Exchange Amount LBP"; Rec."Exchange Amount LBP") { ApplicationArea = all; }

                    }
                    group("Remaining Amounts")
                    {
                        field("Remaining Amount USD"; Rec."Remaining Amount USD") { ApplicationArea = all; }
                        field("Remaining Amount LBP"; Rec."Remaining Amount LBP") { ApplicationArea = all; }

                    }
                }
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
                Promoted = true;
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
    var
        UserSetup: Record "User Setup";
    begin
        Visible := true;
        UserSetup.get(UserId);
        if UserSetup."Is HandHeld" then begin
            Visible := false;
        end;

    end;

    var
        Visible: Boolean;
}