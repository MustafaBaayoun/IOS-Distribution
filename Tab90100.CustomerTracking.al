table 90100 "Customer Tracking"
{
    Caption = 'Customer Tracking';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }
        field(2; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Contact."No.";
            // trigger OnLookup()
            // var
            //     UserSetup: Record "User Setup";
            //     Contacts: Record Contact;
            //     ContactList: page "Contact List";
            // begin
            //     Clear(ContactList);

            //     UserSetup.Get(UserId);
            //     Message(UserSetup."Salespers./Purch. Code");
            //     if UserSetup."Salespers./Purch. Code" <> '' then
            //         Contacts.SetRange("Salesperson Code", UserSetup."Salespers./Purch. Code");
            //     ContactList.SetTableView(Contacts);
            //     if ContactList.RunModal() = Action::OK then
            //         ContactList.GetRecord(Contacts);
            // end;

            trigger OnValidate()
            var

                Customer: Record Customer;
                Contacts: Record Contact;
            begin
                Contacts.Get(Rec."Customer No.");
                Customer.SetFilter("Primary Contact No.", Rec."Customer No.");
                if Customer.FindFirst() then
                    Rec.Validate("Customer Name", Customer.Name)
                else
                    Rec.Validate("Customer Name", Contacts.Name);
                "Created Date" := Today;
            end;


        }
        field(3; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';

        }
        field(4; "Salesperson"; Code[20])
        {
            Caption = 'Salesperson Code';

        }
        field(5; "Checked in"; Boolean)
        {
            Caption = 'Checked-in';
            trigger OnValidate()
            var
            begin
                Rec.TestField("Customer No.");
                Rec.TestField("Customer Name");
                if Rec."Checked in" then
                    "Check in Date" := CalCurrDateTime(Today, Time)
                else begin
                    If Rec."Checked out" then
                        Error('Please Click the Check out First');
                    "Check in Date" := CalCurrDateTime(0D, 0T);
                end;


                Rec.Modify();
            end;
        }
        field(6; "Check in Date"; DateTime)
        {
            Caption = 'Check in Date';
        }

        field(7; "Checked out"; Boolean)
        {
            Caption = 'Checked-Out';
            trigger OnValidate()
            begin
                Rec.TestField("Checked in", true);
                if Rec."Checked out" then
                    Rec.Validate("Check out Date", CalCurrDateTime(Today, Time))
                else begin
                    "Check out Date" := CalCurrDateTime(0D, 0T);
                    Duration := '';
                end;
            end;
        }
        field(8; "Check out Date"; DateTime)
        {
            Caption = 'Check Out Date';
            trigger OnValidate()
            begin
                Rec.Duration := Format(TrackingDuration());

            end;
        }
        field(9; "Related Sales Document"; code[20])
        {
            trigger OnValidate()
            var

            begin
                Rec."Sales Order Exists" := true;
            end;
        }
        field(10; "Tracking Opening Location"; guid)
        {

        }
        field(11; "Tracking Closing Location"; Guid)
        {

        }
        field(12; Duration; Text[200])
        {

        }
        field(13; "Created Date"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(14; "Sales Order Exists"; Boolean)
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;

        }
    }
    local procedure CalCurrDateTime(date: Date; time: Time) DateTime: DateTime
    begin
        exit(CreateDateTime(date, time))
    end;

    local procedure TrackingDuration(): Duration
    var
        dur: Duration;
    begin
        dur := Rec."Check out Date" - Rec."Check in Date";
        exit(dur)
    end;


}
