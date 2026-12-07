tableextension 90102 "Customer Ext" extends Customer
{
    fields
    {
        field(90100; "Geolocation"; Guid)
        {

        }
        field(90101; "Whats app Geolocation"; Guid) { }


        field(90104; "Sales Cycle Day"; Enum "Week Days")
        {
            ValuesAllowed = 1, 2, 3, 4, 5, 6, 7;

        }
        field(90105; "Last Sales Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = max("Cust. Ledger Entry"."Posting Date" where(
            "Customer No." = field("No."),
            "Document Type" = const("Gen. Journal Document Type"::Invoice)));
        }
        field(90106; "Long Name"; Text[200])
        {

        }
        field(90107; Order; Integer)
        { }
        field(90108; "Sales Cycle Week"; Enum "Week Days")
        {
            ValuesAllowed = 8, 9, 10, 11;
            trigger OnValidate()
            var
                Customers: Record Customer;
            begin
                Customers.Reset();
                Customers.SetRange("Sales Cycle Day", Rec."Sales Cycle Day");
                Customers.SetRange("Sales Cycle Week", Rec."Sales Cycle Week");
                //if Rec.Order=0 then
                Rec.Order := Customers.Count() + 1;
                Rec.Modify();

            end;

        }
        field(90109; "Net Change(ACY)"; Decimal)
        {
            AutoFormatType = 1;
            Caption = 'Net Change(ACY)';
            Editable = false;
        }
        field(90110; Channel; Code[20])
        {
            Caption = 'Channel';
            DataClassification = ToBeClassified;
            //TableRelation = "PSI Channel" where("Channel No." = field(Channel));
        }
        field(90111; Speciallty; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Contact Speciality"."Speciality Code";
        }

    }
}
