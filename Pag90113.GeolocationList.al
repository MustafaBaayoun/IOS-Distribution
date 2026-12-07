page 90113 "Geolocation List"
{
    ApplicationArea = All;
    Caption = 'Geolocation List';
    PageType = List;
    SourceTable = Geolocation;
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Loction Name"; Rec."Loction Name")
                {
                    ApplicationArea = All;

                }
                field(Longitude; Rec.Longitude)
                {
                    ApplicationArea = All;
                }
                field(Latitude; Rec.Latitude)
                {
                    ApplicationArea = all;
                }
            }
        }
    }
}
