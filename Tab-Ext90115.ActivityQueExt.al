tableextension 90115 ActivityQueExt extends "Activities Cue"
{
    fields
    {
        field(90100; "Today's Visits"; Integer)
        {
            Caption = 'Today''s Visits';
            FieldClass = FlowField;
            CalcFormula = count("Customer Tracking" where("Created Date" = filter('TODAY'),
            Salesperson = field("Sales Person Filter")));
        }
        field(90101; "Week's Visits"; Integer)
        {
            Caption = 'Week''s Visits';
            FieldClass = FlowField;
            CalcFormula = count("Customer Tracking" where(
            "Created Date" = filter('<Cw-1w+1d..cw>'), Salesperson = field("Sales Person Filter")));
        }
        field(90102; "Sales Person Filter"; Text[100])
        {
            FieldClass = FlowFilter;
            TableRelation = "User Setup"."Salespers./Purch. Code";

        }
    }
}
