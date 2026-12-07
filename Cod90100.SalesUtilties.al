codeunit 90100 "Sales Utilties"
{
    procedure CreateSalesDocument(CustomerNo: Code[20]; DocumentType: Integer; EntryNo: Integer; Create: Boolean)
    var
        BusRelTable: Record "Contact Business Relation";
        ContactTable: Record Contact;
        SalesHeader: Record "Sales Header";
        UserSetup: Record "User Setup";
        CurrCustomer: Record Customer;
        SalesLine: Record "Sales Line";
        CustTrack: Record "Customer Tracking";
        SalesRecSet: Record "Sales & Receivables Setup";


    begin
        SalesRecSet.Get();
        UserSetup.Get(UserId);
        ContactTable.Get(CustomerNo);
        if not BusRelTable.FindByContact(BusRelTable."Link to Table"::Customer, ContactTable."No.") then
            Error('This Contact is Not a Customer ');
        BusRelTable.Reset();
        BusRelTable.SetRange("Contact No.", ContactTable."No.");
        BusRelTable.SetRange("Link to Table", BusRelTable."Link to Table"::Customer);
        BusRelTable.FindFirst();
        CurrCustomer.get(BusRelTable."No.");
        if Create then begin
            SalesHeader.Init();
            SalesHeader.Validate("Document Type", DocumentType);
            // SalesHeader.Validate("Document Type",SalesHeader."Document Type"::);
            SalesHeader.Validate("Sell-to Customer No.", BusRelTable."No.");
            SalesHeader.Validate("Bill-to Customer No.", BusRelTable."No.");
            //SalesHeader.Validate("Sell-to Customer Name", CurrCustomer.Name);
            SalesHeader.Insert(true);
            //SalesHeader."Location Code" := UserSetup."Defualt Location";
            if DocumentType = 2 then
                SalesHeader.Validate("Location Code", UserSetup."Defualt Location")
            else
                SalesHeader.Validate("Location Code", SalesRecSet."Default Sales Location");
            SalesHeader.Validate("Document Date", Today);
            SalesHeader.Validate("Salesperson Code", UserSetup."Salespers./Purch. Code");
            SalesHeader.validate("Currency Code", CurrCustomer."Currency Code");
            SalesHeader.Modify(true);
            SalesLine.Init();
            SalesLine.Validate("Document Type", DocumentType);
            SalesLine.Validate("Document No.", SalesHeader."No.");
            SalesLine.Type := SalesLine.Type::Item;
            SalesLine.Validate("Currency Code", CurrCustomer."Currency Code");
            SalesLine.Insert(true);
            CustTrack.Get(EntryNo);
            CustTrack.Validate("Related Sales Document", SalesHeader."No.");
            CustTrack.Modify();
        end;
        case DocumentType of
            1:
                Page.Run(Page::"Sales Order", SalesHeader);
            2:
                Page.Run(page::"Sales Invoice", SalesHeader);
            3:
                Page.Run(page::"Sales Credit Memo", SalesHeader);
            4:
                Page.Run(page::"Blanket Sales Order", SalesHeader);
            5:
                Page.Run(Page::"Sales Return Order", SalesHeader);
        end;

    end;

    //////////////////////////////Post Paid amount in sales doc
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnRunOnBeforeFinalizePosting', '', false, false)]
    local procedure OnRunOnBeforeFinalizePostingSales(var SalesHeader: Record "Sales Header"; var GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line"; GenJnlLineDocNo: Code[20])
    var
        GenLedSet: Record "General Ledger Setup";
        GenJournalLine: Record "Gen. Journal Line";
        customer: Record Customer;
        LineNo: Integer;
        SalesSetup: Record "Sales & Receivables Setup";
        AmountInLBP: Decimal;
        AmountInUSD: Decimal;
        CurrExchRate: Record "Currency Exchange Rate";
        SalesLine: Record "Sales Line";
        Item: Record Item;
        SumPaidAmount: Decimal;
        SumRemaingAmount: Decimal;
        AmountMultiply: Decimal;
        PaymentType: Enum "Gen. Journal Document Type";
        UserSetup: Record "User Setup";
        PaidAmountErr: Label 'Paid Amount should be equal to Sales Header Amount Including VAT %1', Comment = '%1 = Amount Including VAT';
    begin

        if (SalesHeader."Document Type" = SalesHeader."Document Type"::Invoice) or (SalesHeader."Document Type" = SalesHeader."Document Type"::Order) then
            CustomerPayment(SalesHeader."Sell-to Customer No.", SalesHeader."Exchange Amount FCY", SalesHeader."Paid Amount FCY", SalesHeader."Paid Amount LCY", "Gen. Journal Document Type"::Payment, SalesHeader."Posting Date", GenJnlLineDocNo, 1, SalesHeader."No.", '');

        if (SalesHeader."Document Type" = SalesHeader."Document Type"::"Credit Memo") or (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") then
            CustomerPayment(SalesHeader."Sell-to Customer No.", SalesHeader."Exchange Amount FCY", SalesHeader."Paid Amount FCY", SalesHeader."Paid Amount LCY", "Gen. Journal Document Type"::Refund, SalesHeader."Posting Date", GenJnlLineDocNo, -1, SalesHeader."No.", '');

    end;



    procedure CustomerPayment(CustomerNo: Code[20]; ExchangeAmountFCY: decimal; PaidAmountFCY: Decimal; PaidAmountLCY: Decimal; PaymentType: Enum "Gen. Journal Document Type";
                                PostingDate: Date; GenJnlLineDocNo: Code[20]; AmountMultiply: Decimal; CurrDocNo: Code[20]; AppliesToDoc: Code[20])
    var
        GenLedSet: Record "General Ledger Setup";
        GenJournalLine: Record "Gen. Journal Line";
        customer: Record Customer;
        LineNo: Integer;
        SalesSetup: Record "Sales & Receivables Setup";
        SalesLine: Record "Sales Line";
        SumPaidAmount: Decimal;
        UserSetup: Record "User Setup";
        GenJnlPostLine: Codeunit "Gen. Jnl.-Post Line";
        CashRecp: Record "Cash Receipt";
        GournalDesc: Text[250];
        SumPaidAmtLCY: Decimal;
        CurrExchRate: Record "Currency Exchange Rate";
        SalesHeader: Record "Sales Header";
        TotalAmtIncludingVATLCY: Decimal;

    begin

        if (PaidAmountFCY = 0) and (PaidAmountLCY = 0) then
            exit;
        GenLedSet.Get();
        if SalesHeader."Completely Delivered" then
            AppliesToDoc := GenJnlLineDocNo;
        SumPaidAmtLCY := PaidAmountLCY + CurrExchRate.ExchangeAmtFCYToFCY(PostingDate, GenLedSet."Additional Reporting Currency", '', PaidAmountFCY);
        SalesHeader.reset();
        SalesHeader.SetRange("No.", CurrDocNo);
        if SalesHeader.FindFirst() then begin
            SalesHeader.CalcFields("Amount Including VAT");
            TotalAmtIncludingVATLCY := CurrExchRate.ExchangeAmtFCYToFCY(PostingDate, SalesHeader."Currency Code", '', SalesHeader."Amount Including VAT");
            if SalesHeader."Completely Delivered" then
                AppliesToDoc := GenJnlLineDocNo;
            if TotalAmtIncludingVATLCY < SumPaidAmtLCY then
                Error('You Cant Post Paid Amount for Sales Document %1, because Paid Amount is Greater than the Sales Amount Including VAT', CurrDocNo);
        end;

        customer.get(CustomerNo);
        if CashRecp.Get(GenJnlLineDocNo) then
            GournalDesc := CashRecp.Description
        else
            GournalDesc := 'Payment for ' + GenJnlLineDocNo;


        if customer."Currency Code" <> '' then
            SumPaidAmount := PaidAmountFCY + (PaidAmountLCY / ExchangeAmountFCY) //CurrExchRate.ExchangeAmtLCYToFCY(SalesHeader."Posting Date", customer."Currency Code", SalesHeader."Paid Amount LCY", SalesHeader."Currency Factor")
        else
            SumPaidAmount := PaidAmountLCY + (PaidAmountFCY * ExchangeAmountFCY);//CurrExchRate.ExchangeAmtFCYToLCY(SalesHeader."Posting Date", customer."Currency Code", SalesHeader."Paid Amount LCY", SalesHeader."Currency Factor");

        if (SumPaidAmount > 0) then begin

            if ExchangeAmountFCY = 0 then Error('Exchange rate can not be 0');

            UserSetup.Get(UserId);
            UserSetup.TestField("Cash USD Bank");
            UserSetup.TestField("Cash LBP Bank");


            SalesSetup.Get();

            // Customer
            GenJournalLine.INIT();
            GenJournalLine."Posting Date" := PostingDate;
            GenJournalLine."Journal Template Name" := SalesSetup."Paid Amount Template";
            GenJournalLine."Journal Batch Name" := SalesSetup."Paid Amount Batch";
            GenJournalLine."Document Type" := PaymentType;
            GenJournalLine."Document No." := GenJnlLineDocNo;
            GenJournalLine."Description" := GournalDesc;
            LineNo := GetLastGenJournalline(GenJournalLine."Journal Template Name", GenJournalLine."Journal Batch Name") + 10000;
            GenJournalLine."Line No." := LineNo;
            GenJournalLine."Account Type" := GenJournalLine."Account Type"::Customer;
            GenJournalLine.validate("Account No.", CustomerNo);
            GenJournalLine.Validate(Amount, -SumPaidAmount * AmountMultiply);
            GenJournalLine."Source Code" := 'SALES';
            if AppliesToDoc <> '' then begin
                GenJournalLine.Validate("Applies-to Doc. Type", GenJournalLine."Applies-to Doc. Type"::Invoice);
                GenJournalLine.Validate("Applies-to Doc. No.", AppliesToDoc);
            end;
            //GenJournalLine.Insert(true);
            GenJnlPostLine.RunWithCheck(GenJournalLine);

            // "Paid Amount LBP"
            if PaidAmountLCY <> 0 then begin

                GenJournalLine.INIT();
                //GenJournalLine.CopyFromSalesHeader(SalesHeader);
                GenJournalLine."Posting Date" := PostingDate;
                //GenJournalLine."System-Created Entry" := true;
                GenJournalLine."Journal Template Name" := SalesSetup."Paid Amount Template";
                GenJournalLine."Journal Batch Name" := SalesSetup."Paid Amount Batch";
                GenJournalLine."Document Type" := PaymentType;
                GenJournalLine."Document No." := GenJnlLineDocNo;
                GenJournalLine."Description" := GournalDesc;
                LineNo := GetLastGenJournalline(GenJournalLine."Journal Template Name", GenJournalLine."Journal Batch Name") + 10000;
                GenJournalLine."Line No." := LineNo;
                GenJournalLine."Account Type" := GenJournalLine."Account Type"::"Bank Account";
                GenJournalLine.validate("Account No.", UserSetup."Cash LBP Bank");
                GenJournalLine.Validate(Amount, round(PaidAmountLCY * AmountMultiply, 0.01));
                GenJournalLine."Source Code" := 'SALES';
                if AppliesToDoc <> '' then begin
                    GenJournalLine.Validate("Applies-to Doc. Type", GenJournalLine."Applies-to Doc. Type"::Invoice);
                    GenJournalLine.Validate("Applies-to Doc. No.", AppliesToDoc);
                end;
                //GenJournalLine.Insert(true);
                GenJnlPostLine.RunWithCheck(GenJournalLine);
            end;

            //"Paid Amount USD"
            if PaidAmountFCY <> 0 then begin


                GenJournalLine.INIT();
                //GenJournalLine.CopyFromSalesHeader(SalesHeader);
                GenJournalLine."Posting Date" := PostingDate;
                //GenJournalLine."System-Created Entry" := true;
                GenJournalLine."Journal Template Name" := SalesSetup."Paid Amount Template";
                GenJournalLine."Journal Batch Name" := SalesSetup."Paid Amount Batch";
                GenJournalLine."Document Type" := PaymentType;
                GenJournalLine."Document No." := GenJnlLineDocNo;
                GenJournalLine."Description" := GournalDesc;
                LineNo := GetLastGenJournalline(GenJournalLine."Journal Template Name", GenJournalLine."Journal Batch Name") + 10000;
                GenJournalLine."Line No." := LineNo;
                GenJournalLine."Account Type" := GenJournalLine."Account Type"::"Bank Account";
                GenJournalLine.validate("Account No.", UserSetup."Cash USD Bank");
                GenJournalLine.Validate(Amount, round(PaidAmountFCY * AmountMultiply, 0.01));
                GenJournalLine."Source Code" := 'SALES';
                if AppliesToDoc <> '' then begin
                    GenJournalLine.Validate("Applies-to Doc. Type", GenJournalLine."Applies-to Doc. Type"::Invoice);
                    GenJournalLine.Validate("Applies-to Doc. No.", AppliesToDoc);
                end;
                //GenJournalLine.Insert(true);
                GenJnlPostLine.RunWithCheck(GenJournalLine);
            end;


        end;

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Gen. Jnl.-Post", 'OnBeforeCode', '', false, false)]

    local procedure OnBeforeCode(var GenJournalLine: Record "Gen. Journal Line"; var HideDialog: Boolean)
    var
        SalesSetup: Record "Sales & Receivables Setup";

    begin
        SalesSetup.Get();
        if GenJournalLine."Journal Batch Name" = SalesSetup."Paid Amount Batch" then
            HideDialog := true;
    end;

    local procedure GetLastGenJournalline(Template: Code[20]; batch: Code[20]): Integer
    var
        GenJnlline: Record "Gen. Journal Line";
    begin
        GenJnlline.Reset();
        GenJnlline.SetRange("Journal Template Name", Template);
        GenJnlline.SetRange("Journal Batch Name", batch);
        if GenJnlline.FindLast() then
            exit(GenJnlline."Line No.")
        else
            exit(0);
    end;

    [EventSubscriber(ObjectType::Page, Page::"Posted Sales Invoice", OnBeforeSalesInvHeaderPrintRecords, '', false, false)]
    local procedure "Posted Sales Invoice_OnBeforeSalesInvHeaderPrintRecords"(var SalesInvHeader: Record "Sales Invoice Header"; var IsHandled: Boolean)
    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            IsHandled := true;
            SalesInvHeader.PrintRecords(false);
        end;
    end;


    [EventSubscriber(ObjectType::Table, Database::"Sales Cr.Memo Header", OnBeforePrintRecords, '', false, false)]
    local procedure "Sales Cr.Memo Header_OnBeforePrintRecords"(var ReportSelections: Record "Report Selections"; var SalesCrMemoHeader: Record "Sales Cr.Memo Header"; ShowRequestPage: Boolean; var IsHandled: Boolean)
    var

        DocumentSendingProfile: Record "Document Sending Profile";
        DummyReportSelections: Record "Report Selections";
    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            DocumentSendingProfile.TrySendToPrinter(
          DummyReportSelections.Usage::"S.Cr.Memo".AsInteger(), SalesCrMemoHeader, SalesCrMemoHeader.FieldNo("Bill-to Customer No."), false);
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post + Print", OnBeforeOnRun, '', false, false)]
    local procedure "Sales-Post + Print_OnBeforeOnRun"(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
    begin
        salesline.Reset();
        salesline.SetRange("Document Type", SalesHeader."Document Type");
        salesline.SetRange("Document No.", SalesHeader."No.");
        if salesline.FindFirst() then begin
            repeat
                if salesline."Amount Including VAT" = 0 then begin
                    SalesLine.TestField("Line Discount %", 100);
                end;
            until salesline.Next() = 0;
        end;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            if SalesHeader."Paid Amount FCY" + SalesHeader."Paid Amount LCY" = 0 then
                if not Confirm('There is no payments \ Are you sure you want to Post', false) then
                    Error('');
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post + Print", OnAfterGetReport, '', false, false)]
    local procedure "Sales-Post + Print_OnAfterGetReport"(var SalesHeader: Record "Sales Header"; SendReportAsEmail: Boolean)
    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            CustTrack.Reset();
            CustTrack.SetRange(Salesperson, UserSetup."Salespers./Purch. Code");
            CustTrack.SetRange("Created Date", SalesHeader."Posting Date");
            CustTrack.SetRange("Related Sales Document", SalesHeader."No.");
            if CustTrack.FindFirst() then
                if Not CustTrack."Checked out" then begin
                    CustTrack.Validate("Checked out", true);
                    CustTrack.Modify();
                end;



        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post (Yes/No)", OnBeforeConfirmSalesPost, '', false, false)]
    local procedure "Sales-Post (Yes/No)_OnBeforeConfirmSalesPost"(var SalesHeader: Record "Sales Header"; var HideDialog: Boolean; var IsHandled: Boolean; var DefaultOption: Integer; var PostAndSend: Boolean)
    var
        SalesLine: Record "Sales Line";
    begin
        if SalesHeader."Invoice Discount Amount" = SalesHeader."Amount Including VAT" then
            exit;

        salesline.Reset();
        salesline.SetRange("Document Type", SalesHeader."Document Type");
        salesline.SetRange("Document No.", SalesHeader."No.");
        if salesline.FindFirst() then begin
            repeat
                if salesline.Type = SalesLine.Type::Item then
                    if salesline."Amount Including VAT" = 0 then begin
                        SalesLine.TestField("Line Discount %", 100);
                    end;
            until salesline.Next() = 0;
        end;
    end;


    procedure GetExpectedAvailableQty(ItemNo: Code[20]; LocationCode: Code[10]; CurrDocNO: Code[20]; PrevQty: Decimal; LineNo: Integer): Decimal
    var
        Item: Record "Item";
        PurchaseLine: Record "Purchase Line";
        TransferLine: Record "Transfer Line";
        SalesLine: Record "Sales Line";
        ExpectedQty: Decimal;
        assemblyLine: Record "Assembly Line";
    begin
        Item.Get(ItemNo);
        Item.SetFilter("Location Filter", LocationCode);
        Item.CalcFields(Inventory);
        ExpectedQty := Item.Inventory;
        SalesLine.Reset();
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetRange("No.", ItemNo);
        SalesLine.SetRange("Location Code", LocationCode);
        SalesLine.Setfilter("Document Type", '%1|%2', SalesLine."Document Type"::Order, SalesLine."Document Type"::Invoice);
        if SalesLine.FindSet() then
            repeat
                if (SalesLine."Document No." <> CurrDocNO) Or (SalesLine."Line No." <> LineNo) then
                    ExpectedQty -= SalesLine."Outstanding Quantity";
            until SalesLine.Next() = 0;
        // PurchaseLine.Reset();
        // PurchaseLine.SetRange(Type, PurchaseLine.Type::Item);
        // PurchaseLine.SetRange("No.", ItemNo);
        // PurchaseLine.SetRange("Location Code", LocationCode);
        // PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
        // if PurchaseLine.FindSet() then
        //     repeat
        //         ExpectedQty += PurchaseLine."Outstanding Quantity";
        //     until PurchaseLine.Next() = 0;
        TransferLine.Reset();
        TransferLine.SetRange("Item No.", ItemNo);
        TransferLine.SetRange("Transfer-from Code", LocationCode);
        if TransferLine.FindSet() then
            repeat
                ExpectedQty -= TransferLine.Quantity;
            until TransferLine.Next() = 0;
        TransferLine.Reset();
        TransferLine.SetRange("Item No.", ItemNo);
        TransferLine.SetRange("Transfer-to Code", LocationCode);
        if TransferLine.FindSet() then
            repeat
                ExpectedQty += TransferLine.Quantity;
            until TransferLine.Next() = 0;

        assemblyLine.Reset();
        assemblyLine.SetRange("No.", ItemNo);
        assemblyLine.SetRange("Location Code", LocationCode);
        if assemblyLine.FindSet() then
            repeat
                ExpectedQty -= assemblyLine.Quantity;
            until assemblyLine.Next() = 0;
        exit(ExpectedQty);
        //CbL8Q~U4m6M9EENl6nrx1Lt~EbL.BUCjpnr_sbtt Token Client Secret:CbL8Q~U4m6M9EENl6nrx1Lt~EbL.BUCjpnr_sbtt

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Whse.-Act.-Post (Yes/No)", OnBeforeConfirmPost, '', false, false)]
    local procedure "Whse.-Act.-Post (Yes/No)_OnBeforeConfirmPost"(var WhseActivLine: Record "Warehouse Activity Line"; var HideDialog: Boolean; var Selection: Integer; var DefaultOption: Integer; var IsHandled: Boolean; var PrintDoc: Boolean)
    begin
        UserSetup.Get(UserId);
        if UserSetup."Block Warehouse Act" then begin
            HideDialog := true;
            Selection := 1;
            DefaultOption := 1;

        end;

    end;

    procedure GetCurrentLocation(var Longitude: Decimal; var Latitude: Decimal)
    var
        Geolocation: Codeunit System.Device.Geolocation;
    begin
        Geolocation.SetHighAccuracy(true);
        if Geolocation.RequestGeolocation() then begin
            Geolocation.GetGeolocation(Latitude, Longitude);

            Message(
              'Latitude: %1\Longitude: %2',
              Latitude,
              Longitude);
        end else begin

        end;
    end;


    // [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Availability Forms Mgt", OnCalculateNeedOnAfterCalcGrossRequirement, '', false, false)]
    // local procedure "Item Availability Forms Mgt_OnCalculateNeedOnAfterCalcGrossRequirement"(var Item: Record Item; var GrossRequirement: Decimal)
    // begin
    //     Item.CalcFields("Qty. on Sales Invoice");
    //     GrossRequirement := GrossRequirement + Item."Qty. on Sales Invoice";
    // end;


    var
        UserSetup: Record "User Setup";
        CustTrack: Record "Customer Tracking";



}
dotnet
{
    assembly("Microsoft.Dynamics.Nav.ClientExtensions")
    {
        type("Microsoft.Dynamics.Nav.Client.Capabilities.LocationProvider"; LocationProvider)
        {

        }

        type("Microsoft.Dynamics.Nav.Client.Capabilities.Location"; Location)
        {

        }

        type("Microsoft.Dynamics.Nav.Client.Capabilities.LocationOptions"; UT_LocationOptions)
        {

        }

    }
}