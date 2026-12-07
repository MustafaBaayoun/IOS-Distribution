tableextension 90105 "Sales Invoice Header Ext" extends "Sales Invoice Header"
{
    fields
    {
        field(90101; "Paid Amount LBP"; Decimal)
        {
        }
        field(90102; "Paid Amount USD"; Decimal)
        {
        }
        field(90103; "Exchange Amount LBP"; Decimal)
        {
        }
        field(90104; "Exchange Amount USD"; Decimal)
        {
        }
        field(90105; "Remaining Amount LBP"; Decimal)
        {
        }
        field(90106; "Remaining Amount USD"; Decimal)
        {
        }
        field(90107; "Money Image"; Blob)
        {

        }
        field(90108; "Sales Source"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(90109; "Completely Delivered"; Boolean)
        {

        }


    }

    var
        myInt: Integer;
}