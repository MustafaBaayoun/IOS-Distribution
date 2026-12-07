table 90102 "Cash Receipt"
{
    Caption = 'Cash Receipt';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Receipt No."; Code[20])
        {
            Caption = 'Receipt No.';
        }
        field(2; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer."No.";
            trigger OnValidate()
            var
                Customers: Record Customer;
                GenLedSetup: Record "General Ledger Setup";
                Currencies: Record Currency;
                ExchRate: Record "Currency Exchange Rate";
            begin
                GenLedSetup.Get;

                "Exchange Rate" := 1 / ExchRate.ExchangeRate(rec."Posting Date", GenLedSetup."Additional Reporting Currency");
                if "Exchange Rate" = 0 then begin
                    Message(StrSubstNo('There is no exchange rate for the currency code %1', GenLedSetup."Additional Reporting Currency"));
                    exit;
                end;

                Customers.Get(Rec."Customer No.");
                //Rec.Init();
                //Rec."Customer No." := Customers."No.";
                "Customer Name" := Customers.Name;
                Rec."Posting Date" := Today;
                Rec."Currecy Code" := Customers."Currency Code";

                // if Rec."Receipt No." = '' then
                //     Rec.Insert(true)
                // else
                //     Rec.Modify(true);
            end;

        }
        field(3; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            Editable = false;
        }
        field(4; "Balance (LCY)"; Decimal)
        {
            AutoFormatType = 1;
            CalcFormula = sum("Detailed Cust. Ledg. Entry"."Amount (LCY)" where("Customer No." = field("Customer No."),
                                                                                 "Initial Entry Global Dim. 1" = field("Global Dimension 1 Filter"),
                                                                                 "Initial Entry Global Dim. 2" = field("Global Dimension 2 Filter"),
                                                                                 "Currency Code" = field("Currency Filter")));
            Caption = 'Customer Balance';
            Editable = false;
            FieldClass = FlowField;
        }

        field(5; "Amount LCY"; Decimal)
        {

        }
        field(6; "Amount FCY"; Decimal)
        {

        }
        field(7; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
        }
        field(8; "Exchange Rate"; Decimal)
        {
            Caption = 'Exchange Rate';
            Editable = false;
        }

        field(9; "Global Dimension 1 Filter"; Code[20])
        {
            CaptionClass = '1,3,1';
            Caption = 'Global Dimension 1 Filter';
            FieldClass = FlowFilter;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(10; "Global Dimension 2 Filter"; Code[20])
        {
            CaptionClass = '1,3,2';
            Caption = 'Global Dimension 2 Filter';
            FieldClass = FlowFilter;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(2));
        }

        field(11; "Currency Filter"; Code[10])
        {
            Caption = 'Currency Filter';
            FieldClass = FlowFilter;
            TableRelation = Currency;
        }
        field(12; Balance; Decimal)
        {
            AutoFormatExpression = Rec."Currecy Code";
            AutoFormatType = 1;
            CalcFormula = sum("Detailed Cust. Ledg. Entry".Amount where("Customer No." = field("Customer No."),
                                                                                 "Initial Entry Global Dim. 1" = field("Global Dimension 1 Filter"),
                                                                                 "Initial Entry Global Dim. 2" = field("Global Dimension 2 Filter"),
                                                                                 "Currency Code" = field("Currency Filter")));
            Editable = false;
            FieldClass = FlowField;
        }
        field(13; "Currecy Code"; Code[10])
        {
            Caption = 'Currency Code';
            TableRelation = Currency;

        }
        field(14; Description; Text[250])
        {
            Caption = 'Description';
        }
        field(15; "Apply-To Entry"; Code[20]) { }

    }
    keys
    {
        key(PK; "Receipt No.")
        {
            Clustered = true;
        }

    }
    trigger OnInsert()
    var
        NoSeriesMang: Codeunit "No. Series";

        SalesRecSetup: Record "Sales & Receivables Setup";
    begin
        SalesRecSetup.Get();
        SalesRecSetup.TestField("Cash Receipt No.");
        if "Receipt No." = '' then
            "Receipt No." := NoSeriesMang.GetNextNo(SalesRecSetup."Cash Receipt No.");

    end;


}
