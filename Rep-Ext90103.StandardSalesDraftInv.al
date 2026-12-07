reportextension 90103 "Standard Sales - Draft Inv" extends "Standard Sales - Draft Invoice"
{
    dataset
    {

        add(Header)
        {
            column(Invoice_Discount_Amount; "Invoice Discount Amount") { }
            column(Posting_Date; "Posting Date") { }
        }
    }
}
