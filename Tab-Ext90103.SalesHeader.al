tableextension 90103 "SalesHeader" extends "Sales Header"
{
    Caption = 'Sales Header';

    fields
    {
        field(90101; "Paid Amount LCY"; Decimal)
        {
            trigger OnValidate()
            begin
                TestField("Exchange Amount LCY");
                CheckSalesPaidAmount();
            end;
        }
        field(90102; "Paid Amount FCY"; Decimal)
        {
            trigger OnValidate()
            begin
                CheckSalesPaidAmount();
            end;
        }
        field(90103; "Exchange Amount LCY"; Decimal)
        {
            Editable = false;
            trigger OnValidate()
            begin
                CheckSalesPaidAmount();
            end;
        }
        field(90104; "Exchange Amount FCY"; Decimal)
        {
            InitValue = 1;
            Editable = false;
        }
        field(90105; "Remaining Amount LCY"; Decimal)
        {
            Editable = false;
            MinValue = 0;
        }
        field(90106; "Remaining Amount FCY"; Decimal)
        {
            Editable = false;
            MinValue = 0;
        }
        field(90107; "Money Image"; Blob)
        {
            DataClassification = ToBeClassified;
            Subtype = Bitmap;
        }
        field(90108; "Sales Source"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = "Sales Source";
        }
        field(90109; "Completely Delivered"; Boolean)
        {

        }


    }

    procedure CheckSalesPaidAmount()
    var
        CurrencyExchange: Record "Currency Exchange Rate";
        salesLine: Record "Sales Line";
        GenLedgSet: Record "General Ledger Setup";
        AmountIncVatFCY: Decimal;
        AmountIncVatLCY: Decimal;
        Currencies: Record Currency;
        ExchangeRateFound: Boolean;
    begin
        GenLedgSet.Get();
        Currencies.Get(GenLedgSet."Additional Reporting Currency");

        salesLine.Reset();
        salesLine.SetRange("Document Type", Rec."Document Type");
        salesLine.SetRange("Document No.", Rec."No.");
        if not salesLine.FindFirst() then exit;
        salesLine.CalcSums("Amount Including VAT");

        "Exchange Amount LCY" := 1;
        // CurrencyExchange.Reset();
        // CurrencyExchange.SetRange("Currency Code", GenLedgSet."Additional Reporting Currency");
        // if CurrencyExchange.FindLast() then
        //     Rec."Exchange Amount FCY" := CurrencyExchange."Relational Exch. Rate Amount";

        Rec."Exchange Amount FCY" := 1 / CurrencyExchange.ExchangeRate(rec."Posting Date", GenLedgSet."Additional Reporting Currency");
        if Rec."Exchange Amount FCY" = 0 then begin
            Message(StrSubstNo('There is no exchange rate for the currency code %1', GenLedgSet."Additional Reporting Currency"));
            exit;
        end;

        if salesLine."Amount Including VAT" = 0 then exit;


        if rec."Currency Code" <> '' then begin
            if rec."Currency Code" = GenLedgSet."Additional Reporting Currency" then
                AmountIncVatFCY := salesLine."Amount Including VAT"
            else
                AmountIncVatFCY := CurrencyExchange.ApplnExchangeAmtFCYToFCY(Rec."Posting Date", Rec."Currency Code", GenLedgSet."Additional Reporting Currency", salesLine."Amount Including VAT", ExchangeRateFound);
            AmountIncVatLCY := salesLine."Amount Including VAT" * Rec."Exchange Amount FCY"; //CurrencyExchange.ExchangeAmtFCYToLCY("Posting Date", rec."Currency Code", salesLine."Amount Including VAT", CurrencyExchange.GetCurrentCurrencyFactor(rec."Currency Code"));
        end
        else begin
            AmountIncVatFCY := salesLine."Amount Including VAT" / Rec."Exchange Amount FCY"; //CurrencyExchange.ExchangeAmtLCYToFCY("Posting Date", GenLedgSet."Additional Reporting Currency", salesLine."Amount Including VAT", CurrencyExchange.GetCurrentCurrencyFactor(GenLedgSet."Additional Reporting Currency"));
            AmountIncVatLCY := salesLine."Amount Including VAT";
        end;
        if AmountIncVatFCY = 0 then begin
            Message(StrSubstNo('There is no exchange rate for the currency code %1', GenLedgSet."Additional Reporting Currency"));
            exit;
        end;


        "Remaining Amount LCY" := AmountIncVatLCY - "Paid Amount LCY" - ("Paid Amount FCY" * Rec."Exchange Amount FCY"); // (CurrencyExchange.ExchangeAmtFCYToLCY("Posting Date", GenLedgSet."Additional Reporting Currency", "Paid Amount FCY", CurrencyExchange.GetCurrentCurrencyFactor(GenLedgSet."Additional Reporting Currency")));
        "Remaining Amount FCY" := AmountIncVatFCY - "Paid Amount FCY" - ("Paid Amount LCY" / Rec."Exchange Amount FCY"); //(CurrencyExchange.ExchangeAmtLCYToFCY("Posting Date", GenLedgSet."Additional Reporting Currency", "Paid Amount LCY", CurrencyExchange.GetCurrentCurrencyFactor(GenLedgSet."Additional Reporting Currency")));
        "Remaining Amount LCY" := Round("Remaining Amount LCY", 0.001);
        "Remaining Amount FCY" := Round("Remaining Amount FCY", 0.001);


        //     //"Remaining Amount FCY" := (salesline."Amount Including VAT" * "Exchange Amount FCY") - ("Paid Amount LCY") - ("Paid Amount FCY" * "Exchange Amount FCY");Currencies."Currency Factor"

        //     //AmountIncVatLCY := CurrencyExchange.ExchangeAmtFCYToFCY(salesLine."Posting Date", salesLine."Currency Code", GenLedgSet."LCY Code", salesLine."Amount Including VAT"); //salesLine."Amount Including VAT";
        //     if salesLine."Currency Code" <> '' then
        //         AmountIncVatLCY := CurrencyExchange.ExchangeAmtFCYToLCY("Posting Date", "Currency Code", salesLine."Amount Including VAT",Currencies."Currency Factor")
        //     else
        //         AmountIncVatLCY := Salesline."Amount Including VAT";                                                                                                                                                            // AmountIncVatLCY := CurrencyExchange.ExchangeAmtFCYToLCY(salesLine."Posting Date", salesLine."Currency Code", "Amount Including VAT",Currencies."Currency Factor");
        //     AmountIncVatFCY := CurrencyExchange.ExchangeAmtFCYToFCY(salesLine."Posting Date", salesLine."Currency Code", GenLedgSet."Additional Reporting Currency", salesLine."Amount Including VAT");
        //     "Remaining Amount FCY" := AmountIncVatFCY - "Paid Amount FCY" - (CurrencyExchange.ExchangeAmtLCYToFCY(salesLine."Posting Date", GenLedgSet."Additional Reporting Currency", "Paid Amount LCY",Currencies."Currency Factor"));
        //     //"Remaining Amount FCY" := AmountIncVatFCY - "Paid Amount FCY" - (CurrencyExchange.ExchangeAmtFCYToFCY(salesLine."Posting Date", GenLedgSet."LCY Code", GenLedgSet."Additional Reporting Currency", "Paid Amount LCY"));
        //     // if ("Exchange Amount FCY" <> 0) then
        //     //     "Remaining Amount LCY" := salesline."Amount Including VAT" - ("Paid Amount LCY" /"Exchange Amount FCY" ) - ("Paid Amount LCY" / "Exchange Amount LCY")
        //     // else
        //     //     "Remaining Amount FCY" := salesline."Amount Including VAT" - ("Paid Amount FCY" / "Exchange Amount FCY");
        //    // "Remaining Amount LCY" := AmountIncVatLCY - "Paid Amount LCY" - (CurrencyExchange.ExchangeAmtFCYToFCY(salesLine."Posting Date", GenLedgSet."Additional Reporting Currency", GenLedgSet."LCY Code", "Paid Amount FCY"));
        //     "Remaining Amount LCY":=AmountIncVatLCY-"Paid Amount LCY"-(CurrencyExchange.ExchangeAmtFCYToLCY("Posting Date",GenLedgSet."Additional Reporting Currency","Paid Amount FCY","Currency Factor"));



    end;

    trigger OnInsert()
    var
        UserSetup: Record "User Setup";
        salesreceivablesSetup: Record "Sales & Receivables Setup";
    begin
        UserSetup.Get(UserId);
        salesreceivablesSetup.Get();
        if UserSetup."Defualt Location" <> '' then begin
            if "Document Type" = "Document Type"::Invoice then
                Rec.Validate("Location Code", UserSetup."Defualt Location")
            else
                Rec.Validate("Location Code", salesreceivablesSetup."Default Sales Location");
            Rec.Validate("Salesperson Code", UserSetup."Salespers./Purch. Code");

        end;
    end;


    var
        PaidAmountErr: Label 'Paid Amount should be less or equal to Sales Header Amount Including VAT %1', Comment = '%1 = Amount Including VAT';

}