table 90107 "Sales Source"
{
    Caption = 'Sales Source';
    DataClassification = ToBeClassified;
    
    fields
    {
        field(1; "Source Code"; Code[20])
        {
            Caption = 'Source Code';
        }
        field(2; "Source Desc"; Text[100])
        {
            Caption = 'Source Desc';
        }
    }
    keys
    {
        key(PK; "Source Code")
        {
            Clustered = true;
        }
    }
}
