pageextension 90104 "Customer Card" extends "Customer Card"
{
    layout
    {
        addafter(Name)
        {
            field("Long Name"; Rec."Long Name")
            {
                ApplicationArea = all;
            }
            field(Channel; Rec.Channel)
            {
                ApplicationArea = All;
                Caption = 'Channel';
                ToolTip = 'Specifies the channel of the customer.';
            }

        }
        modify("Post Code")
        {
            ApplicationArea = All;
            Caption = 'Area';
            ToolTip = 'Specifies the area of the customer.';
        }
        modify(County)
        {
            ApplicationArea = All;
            Caption = 'Kadaa';
        }

        modify(ContactDetails)
        {
            Visible = Visible;
        }
        modify(Invoicing)
        {
            Visible = Visible;
        }
        modify(Payments)
        {
            Visible = Visible;
        }
        modify(Statistics)
        {
            Visible = Visible;
        }
        modify(Shipping)
        {
            Visible = Visible;
        }
        modify(ShowMap)
        {
            trigger OnDrillDown()
            var
                OnlinMapManagement: Codeunit "Online Map Management";
                GeolocationTble: Record Geolocation;
            begin

                if GeolocationTble.Get(Rec.Geolocation) then
                    OnlinMapManagement.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTble.GetPosition())



            end;
        }
        addafter(ShowMap)
        {
            field(GetLoc; GetLoc)
            {
                ApplicationArea = all;
                Editable = false;
                ShowCaption = false;
                Style = StrongAccent;
                StyleExpr = true;
                Visible = not HasGeoLocation;
                Caption = 'Get Address';
                trigger OnDrillDown()
                var
                    GeoLocationTble: Record Geolocation;
                    apiresults: text;
                begin

                    Location.RequestLocationAsync();
                    if not HasGeoLocation then begin
                        GeoLocationTble.Init();
                        GeoLocationTble.ID := CreateGuid();
                        GeoLocationTble.Validate(Latitude, Latitude);
                        GeoLocationTble.Validate(Longitude, Longtude);
                        GeoLocationTble.Insert();
                        Rec.Validate(GeoLocation, GeoLocationTble.ID);
                        Rec.Modify();
                        currPage.Update();
                    end;
                end;

            }
        }
        addafter(Name)
        {

            field("Last Sales Date"; Rec."Last Sales Date")
            {
                ApplicationArea = All;
            }
        }
        addafter("Balance (LCY)")
        {
            field("Balance (FCY)"; Rec.Balance)
            {
                ApplicationArea = all;
                trigger OnDrillDown()
                begin
                    Rec.OpenCustomerLedgerEntries(false);
                end;
            }
            field("Sales Cycle Day"; Rec."Sales Cycle Day")
            {
                ApplicationArea = all;
            }
            field("Sales Cycle Week"; Rec."Sales Cycle Week")
            {
                ApplicationArea = All;
            }
            field(Order; Rec.Order)
            {
                ApplicationArea = all;
                Caption = 'Customer Daily Route Order';
            }


            field(SOList; SOList)
            {
                ApplicationArea = All;
                ShowCaption = false;
                Style = StrongAccent;
                StyleExpr = true;
                trigger OnDrillDown()
                var
                    SalesOrders: Record "Sales Header";
                begin
                    SalesOrders.Reset();
                    SalesOrders.SetRange("Document Type", SalesOrders."Document Type"::Order);
                    SalesOrders.SetRange("Sell-to Customer No.", Rec."No.");
                    Page.Run(page::"Sales Order List", SalesOrders);
                end;
            }
        }

    }
    actions
    {
        addafter("Report Customer - Balance to Date")
        {
            action("Customer/Item Sales")
            {
                ApplicationArea = all;
                Promoted = true;
                PromotedIsBig = true;
                Image = Report2;
                trigger OnAction()
                var
                    Customers: Record Customer;
                    CustItemSale: Report "Customer/Item Sales";
                begin
                    Clear(Customers);
                    Customers.SetFilter("No.", Rec."No.");
                    CustItemSale.SetTableView(Customers);
                    CustItemSale.Run();
                end;
            }

        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        Visible := true;
        HasGeoLocation := false;
        usersetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Visible := false;
        if GeoTable.Get(Rec.Geolocation) then
            HasGeoLocation := true;
        if Location.IsAvailable() then begin
            Location := Location.Create();
            LocationAvailable := true;
        end;
        LocationOptions := LocationOptions.LocationOptions();
        LocationOptions.EnableHighAccuracy;//for on prem
        Location.RequestLocationAsync();


    end;

    trigger Location::LocationChanged(Location: DotNet Location)
    begin

        if Location.Status = 0 then begin
            Latitude := Location.Coordinate.Latitude;
            Longtude := Location.Coordinate.Longitude;
        end
        else
            Message('Position not available');
    end;

    var
        Visible: Boolean;
        HasGeoLocation: Boolean;
        SOList: Label 'Sales Orders';
        GetLoc: Label 'Get Current Address';
        OnlineMapMang: Codeunit "Online Map Management";
        Longtude: Decimal;
        Latitude: Decimal;
        GeoLocation: Codeunit System.Device.Geolocation;
        GeoTable: Record Geolocation;
        [RunOnClient]
        [WithEvents]
        Location: DotNet LocationProvider;
        LocationAvailable: Boolean;
        LocationOptions: DotNet UT_LocationOptions;
}