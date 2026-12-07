pageextension 90132 "Salesperson/Purchaser Card ext" extends "Salesperson/Purchaser Card"
{
    layout
    {
        addafter("Commission %")
        {
            field(Target; Rec.Target)
            {
                ApplicationArea = All;
                Caption = 'Taget';
            }
            field("Main Geolocation Id"; Rec."Main Geolocation Id")
            {
                ApplicationArea = all;
                Caption = 'Geolocation Id';
            }
        }
    }
}
