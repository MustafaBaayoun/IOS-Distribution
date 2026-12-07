pageextension 90102 "Customer List" extends "Customer List"
{
    layout
    {
        addafter("Name")
        {
            field("Last Sales Date"; Rec."Last Sales Date") { ApplicationArea = All; }
            field("Sales Cycle Day"; Rec."Sales Cycle Day") { ApplicationArea = all; }
            field("Sales Cycle Week"; Rec."Sales Cycle Week") { ApplicationArea = All; }
            // field("Net Change"; Rec."Net Change") { ApplicationArea = all; }
            field("Net Change (ACY)"; Rec."Net Change(ACY)")
            {
                ApplicationArea = all;
                ToolTip = 'Open Details for Net Change';
                trigger OnDrillDown()
                var
                    Cust: Record "Detailed Cust. Ledg. Entry";
                begin
                    Rec.OpenCustomerLedgerEntries(true);
                end;
            }
            field(Address; Rec.Address)
            {
                ApplicationArea = all;

            }
            field("Address 2"; Rec."Address 2")
            {
                ApplicationArea = All;
            }
            field("Area"; Rec."Post Code")
            {
                ApplicationArea = All;

            }
            field(County; Rec.County)
            {
                ApplicationArea = All;
                Caption = 'Kadaa';
            }
            field("VAT Registration No."; Rec."VAT Registration No.")
            {
                ApplicationArea = All;
            }
            field(Channel; Rec.Channel)
            {
                ApplicationArea = All;
                Caption = 'Channel';
                ToolTip = 'Specifies the channel of the customer.';
                Editable = false;
            }

        }
    }
    trigger OnOpenPage()
    var
        UserSet: Record "User Setup";
    begin
        UserSet.Get(UserId);
        if UserSet."Is HandHeld" then begin
            Rec.FilterGroup(1);
            Rec.SetFilter("Salesperson Code", '=%1', UserSet."Salespers./Purch. Code");
            Rec.FilterGroup(0)
        end;
    end;

    trigger OnAfterGetRecord()
    var
        DetCustLed: Record "Detailed Cust. Ledg. Entry";
        GLset: Record "General Ledger Setup";
        CurrExhRt: Record "Currency Exchange Rate";
        NetCHACY: Decimal;
        Currencies: Record Currency;
    begin
        NetCHACY := 0;
        GLset.Get();
        Currencies.get(GLset."Additional Reporting Currency");
        Clear(DetCustLed);
        DetCustLed.SetRange("Customer No.", Rec."No.");
        if DetCustLed.FindFirst() then
            repeat
                if DetCustLed."Currency Code" = GLset."Additional Reporting Currency" then
                    NetCHACY := NetCHACY + DetCustLed.Amount
                else begin
                    if DetCustLed."Currency Code" = '' then
                        NetCHACY := NetCHACY + CurrExhRt.ExchangeAmtLCYToFCY(DetCustLed."Posting Date", GLset."Additional Reporting Currency", DetCustLed.Amount, Currencies."Currency Factor")
                    else
                        NetCHACY := NetCHACY + CurrExhRt.ExchangeAmtFCYToFCY(DetCustLed."Posting Date", DetCustLed."Currency Code", GLset."Additional Reporting Currency", DetCustLed.Amount);
                end;
            until DetCustLed.Next() = 0;
        Rec."Net Change(ACY)" := NetCHACY;
        Rec.Modify();
    end;
}
