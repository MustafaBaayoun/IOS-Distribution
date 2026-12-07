page 90108 "Customer Daily Routes"
{
    ApplicationArea = All;
    Caption = 'Customer Daily Routes';
    PageType = List;
    SourceTable = Contact;
    UsageCategory = Lists;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Name; Rec.Name)
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Name field.', Comment = '%';
                    trigger OnDrillDown()
                    var
                        CustTracking: Record "Customer Tracking";

                        CustTracking2: Record "Customer Tracking";
                    begin
                        CustTracking.Reset();
                        CustTracking.SetRange("Customer No.", Rec."No.");
                        CustTracking.SetRange("Checked in", false);
                        // CustTracking.SetRange("Check in Date", CreateDateTime(Today, 0T), CreateDateTime(Today, Time));
                        if CustTracking.FindFirst() then
                            Page.Run(90101, CustTracking)
                        else begin
                            CustTracking.SetRange("Checked in", true);
                            CustTracking.SetRange("Check in Date", CreateDateTime(Today, 0T), CreateDateTime(Today, Time));
                            CustTracking.SetRange("Checked out", false);
                            if CustTracking.FindFirst() then
                                Page.Run(90101, CustTracking)
                            else begin
                                CustTracking.Init();
                                CustTracking.Validate("Customer No.", Rec."No.");
                                CustTracking.Insert(true);
                                CustTracking2.Get(CustTracking."Entry No.");
                                Page.Run(90101, CustTracking2);
                            end;
                        end;
                    end;
                }

                field("Sales Cycle Day"; Rec."Sales Cycle Day")
                {

                    Editable = false;
                    ToolTip = 'Specifies the value of the Sales Cycle Day field.', Comment = '%';
                }
                field(LastSalesDate; LastSalesDate)
                {
                    ApplicationArea = all;
                    Editable = false;
                }
                field("Last Visit Date"; Rec."Last Visit Date")
                {
                    ApplicationArea = all;
                    Editable = false;
                }

                field(Order; Rec.Order)
                {
                    ApplicationArea = all;
                    Editable = false;
                }

            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(MoveUp)
            {
                ApplicationArea = all;
                Image = MoveUp;
                Promoted = true;

                trigger OnAction()
                var
                    Contact: Record Contact;
                    OrderNo: Integer;

                begin

                    contact.Reset();
                    Contact.SetCurrentKey("Sales Cycle Day", "Sales Cycle Week", Order);
                    contact.SetRange("Sales Cycle Day", Rec."Sales Cycle Day");
                    contact.SetRange("Sales Cycle Week", Rec."Sales Cycle Week");
                    Contact.SetRange("Salesperson Code", Rec."Salesperson Code");
                    Contact.SetFilter(Order, '<%1', Rec.Order);
                    if Contact.FindLast() then begin
                        OrderNo := Contact.Order;
                        Rec.Order := Contact.Order;
                        Rec.Modify();
                        Contact.Order := OrderNo + 1;
                        Contact.Modify();

                    end;


                end;
            }
            action(MoveDown)
            {
                ApplicationArea = all;
                Image = MoveDown;
                Promoted = true;

                trigger OnAction()
                var
                    Contact: Record Contact;
                    OrderNo: Integer;
                begin
                    OrderNo := Rec.Order;
                    contact.Reset();
                    Contact.SetCurrentKey("Sales Cycle Day", "Sales Cycle Week", Order);
                    contact.SetRange("Sales Cycle Day", Rec."Sales Cycle Day");
                    contact.SetRange("Sales Cycle Week", Rec."Sales Cycle Week");
                    Contact.SetRange("Salesperson Code", Rec."Salesperson Code");
                    Contact.SetFilter(Order, '>%1', Rec.Order);
                    if Contact.FindFirst() then begin
                        Contact.Order := OrderNo;
                        Contact.Modify();
                        Rec.Order := OrderNo + 1;
                        Rec.Modify();
                    end;

                end;
            }
        }
        area(Navigation)
        {
            action(Location)
            {
                ApplicationArea = all;
                Image = Map;
                Promoted = true;

                trigger OnAction()
                var
                    GeolocationTable: Record Geolocation;
                    OnlineMapManagment: Codeunit "Online Map Management";
                begin
                    GeolocationTable.Get(Rec.Geolocation);
                    OnlineMapManagment.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTable.GetPosition());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Customers: Record Customer;
        DayOfWeek: Record Date;
        WeekOfMonth: Record Date;
        UserSetup: Record "User Setup";
        CustTrack: Record "Customer Tracking";
        ContBusRel: Record "Contact Business Relation";
        ContactNo: Code[20];
        Day1: Integer;


    begin
        Rec.SetCurrentKey("Sales Cycle Day", "Sales Cycle Week", Order);
        DayOfWeek.Get(DayOfWeek."Period Type"::Date, Today);
        UserSetup.Get(UserId);

        if UserSetup."Is HandHeld" then
            Rec.SetFilter("Salesperson Code", UserSetup."Salespers./Purch. Code");
        //DaysEnum:= Enum::"Week Days".FromInteger(DayOfWeek."Period No.");

        Rec.SetRange("Sales Cycle Day", DayOfWeek."Period No.");
        Rec.SetRange("Sales Cycle Week", GetWeekNo(Today));
        //Rec.SetRange(Order, 1, Rec.Count);


    end;

    trigger OnAfterGetRecord()
    var
        customer: Record Customer;
        CustTrack: Record "Customer Tracking";
        ContBusRel: Record "Contact Business Relation";

    begin

        ContBusRel.SetRange("Contact No.", Rec."No.");
        ContBusRel.SetRange("Link to Table", ContBusRel."Link to Table"::Customer);
        if ContBusRel.FindFirst() then begin
            customer.get(ContBusRel."No.");
            customer.CalcFields("Last Sales Date");
            LastSalesDate := customer."Last Sales Date";
        end;
        // CustTrack.Reset();
        // CustTrack.SetRange("Customer No.", ContactNo);
        // CustTrack.SetRange("Checked in", true);
        // CustTrack.SetRange("Checked out", true);
        // CustTrack.SetRange("Check in Date", CreateDateTime(Today, 0T), CreateDateTime(Today, Time));
        // if CustTrack.FindFirst() then
        //     HasTracking := true;
    end;

    local procedure GetWeekNo(CDate: Date): Integer
    var
        Day: Integer;
    begin
        Day := Date2DMY(CDate, 1);
        if Day < 1 then
            exit(0);
        case Day of
            1 .. 7:
                exit(8);
            8 .. 14:
                exit(9);
            15 .. 21:
                exit(10);
            else
                exit(11);
        end;
    end;


    var
        DocumentNo: Code[20];
        DocumentType: Integer;
        LastSalesDate: Date;
    // HasTracking: Boolean;

}
