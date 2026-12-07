tableextension 90101 "Contact Ext" extends Contact
{
    fields
    {
        field(90100; "GeoLocation"; Guid) { }
        field(90101; "Whats app Geolocation"; Guid) { }
        field(90102; "Category"; Code[20])
        {
        }
        field(90103; Order; Integer)
        { }

        field(90104; "Sales Cycle Day"; Enum "Week Days")
        {

            ValuesAllowed = 1, 2, 3, 4, 5, 6, 7;

        }
        field(90105; "Sales Cycle Week"; Enum "Week Days")
        {
            ValuesAllowed = 8, 9, 10, 11;
            trigger OnValidate()
            var
                Contact: Record Contact;
            begin
                Contact.Reset();
                Contact.SetRange("Sales Cycle Day", Rec."Sales Cycle Day");
                Contact.SetRange("Sales Cycle Week", Rec."Sales Cycle Week");
                //if Rec.Order=0 then
                Rec.Order := Contact.Count() + 1;
                Rec.Modify();

            end;

        }
        field(90111; Specialty; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Contact Speciality"."Speciality Code";
        }
        field(90112; "Last Visit Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = max("Customer Tracking"."Created Date" where("Checked out" = const(true)));
        }



    }


    keys
    {
        key(SK; "Sales Cycle Day", "Sales Cycle Week", Order)
        {

        }
    }
    fieldgroups
    {
        addlast(Brick; "Last Visit Date") { }
    }

}
