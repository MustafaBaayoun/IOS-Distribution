pageextension 90127 "Sales Credit Memo" extends "Sales Credit Memo"
{
    layout
    {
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
    }
}

