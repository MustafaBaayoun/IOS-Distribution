table 90103 "WhatsApp Customer Location"
{
    Caption = 'WhatsApp Customer Location';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No"; Integer)
        {
            Caption = 'Entry No';
            AutoIncrement = true;
        }
        field(2; "Whatspp URL"; Text[100])
        {
            Caption = 'Whatspp URL';
        }
        field(3; "Customer No"; Code[20])
        {
            Caption = 'Customer No';
        }
        field(4; Latitude; Decimal)
        {
            Caption = 'Latitude';
        }
        field(5; Longitude; Decimal)
        {
            Caption = 'Longitude';
        }
    }
    keys
    {
        key(PK; "Entry No")
        {
            Clustered = true;
        }
    }
}
