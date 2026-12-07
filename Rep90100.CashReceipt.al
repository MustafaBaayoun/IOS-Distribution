report 90100 "Cash Receipt"
{
    ApplicationArea = All;
    Caption = 'Cash Receipt ';
    UsageCategory = Documents;
    DataAccessIntent = ReadOnly;
    DefaultLayout = RDLC;
    UseRequestPage = false;
    //RDLCLayout = 'DefaultLayout.rdl';


    dataset
    {
        dataitem(CashReceipt; "Cash Receipt")
        {

            column(AmountLBP; "Amount LCY") { }
            column(AmountUSD; "Amount FCY") { }
            column(BalanceLCY; "Balance (LCY)") { }
            column(CustomerName; "Customer Name") { }
            column(CustomerNo; "Customer No.") { }
            column(ExchangeRate; "Exchange Rate") { }
            column(PostingDate; "Posting Date") { }
            column(ReceiptNo; "Receipt No.") { }
            column(CompanyName; Company.Name) { }
            column(CompanyVatNo; Company."VAT Registration No.") { }
            column(CompanyImage; Company.Picture) { }
            column(CompanyAddress; Company.Address) { }
            column(TxtAmountLBP; TxtAmountFCY) { }
            column(TXtAmountUSD; TXtAmountLCY) { }

            trigger OnAfterGetRecord()
            var
                GenLedSet: Record "General Ledger Setup";
            begin
                GenLedSet.Get();
                AmountToTxt.InitTextVariable();
                if "Amount FCY" <> 0 then begin
                    AmountToTxt.FormatNoText(ArrayOfText, "Amount FCY", GenLedSet."Additional Reporting Currency");
                    TxtAmountFCY := ArrayOfText[1];
                end;
                if "Amount LCY" <> 0 then begin
                    AmountToTxt.FormatNoText(ArrayOfText, "Amount LCY", GenLedSet."LCY Code");
                    TXtAmountLCY := ArrayOfText[1];
                end;
            end;
        }
    }
    requestpage
    {

    }

    trigger OnPreReport()
    var
    begin
        Company.Get();
        Company.CalcFields(Picture);
        UserSetUp.Get(UserId);


    end;

    var
        Company: Record "Company Information";
        AmountToTxt: Codeunit "Amount To Text";
        TxtAmountFCY: text;
        TXtAmountLCY: Text;
        ArrayOfText: array[2] of Text[250];
        UserSetUp: Record "User Setup";



}
