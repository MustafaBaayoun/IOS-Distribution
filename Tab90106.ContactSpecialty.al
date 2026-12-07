table 90106 "Contact Speciality"
{
    Caption = 'Contact Speciality';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Speciality Code"; Code[20])
        {
            Caption = 'speciality Code';
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
    }
    keys
    {
        key(PK; "Speciality Code")
        {
            Clustered = true;
        }
    }
}
