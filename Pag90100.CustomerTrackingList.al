page 90100 "Customer Tracking List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Customer Tracking";
    Caption = 'Customer Tracking';
    CardPageId = 90101;
    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Contact No."; Rec."Customer No.")
                {
                    ApplicationArea = ALL;
                    Caption = 'Contact No.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    Caption = 'Contact Name';
                }
                field(Salesperson; Rec.Salesperson)
                {
                    ApplicationArea = all;
                }
                field(Duration; Rec.Duration)
                {
                    ApplicationArea = all;

                }
                field("Sales Order Exists"; Rec."Sales Order Exists")
                {
                    ApplicationArea = all;
                }

                field("Created Date"; Rec."Created Date")
                {
                    ApplicationArea = All;
                }


            }

        }


    }
    actions
    {
        area(Processing)
        {
            action("Starting Location")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedIsBig = true;
                trigger OnAction()
                begin

                end;
            }
            action("Endig Location")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    GeolocationTable.Get(Rec."Tracking Closing Location");
                    OnlineMapManagment.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTable.GetPosition());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.get(UserId);
        if UserSetup."Is HandHeld" then begin
            Rec.SetFilter(Salesperson, UserSetup."Salespers./Purch. Code");


        end;


    end;

    var

        OnlineMapManagment: Codeunit "Online Map Management";
        GeolocationTable: Record Geolocation;

}