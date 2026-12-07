tableextension 90100 "User Setup Ext" extends "User Setup"
{
    fields
    {
        field(55100; "Defualt Location"; Code[10])
        {
            Caption = 'Defualt Location';
            DataClassification = ToBeClassified;
            TableRelation = Location.Code;

        }
        field(55101; "Is HandHeld"; Boolean)
        {
            Caption = 'Hand Held User';
            DataClassification = ToBeClassified;
        }

        field(55102; "Cash LBP Bank"; Code[20])
        {
            TableRelation = "Bank Account";
        }
        field(55103; "Cash USD Bank"; Code[20])
        {
            TableRelation = "Bank Account";
        }
        field(55104; "Block Warehouse Act"; Boolean)
        {
            Caption = 'Block Change Warehouse Activities';
            DataClassification = ToBeClassified;
        }
        field(55105; "Main Geolocation Id"; Guid)
        {
            DataClassification = ToBeClassified;
            TableRelation = Geolocation.ID;
        }



    }
}
