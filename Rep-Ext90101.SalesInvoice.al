reportextension 90101 "Sales Invoice" extends "Standard Sales - Invoice"
{
    dataset
    {
        add(Header)
        {
            column(InvCurrCode; InvCurrCode) { }

            column(Remaining_Amount_LBP; "Remaining Amount LBP") { }
            column(Remaining_Amount_USD; "Remaining Amount USD") { }
            column(Paid_Amount_LBP; "Paid Amount LBP") { }
            column(Paid_Amount_USD; "Paid Amount USD") { }
            column(Exchange_Amount_USD; "Exchange Amount USD") { }
            column(Posting_Date; "Posting Date") { }
            column(Invoice_Discount_Calculation; "Invoice Discount Calculation") { }

            column(Invoice_Discount_Value; "Invoice Discount Value") { }
            column(Invoice_Discount_Amount; "Invoice Discount Amount") { }
        }
        add(Line)
        {
            column(Barcodes; Barcodes) { }
            column(Line_Discount_Amount; "Line Discount Amount") { }
        }
        modify(Header)
        {
            trigger OnAfterAfterGetRecord()
            var
                GenLedSet: Record "General Ledger Setup";
            begin
                GenLedSet.get();
                if Header."Currency Code" = '' then
                    InvCurrCode := GenLedSet."LCY Code"
                else
                    InvCurrCode := Header."Currency Code";
            end;
        }



    }

    var
        InvCurrCode: Code[10];


}
