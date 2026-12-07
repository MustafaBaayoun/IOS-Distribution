pageextension 90113 salesReturnOrder extends "Sales Return Order"
{
    layout
    {
        addlast(General)
        {
            field("Reason Code"; Rec."Reason Code")
            {
                ApplicationArea = all;
            }

        }
        addbefore("Sell-to Address")
        {
            field("Ship-to Code"; Rec."Ship-to Code")
            {
                Caption = 'Ship-From Code';
                ApplicationArea = all;
                trigger OnValidate()
                var
                    shiptoAddress: Record "Ship-to Address";
                begin
                    if Rec."Ship-to Code" <> '' then
                        if shiptoAddress.Get(Rec."Sell-to Customer No.", Rec."Ship-to Code") then
                            Rec.Validate(Rec."ship-to Address 2", shiptoAddress.Code);
                end;

            }
        }
        modify("Invoice Details")
        {
            Visible = Visible;
        }
        modify("Shipping and Billing")
        {
            Visible = Visible;
        }
        modify("Foreign Trade")
        {
            Visible = Visible;
        }
        addafter(SalesLines)
        {
            group("Paid Amount")
            {
                grid(MyGrid)
                {
                    GridLayout = Columns;

                    group("Paid Amounts")
                    {
                        field("Paid Amount LCY"; Rec."Paid Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Paid Amount ' + LCYLable;
                        }
                        field("Paid Amount FCY"; Rec."Paid Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Paid Amount ' + FCYLable;
                        }
                    }
                    group("Remaining Amounts")
                    {
                        field("Remaining Amount LCY"; Rec."Remaining Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Remaining Amount ' + LCYLable;
                        }
                        field("Remaining Amount FCY"; Rec."Remaining Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Remaining Amount ' + FCYLable;
                        }
                    }
                    group("Exchange Amounts")
                    {
                        field("Exchange Amount LCY"; Rec."Exchange Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Exchange Amount ' + LCYLable;
                        }
                        field("Exchange Amount FCY"; Rec."Exchange Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Exchange Amount ' + FCYLable;
                        }
                    }
                }

            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
        GenLedSet: Record "General Ledger Setup";
    begin
        Editable := true;
        Visible := true;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            Editable := false;
            Visible := false;
        end;
        GenLedSet.Get();
        FCYLable := GenLedSet."Additional Reporting Currency";
        LCYLable := GenLedSet."LCY Code";

    end;

    trigger OnAfterGetRecord()
    begin
        rec.CheckSalesPaidAmount();
    end;

    var
        Visible: Boolean;
        Editable: Boolean;
        FCYLable: Text;
        LCYLable: Text;
}
