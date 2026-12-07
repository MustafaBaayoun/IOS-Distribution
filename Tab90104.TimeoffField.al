table 90104 "Time-off Field"
{
    Caption = 'Time-off Field';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No. "; Integer)
        {
            Caption = 'Entry No. ';
            AutoIncrement = true;
        }
        field(2; "Employee ID"; Code[50])
        {
            Caption = 'Employee ID';


        }

        field(4; Reason; Code[20])
        {
            Caption = 'Reason';
            TableRelation = "Time Off Reason"."Reason Code";

        }
        field(5; "Time Off"; Enum "Time-Off Periods")
        {
            Caption = 'Time Off';
            trigger OnValidate()
            var
                user: Record "User Setup";
            begin
                user.Get(UserId);
                "Employee ID" := user."User ID";
                "Requested date" := Today;
                "Requested Time" := time;

            end;
        }

        field(6; "Denied By"; Code[50])
        {
            Caption = 'Denied By';
            TableRelation = User."User Name";
        }
        field(7; "Requested date"; Date)
        {
            Caption = 'Requested date';
        }
        field(8; "Requested Time"; Time)
        {
            Caption = 'Requested Time';
        }
        field(9; "Denied Time"; Time)
        {
            Caption = 'Denied Time';

        }
        field(3; Denied; Boolean)
        {
            Caption = 'Denied';
            InitValue = false;
            trigger OnValidate()
            var
                user: Record "User Setup";
            begin
                user.Get(UserId);
                if user."Is HandHeld" then
                    Error(Text0001);
                "Denied By" := user."User ID";
                "Denied Time" := time;
            end;
        }
    }
    keys
    {
        key(PK; "Entry No. ")
        {
            Clustered = true;
        }
    }
    var
        Text0001: Label 'You are not allowed to Deny Requests';
}
