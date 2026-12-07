reportextension 90105 "Pick Instruction" extends "Pick Instruction"
{
    dataset
    {
        add("Sales Header")
        {
            column(company_Pic; companyInfo.Picture) { }
            column(companyInfo_Phone; companyInfo."Phone No.") { }
            column(companyInfo_address; companyInfo.Address) { }
            column(companyInfo_vat; companyInfo."VAT Registration No.") { }
            column(SalesPersonName; SalespersonName) { }
            column(Location_Code; "Location Code") { }
            column(InvCurrCode; "Currency Code") { }
            column(Sell_to_Address; "Sell-to Address") { }
            column(Sell_to_Name; "Sell-to Phone No.") { }
            column(VAT_Registration_No_; "VAT Registration No.") { }
            column(DocumentDate; "Document Date") { }
            column(PostingDate; "Posting Date") { }
            column(DocumentNo; "No.") { }



        }
        modify("Sales Header")
        {
            trigger OnAfterAfterGetRecord()
            var
                SalesHeader: Record "Sales Header";

            begin
                SalesHeader.Get("Sales Header"."Document Type", "Sales Header"."No.");
                if Salesperson.Get(SalesHeader."Salesperson Code") then
                    SalespersonName := Salesperson.Name;


            end;
        }
        add("Sales Line")
        {
            column(Unit_Price; "Unit Price") { }
            column(Line_Discount__; "Line Discount %") { }
            column(Line_Amount; "Line Amount") { }
            column(Amount_Including_VAT; "Amount Including VAT") { }


        }

    }
    trigger OnPreReport()
    var

    begin
        companyInfo.Get();
        companyInfo.CalcFields(Picture);


    end;

    var
        companyInfo: Record "Company Information";
        Salesperson: Record "Salesperson/Purchaser";
        SalespersonName: Text[100];

}