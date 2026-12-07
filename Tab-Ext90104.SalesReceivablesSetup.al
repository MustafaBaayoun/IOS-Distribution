tableextension 90104 "Sales & Receivables Setup" extends "Sales & Receivables Setup"
{
    Caption = 'Sales & Receivables Setup';
    fields
    {

        field(90101; "Paid Amount Template"; Code[10])
        {
            TableRelation = "Gen. Journal Template";
        }
        field(90102; "Paid Amount Batch"; Code[10])
        {
            TableRelation = "Gen. Journal Batch".Name where("Journal Template Name" = field("Paid Amount Template"));
        }
        field(90103; "Cash Receipt No."; Code[20])
        {
            Caption = 'Cash Receipt No.';
            TableRelation = "No. Series";
        }
        field(90104; "Posted Cash Receipt No."; Code[20])
        {
            Caption = 'Posted Cash Receipt No.';
            TableRelation = "No. Series";
        }
        field(90105; "Default Sales Location"; Code[10])
        {
            TableRelation = "Location";
            Caption = 'Default Sales Location';
            DataClassification = ToBeClassified;
        }
        field(90106; "Over-Stock Prevention"; Boolean)
        {

            Caption = 'Over-Stock Prevention';
            DataClassification = ToBeClassified;
        }
        field(90107; "Base URL"; Text[250])
        {
            Caption = 'Base URL';
            DataClassification = OrganizationIdentifiableInformation;

        }
        field(90108; "Auth Path"; Text[250])
        {
            Caption = 'Auth Path';
            DataClassification = SystemMetadata;
        }
        field(90109; "API Email"; Text[80])
        {
            Caption = 'API Email';
            DataClassification = OrganizationIdentifiableInformation;
        }
        field(90110; "API Password"; Text[50])
        {
            Caption = 'API Password';
            ExtendedDatatype = Masked; // Hides the password characters on screen
            DataClassification = OrganizationIdentifiableInformation;
        }
        field(90111; "Cached Token"; Blob)
        {
            Caption = 'Cached Token';
            DataClassification = SystemMetadata;
        }
        field(90112; "Create Shipment Path"; Text[250])
        {
            Caption = 'Create Shipment Path';
            DataClassification = SystemMetadata;
        }
        field(90113; "Create Order Path"; Text[250])
        {
            Caption = 'Create Shipment Path';
            DataClassification = SystemMetadata;
        }
        field(90114; "Download Bill Pdf Path"; Text[250])
        {
            Caption = 'Create Shipment Path';
            DataClassification = SystemMetadata;
        }
        field(90115; "Get Warehous Id Path"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(90116; "Get Coutnry Id Path"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(90117; "Get State Id Path"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(90118; "System Shipment Provider"; Text[250])
        {
            DataClassification = ToBeClassified;

        }
        field(90119; "Get Method Id And Rates"; Text[250])
        {
            DataClassification = ToBeClassified;

        }
        field(90120; "Default Geolocation Id"; Guid)
        {
            DataClassification = ToBeClassified;
            TableRelation = Geolocation.ID;
        }



    }
}