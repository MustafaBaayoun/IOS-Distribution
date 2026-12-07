tableextension 90116 "Salesperson/Purchaser  Ext" extends "Salesperson/Purchaser"
{
    fields
    {
        field(90100; Target; Decimal)
        {
            Caption = 'Target';
            DataClassification = ToBeClassified;
        }
        field(90101; "Main Geolocation Id"; Guid)
        {
            DataClassification = ToBeClassified;
            TableRelation = Geolocation.ID;
        }
    }
}
