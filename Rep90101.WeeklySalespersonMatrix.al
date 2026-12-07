report 90101 "Weekly Salesperson Matrix"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Salesperson; "Salesperson/Purchaser")
        {
            RequestFilterFields = Code;

            trigger OnAfterGetRecord()
            begin

                GenerateSalespersonReport();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(StartDate; StartDate)
                    {
                        Caption = 'Start Date';
                        ApplicationArea = All;
                    }
                    field(EndDate; EndDate)
                    {
                        Caption = 'End Date';
                        ApplicationArea = All;
                    }
                }
            }
        }
    }

    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        StartDate: Date;
        EndDate: Date;
        MonthName: Text;
        SheetNo: Integer;

    trigger OnPreReport()
    begin
        SheetNo := 1;
        ExcelBuffer.Reset();
        ExcelBuffer.DeleteAll();
        ExcelBuffer.CreateNewBook('Sales Report');
    end;

    trigger OnPostReport()
    begin
        ExcelBuffer.CloseBook();
        ExcelBuffer.OpenExcel();
    end;

    local procedure GenerateSalespersonReport()
    var
        Week: Integer;
        Contacts: Record Contact;
    begin
        Contacts.Reset();
        Contacts.SetRange("Salesperson Code", Salesperson.Code);
        MonthName := Format(StartDate, 0, '<Month Text>');
        if SheetNo = 1 then begin
            ExcelBuffer.DeleteAll();
            ExcelBuffer.CreateNewBook(Salesperson.Name);
        end;
        SheetNo += 1;
        ExcelBuffer.SelectOrAddSheet(Salesperson.Name);
        ExcelBuffer.ClearNewRow();
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn('Month', FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn(MonthName, FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn('Pharmacies', FALSE, '', true, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn(Contacts.Count, FALSE, '', false, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn('Target', FALSE, '', true, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn(Salesperson.Target, FALSE, '', false, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn('', FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        for Week := 1 to 5 do
            ExcelBuffer.AddColumn('Week ' + Format(Week), FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Total', FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        AddRow('Workign days', 3);
        AddRow('Visits', 1);
        AddCallRate('Call rate');
        AddRow('Pharmacies Covered', 5);
        AddFormulaRow('% Pharmacies Covered', 9, 'P');
        //AddRow('% Pharmacies Covered', 6);
        AddRow('Pharmacies Purchased', 7);
        AddFormulaRow('% Pharmacies Purchased', 11, 'P');
        // AddRow('% Pharmacies Purchased', 8);
        AddRow('Sales Value', 2);
        AddFormulaRow('% vs Target', 13, 'T');
        //AddRow('% vs Target', 9);
        ExcelBuffer.WriteSheet(Salesperson.Code, CompanyName, UserId);
        ExcelBuffer.DeleteAll();

    end;

    local procedure AddCallRate(RowName: Text)
    var
        ColumnChar: Text[1];
        Week: Integer;
        Value: Decimal;
        Total: Decimal;
        Formula: Text[250];

    begin
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn(RowName, FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        Total := 0;

        for Week := 1 to 5 do begin
            ColumnChar := GetCurrentChar(Week);
            Formula := '=IF(' + ColumnChar + '5=0,' + '0,' + ColumnChar + '6/' + ColumnChar + '5)';
            ExcelBuffer.AddColumn(Formula, true, '', FALSE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
        end;
        ColumnChar := GetCurrentChar(Week + 1);
        Formula := '=IF(' + ColumnChar + '5=0,' + '0,' + ColumnChar + '6/' + ColumnChar + '5)';
        ExcelBuffer.AddColumn(Formula, true, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
    end;

    local procedure AddFormulaRow(RowName: Text; RowIndex: Integer; CharRequird: Text)
    var
        ColumnChar: Text[1];
        Week: Integer;
        PreviosRow: Text[10];
        Formula: Text[250];

    begin
        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn(RowName, FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);
        PreviosRow := Format(RowIndex - 1);
        case CharRequird of
            'P':
                begin
                    for Week := 1 to 6 do begin
                        ColumnChar := GetCurrentChar(Week);
                        Formula := '=IF(B2=0,' + '0,' + ColumnChar + PreviosRow + '/' + 'B2)';
                        ExcelBuffer.AddColumn(Formula, true, '', FALSE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
                    end;
                end;
            'T':
                begin
                    for Week := 1 to 6 do begin
                        ColumnChar := GetCurrentChar(Week);
                        Formula := '=IF(B3=0,' + '0,' + ColumnChar + PreviosRow + '/' + 'B3)';
                        ExcelBuffer.AddColumn(Formula, true, '', FALSE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
                    end;
                end;
        end;
    end;

    local procedure GetCurrentChar(Week: Integer): Text[1]
    begin
        case Week of
            1:
                exit('B');
            2:
                exit('C');
            3:
                exit('D');
            4:
                exit('E');
            5:
                exit('F');
            6:
                exit('G');
        end;
    End;

    local procedure AddRow(RowName: Text; RowType: Integer)
    var
        Week: Integer;
        Value: Decimal;
        Total: Decimal;
    begin

        ExcelBuffer.NewRow();
        ExcelBuffer.AddColumn(RowName, FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Text);

        Total := 0;

        for Week := 1 to 5 do begin
            Value := GetValuePerWeek(Week, RowType);

            Total += Value;
            ExcelBuffer.AddColumn(Value, FALSE, '', FALSE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
        end;
        ExcelBuffer.AddColumn(Total, FALSE, '', TRUE, FALSE, FALSE, '', ExcelBuffer."Cell Type"::Number);
    end;

    local procedure GetValuePerWeek(WeekNo: Integer; RowType: Integer): Decimal
    var
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CustomerTracking: Record "Customer Tracking";
        FromDate: Date;
        ToDate: Date;
        Value: Decimal;
    begin
        value := 0;
        SalesHeader.Reset();
        SalesInvoiceHeader.Reset();
        CustomerTracking.Reset();
        GetWeekDateRange(WeekNo, FromDate, ToDate);
        SalesHeader.SetRange("Salesperson Code", Salesperson.Code);
        SalesHeader.SetRange("Posting Date", FromDate, ToDate);
        SalesHeader.SetFilter("Document Type", '%1|%2', SalesHeader."Document Type"::Invoice, SalesHeader."Document Type"::Order);
        SalesInvoiceHeader.SetRange("Salesperson Code", Salesperson.Code);
        SalesInvoiceHeader.SetRange("Posting Date", FromDate, ToDate);
        CustomerTracking.SetRange("Created Date", FromDate, ToDate);
        CustomerTracking.SetRange(Salesperson, Salesperson.Code);
        case RowType of
            1://visits
                begin
                    exit(CustomerTracking.Count);
                end;

            2://salesvalue
                begin
                    // pending sales documents
                    if SalesHeader.FindFirst() then
                        repeat
                            SalesHeader.CalcFields(Amount);
                            Value += SalesHeader.Amount;
                        until SalesHeader.Next() = 0;
                    //invoiced sales documents
                    if SalesInvoiceHeader.FindFirst() then
                        repeat
                            SalesInvoiceHeader.CalcFields(Amount);
                            Value += SalesInvoiceHeader.Amount;
                        until SalesInvoiceHeader.Next() = 0;
                    exit(Value);
                end;
            3://working days
                begin
                    GetWeekDateRange(WeekNo, FromDate, ToDate);
                    exit(GetWorkingDays(FromDate, ToDate));
                end;
            4://#Pharmacies Covered
                begin
                    GetWeekDateRange(WeekNo, FromDate, ToDate);
                    exit(GetCallRate(FromDate, ToDate));
                end;

            7://#Pharmacies Purchaed
                begin
                    exit(GetPharmaciesPurchased(FromDate, ToDate));
                end;
        end;
    end;

    local procedure GetWeekDateRange(WeekNo: Integer; var FromDate: Date; var ToDate: Date)
    var
        Day: Integer;
    begin
        Day := (WeekNo - 1) * 7 + 1;

        FromDate := DMY2Date(Day, Date2DMY(StartDate, 2), Date2DMY(StartDate, 3));
        ToDate := FromDate + 6;
        if ToDate > EndDate then
            ToDate := EndDate;
    end;

    local procedure GetWorkingDays(FromDate: Date; ToDate: Date): Integer
    var
        CustomerTracking: Record "Customer Tracking";
        DaySet: Dictionary of [Date, Boolean];
    begin
        CustomerTracking.SetRange(Salesperson, Salesperson.Code);
        CustomerTracking.SetRange("Created Date", FromDate, ToDate);
        if CustomerTracking.FindSet() then
            repeat
                if not DaySet.ContainsKey(CustomerTracking."Created Date") then
                    DaySet.Add(CustomerTracking."Created Date", true);
            until CustomerTracking.Next() = 0;
        exit(DaySet.Count);
    end;

    local procedure GetCallRate(FromDate: Date; ToDate: Date): Decimal
    var
        CustomerTracking: Record "Customer Tracking";
        Visits: Integer;
        WorkingDays: Integer;
    begin
        CustomerTracking.SetRange(Salesperson, Salesperson.Code);
        CustomerTracking.SetRange("Created Date", FromDate, ToDate);
        Visits := CustomerTracking.Count;
        WorkingDays := GetWorkingDays(FromDate, ToDate);
        if WorkingDays = 0 then
            exit(0);
        exit(Visits / WorkingDays);
    end;

    local procedure GetPharmaciesCovered(FromDate: Date; ToDate: Date): Integer
    var
        CustomerTracking: Record "Customer Tracking";
        CustSet: Dictionary of [Code[20], Boolean];
    begin


        CustomerTracking.SetRange(Salesperson, Salesperson.Code);
        CustomerTracking.SetRange("Created Date", FromDate, ToDate);

        if CustomerTracking.FindSet() then
            repeat
                if not CustSet.ContainsKey(CustomerTracking."Customer No.") then
                    CustSet.Add(CustomerTracking."Customer No.", true);
            until CustomerTracking.Next() = 0;

        exit(CustSet.Count);
    end;

    local procedure GetPharmaciesPurchased(FromDate: Date; ToDate: Date): Integer
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CustSet: Dictionary of [Code[20], Boolean];
    begin


        SalesInvoiceHeader.SetRange("Salesperson Code", Salesperson.Code);
        SalesInvoiceHeader.SetRange("Posting Date", FromDate, ToDate);

        if SalesInvoiceHeader.FindSet() then
            repeat
                if not CustSet.ContainsKey(SalesInvoiceHeader."Sell-to Customer No.") then
                    CustSet.Add(SalesInvoiceHeader."Sell-to Customer No.", true);
            until SalesInvoiceHeader.Next() = 0;

        exit(CustSet.Count);
    end;

}

