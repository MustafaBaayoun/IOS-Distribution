pageextension 90109 "Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    Caption = 'Sales & Receivables Setup';
    layout
    {
        addafter("Stockout Warning")
        {
            field("Over-Stock Prevention"; Rec."Over-Stock Prevention")
            {
                ApplicationArea = all;
                ToolTip = 'If this option is enabled, the system will prevent sales orders from being created with a quantity that exceeds the expected available quantity for the item in the specified location.';
            }
        }
        addafter(General)
        {
            group(Extra)
            {

                field("Paid Amount Template"; Rec."Paid Amount Template") { ApplicationArea = all; }
                field("Paid Amount Batch"; Rec."Paid Amount Batch") { ApplicationArea = all; }
                field("Cash Receipt No."; Rec."Cash Receipt No.") { ApplicationArea = all; }

                field("Posted Cash Receipt No."; Rec."Posted Cash Receipt No.") { ApplicationArea = all; }
                field("Default Sales Location"; Rec."Default Sales Location")
                {
                    ApplicationArea = all;


                }
            }
        }
        addlast(content)
        {
            group("API Integration")
            {
                Caption = 'API Integration';

                field("Base URL"; Rec."Base URL")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the base URL of the API';
                }

                field("API Email"; Rec."API Email")
                {
                    ApplicationArea = All;
                }
                field("API Password"; Rec."API Password")
                {
                    ApplicationArea = All;
                }
                field("Auth Path"; Rec."Auth Path")
                {
                    ApplicationArea = All;

                }
                field("Create Shipment Path"; Rec."Create Shipment Path")
                {
                    Caption = 'Create Shipment Path';
                    ApplicationArea = All;

                }
                field("Create Order Path"; Rec."Create Order Path")
                {
                    Caption = 'Create Order Path';
                    ApplicationArea = All;

                }
                field("Download Bill Pdf Path"; Rec."Download Bill Pdf Path")
                {
                    Caption = 'Download Bill Pdf Path';
                    ApplicationArea = All;

                }
                field("Get Warehous Id Path"; Rec."Get Warehous Id Path")
                {
                    ApplicationArea = All;
                }
                field("Get Coutnry Id Path"; Rec."Get Coutnry Id Path")
                {
                    ApplicationArea = All;

                }
                field("Get State Id Path"; Rec."Get State Id Path")
                {
                    ApplicationArea = All;
                }
                field("Get Method Id And Rates"; Rec."Get Method Id And Rates")
                {
                    ApplicationArea = All;
                }
                field("System Shipment Provider"; Rec."System Shipment Provider")
                {
                    ApplicationArea = All;
                }
                field("Default Geolocation Id"; Rec."Default Geolocation Id")
                {
                    ApplicationArea = ALL;
                }


            }
        }

    }
}
