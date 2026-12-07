page 90101 CustomerTrackingCard
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Customer Tracking";
    Caption = 'Customer Tracking Card';

    layout
    {

        area(Content)
        {

            group(General)
            {
                field("Contact No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    Caption = 'Contact No.';

                    trigger OnValidate()
                    var
                        CustTracking: Record "Customer Tracking";
                        Busnissrelation: Record "Contact Business Relation";
                        Customers: Record Customer;
                    begin

                        CurrPage.Update(true);
                        GeolocationTable.Init();
                        GeolocationTable.ID := System.CreateGuid();
                        GeolocationTable.Validate(Longitude, Longitude);
                        GeolocationTable.Validate(Latitude, Latitude);
                        GeolocationTable.Insert(true);
                        Rec."Tracking Opening Location" := GeolocationTable.ID;
                        if Rec."Related Sales Document" <> '' then begin
                            Clear(SalesHeader);
                            SalesHeader.SetRange("No.", Rec."Related Sales Document");
                            SalesHeader.FindFirst();
                            SalesHeader.Delete(true);
                            rec."Related Sales Document" := '';
                        end;
                        Rec.Salesperson := SalesPersonFileter;
                        Rec.Modify();
                        CurrPage.Update(True);
                        CustTracking.Reset();
                        CustTracking.SetRange("Customer No.", Rec."Customer No.");
                        CustTracking.SetFilter("Entry No.", '<>%1', Rec."Entry No.");
                        CustTracking.SetRange("Checked in");
                        if CustTracking.FindLast() then begin
                            LastTrackingNo := CustTracking."Entry No.";
                            lastrackingDate := DT2Date(CustTracking."Check in Date");
                            ShowLastTracking := true;
                        end;
                        Busnissrelation.Reset();
                        Busnissrelation.SetRange("Contact No.", Rec."Customer No.");
                        Busnissrelation.SetRange("Link to Table", Busnissrelation."Link to Table"::Customer);
                        if Busnissrelation.FindFirst() then begin
                            CustNo := Busnissrelation."No.";
                            isCustomer := true;
                            Customers.get(Busnissrelation."No.");
                            Customers.CalcFields("Balance Due", Balance);
                            CustDueBalance := Customers."Balance Due";
                            CustBalance := Customers.Balance;

                        end;
                        CurrPage.Update(true);
                    end;


                    trigger OnLookup(var Text: Text): Boolean
                    var
                        UserSetup: Record "User Setup";
                        Contacts: Record Contact;

                    begin
                        if not UserSetup.Get(UserId) then
                            Error('User Setup not found for current user.');

                        if UserSetup."Salespers./Purch. Code" <> '' then
                            Contacts.SetFilter("Salesperson Code", UserSetup."Salespers./Purch. Code");

                        if Page.RunModal(Page::"Contact List", Contacts) = Action::LookupOK then begin
                            Text := Contacts."No.";
                            exit(true);
                        end;

                        exit(false);
                    end;

                }
                field("Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    Caption = 'Contact Name.';

                }
                field("Check in"; Rec."Checked in")
                {
                    ApplicationArea = all;
                    Caption = 'Check In';
                    trigger OnValidate()
                    begin

                        //Geolocation.SetHighAccuracy(true);
                        // Geolocation.GetGeolocation(Latitude, Longitude);
                        Location.RequestLocationAsync();
                        //Rec.TestField("Check in Date");
                        GeolocationTable.Init();
                        GeolocationTable.ID := System.CreateGuid();
                        GeolocationTable.Longitude := Longitude;
                        GeolocationTable.Latitude := Latitude;
                        if (Longitude <> 0) And (Latitude <> 0) then
                            GeolocationTable.Insert();
                        Rec."Tracking Closing Location" := GeolocationTable.ID;
                        Rec.Modify();
                    end;
                }
                field("Check in Date"; Rec."Check in Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field("Check in Location"; ShowOnMap)
                {
                    ApplicationArea = All;
                    ShowCaption = false;
                    Style = StrongAccent;
                    StyleExpr = true;
                    trigger OnDrillDown()
                    var
                    begin
                        GeolocationTable.Get(Rec."Tracking Opening Location");
                        OnlineMapManagment.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTable.GetPosition());
                    end;
                }

                field("Check out"; Rec."Checked out")
                {
                    ApplicationArea = all;
                    Caption = 'Check Out';
                    trigger OnValidate()
                    begin

                        // Geolocation.SetHighAccuracy(true);
                        // Geolocation.GetGeolocation(Latitude, Longitude);
                        Location.RequestLocationAsync();
                        Rec.TestField("Check in Date");
                        GeolocationTable.Init();
                        GeolocationTable.ID := System.CreateGuid();
                        GeolocationTable.Longitude := Longitude;
                        GeolocationTable.Latitude := Latitude;
                        if (Longitude <> 0) And (Latitude <> 0) then
                            GeolocationTable.Insert();
                        Rec."Tracking Closing Location" := GeolocationTable.ID;
                        Rec.Modify();
                    end;
                }
                field("Check out Date"; Rec."Check out Date")
                {
                    Editable = false;
                    ApplicationArea = All;
                }
                field("Check Out Location"; ShowOnMap)
                {
                    ApplicationArea = All;
                    ShowCaption = false;
                    Style = StrongAccent;
                    StyleExpr = true;

                    trigger OnDrillDown()
                    var

                    begin
                        GeolocationTable.Get(Rec."Tracking Closing Location");
                        OnlineMapManagment.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTable.GetPosition());
                    end;

                }
            }
            group(Additionl)
            {
                Caption = 'Additional Information';
                field("Related Sales Document"; Rec."Related Sales Document")
                {
                    ApplicationArea = all;
                    ShowCaption = false;
                    Style = StrongAccent;
                    StyleExpr = true;
                    Editable = false;
                    trigger OnDrillDown()
                    var
                        SalesHeaders: Record "Sales Header";

                    begin
                        SalesHeaders.SetRange("No.", Rec."Related Sales Document");
                        SalesHeaders.FindFirst();
                        case
                            SalesHeaders."Document Type" of
                            "Sales Document Type"::Invoice:
                                Page.Run(Page::"Sales Invoice", SalesHeaders);
                            "Sales Document Type"::Order:
                                Page.Run(Page::"Sales Order");
                            "Sales Document Type"::"Return Order":
                                Page.Run(Page::"Sales Return Order");
                        end;
                    end;

                }
                field(lastrackingDate; lastrackingDate)
                {
                    Caption = 'Last Visit Date';
                    Editable = false;
                    Style = StrongAccent;
                    ApplicationArea = all;
                    trigger OnDrillDown()
                    var
                        custTracking: Record "Customer Tracking";
                    begin
                        //custTracking.SetRange("Entry No.",LastTrackingNo);
                        custTracking.Get(LastTrackingNo);
                        Page.Run(90101, custTracking);
                    end;

                }
                field(CustDueBalance; CustDueBalance)
                {
                    ApplicationArea = all;
                    Editable = false;
                    Caption = 'Due Balance';
                }
                field(CustBalance; CustBalance)
                {
                    ApplicationArea = all;
                    Editable = false;
                    Caption = 'Balance';
                }
            }


        }
    }

    actions
    {
        area(Processing)
        {

            action("Create Sales Order")
            {
                ApplicationArea = All;
                image = Sales;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                begin
                    if Not Rec."Checked in" then
                        Error('Please Check in To Create %1', salesheader."Document Type"::Order);

                    if SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Related Sales Document") then
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 1, Rec."Entry No.", false)
                    else begin
                        if (SalesHeader.Get(SalesHeader."Document Type"::"Return Order", Rec."Related Sales Document")) Or (SalesHeader.Get(SalesHeader."Document Type"::Invoice, Rec."Related Sales Document")) then
                            SalesHeader.Delete(true);
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 1, Rec."Entry No.", true);
                    end;
                end;
            }
            action("Create Sales Invoice")
            {
                ApplicationArea = All;
                Image = SalesInvoice;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                begin
                    if Not Rec."Checked in" then
                        Error('Please Check in To Create %1', salesheader."Document Type"::Order);

                    if SalesHeader.Get(SalesHeader."Document Type"::Invoice, Rec."Related Sales Document") then
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 2, Rec."Entry No.", false)
                    else begin
                        if (SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Related Sales Document")) Or (SalesHeader.Get(SalesHeader."Document Type"::"Return Order", Rec."Related Sales Document")) then
                            SalesHeader.Delete(true);
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 2, Rec."Entry No.", true);
                    end;
                end;
            }
            action("Create Sales Ret-Ord")
            {
                ApplicationArea = All;
                Image = SalesCreditMemo;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                begin
                    if Not Rec."Checked in" then
                        Error('Please Check in To Create %1', salesheader."Document Type"::Order);

                    if SalesHeader.Get(SalesHeader."Document Type"::"Return Order", Rec."Related Sales Document") then
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 5, Rec."Entry No.", false)
                    else begin
                        if (SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Related Sales Document")) Or (SalesHeader.Get(SalesHeader."Document Type"::Invoice, Rec."Related Sales Document")) then
                            SalesHeader.Delete(true);
                        SalesUtil.CreateSalesDocument(Rec."Customer No.", 5, Rec."Entry No.", true);
                    end;
                end;
            }
            action("Post-SalesInv")
            {
                ApplicationArea = All;
                Image = PostedOrder;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PstdSalesInvoice: Record "Sales Invoice Header";
                    NoPstMessage: Label 'No Posted Sales Invoices Found For %1';
                    NotCust: Label '%1 is not A Customer';
                begin
                    if not isCustomer then
                        Error(NotCust, Rec."Customer Name");
                    PstdSalesInvoice.Reset();
                    PstdSalesInvoice.SetRange("Posting Date", 0D, Today);
                    PstdSalesInvoice.SetRange("Sell-to Customer No.", CustNo);
                    if PstdSalesInvoice.FindLast() then
                        Page.Run(Page::"Posted Sales Invoice", PstdSalesInvoice)
                    else
                        Message(NoPstMessage, Rec."Customer Name");
                end;
            }
            action("Post-SalesCM")
            {
                ApplicationArea = All;
                Image = PostedCreditMemo;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    PstdSalesCM: Record "Sales Cr.Memo Header";
                    NoPstMessage: Label 'No Posted Sales Credit Memos Found For %1';
                    NotCust: Label '%1 is not A Customer';
                begin
                    if not isCustomer then
                        Error(NotCust, Rec."Customer Name");
                    PstdSalesCM.Reset();
                    PstdSalesCM.SetRange("Posting Date", 0D, Today);
                    PstdSalesCM.SetRange("Sell-to Customer No.", CustNo);
                    if PstdSalesCM.FindLast() then
                        Page.Run(Page::"Posted Sales Credit Memo", PstdSalesCM)
                    else
                        Message(NoPstMessage, Rec."Customer Name");
                end;
            }


        }

        area(Navigation)
        {

            action("Customer Physical Count")
            {
                ApplicationArea = All;
                image = PhysicalInventory;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    CustomerPhysicalCount: Page "Customer Physical Count";
                    CustomerPhysicalCountRec: Record "Customer Physical Count";
                begin
                    if not isCustomer then
                        Error('This Contact is Not a Customer ');
                    if Customer.Get(CustNo) then begin
                        CustomerPhysicalCountRec.SetFilter("Customer No.", '=%1', Customer."No.");
                        CustomerPhysicalCount.SetTableView(CustomerPhysicalCountRec);
                        CustomerPhysicalCount.RunModal();
                    end;

                end;
            }
            action("WhatsApp Location")
            {
                ApplicationArea = All;
                image = Map;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                var
                    WhatsAppLocation: Record "WhatsApp Customer Location";

                begin
                    if Rec."Customer No." = '' then
                        Error('Please Fill Contact No.');
                    if Not WhatsAppLocation.Get(Rec."Entry No.") then begin
                        WhatsAppLocation.Init();
                        WhatsAppLocation."Entry No" := Rec."Entry No.";
                        WhatsAppLocation."Customer No" := Rec."Customer No.";
                        WhatsAppLocation.Insert();
                    end;
                    Clear(WhatsAppLocation);
                    WhatsAppLocation.SetRange("Entry No", Rec."Entry No.");
                    Page.Run(90103, WhatsAppLocation);


                end;

            }
            action("Ready Items")
            {
                ApplicationArea = All;
                image = ItemAvailability;
                Promoted = true;
                PromotedIsBig = true;
                RunObject = page "InStock Items";
                trigger OnAction()
                begin

                end;
            }
        }

    }
    trigger OnOpenPage()
    var
        BusRelTable: Record "Contact Business Relation";
    begin
        SalesPersonFileter := '*';
        if Location.IsAvailable() then begin
            Location := Location.Create();
            LocationAvailable := true;
        end;
        LocationOptions := LocationOptions.LocationOptions();
        LocationOptions.EnableHighAccuracy;//for on prem
        Location.RequestLocationAsync();
        Userset.Get(UserId);
        if Userset."Salespers./Purch. Code" <> '' then
            SalesPersonFileter := Userset."Salespers./Purch. Code";
        if Rec."Customer No." <> '' then begin
            BusRelTable.Reset();
            BusRelTable.SetRange("Contact No.", Rec."Customer No.");
            BusRelTable.SetRange("Link to Table", BusRelTable."Link to Table"::Customer);
            if BusRelTable.FindFirst() then begin
                Customer.get(BusRelTable."No.");
                isCustomer := true;
                CustNo := Customer."No.";
            end;
        end;

    end;

    trigger Location::LocationChanged(Location: DotNet Location)
    begin

        if Location.Status = 0 then begin

            Latitude := Location.Coordinate.Latitude;
            Longitude := Location.Coordinate.Longitude;
            //Message('longitude %1 , latitude %2', Latitude, Longitude);
        end
        else
            Message('Position not available');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
    begin
        if Rec."Checked in" then
            if Not Rec."Checked out" then
                if noT Confirm('Are You Sure You Want to Exit Tracking %1 Without Cheking out', false, Rec."Entry No.") then
                    EXIT(FALSE)
    end;



    var
        SalesUtil: Codeunit "Sales Utilties";
        SalesHeader: Record "Sales Header";
        Geolocation: Codeunit Geolocation;
        ShowOnMap: Label 'Show On Map';
        OnlineMapManagment: Codeunit "Online Map Management";
        GeolocationTable: Record Geolocation;
        Latitude: Decimal;
        Longitude: Decimal;
        Msg: Label 'Latitude is %1.\Longitude is %2.';
        Position: Guid;
        SalesPersonFileter: Code[10];
        UserSet: Record "User Setup";
        LastTrackingNo: Integer;
        lastrackingDate: Date;
        ShowLastTracking: Boolean;
        isCustomer: Boolean;
        CustDueBalance: Decimal;
        CustBalance: Decimal;
        CustNo: Code[20];
        Customer: Record Customer;
        [RunOnClient]
        [WithEvents]
        Location: DotNet LocationProvider;
        LocationAvailable: Boolean;
        LocationOptions: DotNet UT_LocationOptions;


}
