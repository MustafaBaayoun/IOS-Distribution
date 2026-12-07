pageextension 90124 "Cust. Ledger Entries" extends "Customer Ledger Entries"
{
    actions
    {
        addafter("Show Document")
        {
            action("Cash Reciept Voucher")
            {
                Caption = 'Cash Reciept Voucher';
                Image = Print;
                ApplicationArea = all;

                trigger OnAction()
                var
                    CustLedEntry: Record "Cust. Ledger Entry";
                begin
                    CustLedEntry.SetFilter("Posting Date", '=%1', Rec."Posting Date");
                    CustLedEntry.SetFilter("Document No.", '=%1', Rec."Document No.");
                    CustLedEntry.SetFilter("Customer No.", '=%1', Rec."Customer No.");
                    Report.Run(90107, true, true, CustLedEntry);
                end;

            }
        }

    }

}
