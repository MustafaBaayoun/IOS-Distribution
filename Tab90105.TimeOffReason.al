table 90105 "Time Off Reason"
{
    Caption = 'Time Off Reason';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Reason Code"; Code[20])
        {
            Caption = 'Reason Code';
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
    }
    keys
    {
        key(PK; "Reason Code")
        {
            Clustered = true;
        }
    }
}
