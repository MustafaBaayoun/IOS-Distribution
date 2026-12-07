reportextension 90106 "Sales Credit Memo ext" extends "Standard Sales - Credit Memo"
{
    dataset
    {
        add(header)
        {
            column(CRMCurrCode; CRMCurrCode) { }
            column(PhoneNo; PhoneNo) { }
        }

        modify(header)
        {
            trigger OnAfterAfterGetRecord()
            var
                GLsetup: Record "General Ledger Setup";
                curr: Record Currency;
                customer: Record Customer;
            begin
                if Header."Sell-to Customer No." <> '' then begin
                    customer.Get(Header."Sell-to Customer No.");
                    PhoneNo := customer."Phone No.";
                end else
                    PhoneNo := '';
                if Header."Currency Code" <> '' then begin
                    curr.Get(Header."Currency Code");
                    CRMCurrCode := curr.Code;
                end else begin
                    GLsetup.Get();
                    CRMCurrCode := GLsetup."LCY Code";
                end;
            end;
        }

        modify(Line)
        {
            trigger OnAfterAfterGetRecord()
            var
                itemidentifier: Record "Item Identifier";
            begin
                if Type = Type::Item then begin
                    itemidentifier.SetRange("Item No.", "No.");
                    itemidentifier.SetRange("Unit of Measure Code", "Unit of Measure Code");
                    itemidentifier.SetRange("Variant Code", "Variant Code");
                    if itemidentifier.FindFirst() then
                        Barcode := itemidentifier.Code
                    else
                        Barcode := '';
                end;

            end;
        }
    }
    var
        Barcode: Code[20];
        CRMCurrCode: Code[20];
        PhoneNo: Text[30];
}
