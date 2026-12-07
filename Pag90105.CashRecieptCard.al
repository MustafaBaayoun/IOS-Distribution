page 90105 "Cash Reciept Card"
{
    ApplicationArea = All;
    Caption = 'Cash Reciept Card';
    PageType = Card;
    SourceTable = "Cash Receipt";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Receipt No."; Rec."Receipt No.")
                {
                    Editable = Edit;
                    ToolTip = 'Specifies the value of the Receipt No. field.', Comment = '%';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ToolTip = 'Specifies the value of the Customer No. field.', Comment = '%';
                    trigger OnValidate()
                    var
                    begin
                        CurrPage.Update();
                    end;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ToolTip = 'Specifies the value of the Customer Name field.', Comment = '%';
                }
                field(Description; Rec.Description)
                {
                    Caption = 'Description';
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                }
                field("Apply-To Entry"; Rec."Apply-To Entry")
                {
                    Caption = 'Apply to Document';

                }

                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.', Comment = '%';
                }
                field("Exchange Rate"; Rec."Exchange Rate")
                {
                    ToolTip = 'Specifies the value of the Exchange Rate field.', Comment = '%';
                }
                field("Amount USD"; Rec."Amount FCY")
                {
                    CaptionClass = 'Amount ' + FCYLabel;
                    ToolTip = 'Specifies the value of the Amount USD field.', Comment = '%';
                }
                field("Amount LBP"; Rec."Amount LCY")
                {
                    CaptionClass = 'Amount ' + LCYLabel;
                    ToolTip = 'Specifies the value of the Amount LBP field.', Comment = '%';
                }

                field("Balance (LCY)"; Rec."Balance (LCY)")
                {
                    CaptionClass = 'Balance ' + LCYLabel;
                    ToolTip = 'Specifies the value of the Customer Balance field.', Comment = '%';
                }
                field(Balance; Rec.Balance)
                {
                    CaptionClass = 'Balance ' + FCYLabel;
                    ToolTip = 'Specifies the value of the Customer Balance field.', Comment = '%';
                }

            }

        }



    }
    actions
    {
        area(Processing)
        {
            action(Post)
            {
                ApplicationArea = All;
                Image = Post;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                trigger OnAction()
                var
                    SalesUtil: Codeunit "Sales Utilties";
                    NoSeriesMang: Codeunit "No. Series";
                    SalesRecSetup: Record "Sales & Receivables Setup";
                    PostedDocumentNo: Code[20];
                begin
                    SalesRecSetup.Get();
                    SalesRecSetup.TestField("Posted Cash Receipt No.");
                    PostedDocumentNo := NoSeriesMang.GetNextNo(SalesRecSetup."Cash Receipt No.");

                    Rec.TestField("Receipt No.");
                    Rec.TestField("Customer No.");
                    SalesUtil.CustomerPayment(Rec."Customer No.", Rec."Exchange Rate", Rec."Amount FCY", Rec."Amount LCY", "Gen. Journal Document Type"::Payment, Rec."Posting Date", Rec."Receipt No.", 1, '', Rec."Apply-To Entry");
                    Commit();
                    PrintCashRec();
                    Rec.Delete();

                end;

            }
            action(Print)
            {
                ApplicationArea = All;
                Image = PrintVoucher;
                Promoted = true;
                PromotedIsBig = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    Clear(CashRecp);
                    CashRecp.SetFilter("Receipt No.", Rec."Receipt No.");
                    PrintRecpt.SetTableView(CashRecp);
                    PrintRecpt.Run();
                end;
            }
        }

    }
    local procedure PrintCashRec()
    var

    begin
        Clear(CashRecp);
        CashRecp.SetFilter("Receipt No.", Rec."Receipt No.");
        PrintRecpt.SetTableView(CashRecp);
        PrintRecpt.Run();
    end;

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        Edit := true;
        GenLedSet.get();
        FCYLabel := GenLedSet."Additional Reporting Currency";
        LCYLabel := GenLedSet."LCY Code";
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Edit := false;

    end;

    var
        CashRecp: Record "Cash Receipt";
        PrintRecpt: Report "Cash Receipt";
        SalesUtil: Codeunit "Sales Utilties";
        FCYLabel: Text;
        LCYLabel: Text;
        GenLedSet: Record "General Ledger Setup";
        Edit: Boolean;
}
