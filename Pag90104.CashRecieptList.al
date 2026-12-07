page 90104 "Cash Reciept List"
{
    ApplicationArea = All;
    Caption = 'Cash Reciept List';
    PageType = List;
    UsageCategory = Lists;
    SourceTable = "Cash Receipt";
    CardPageId = "Cash Reciept Card";

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Receipt No."; Rec."Receipt No.")
                {
                    ToolTip = 'Specifies the value of the Receipt No. field.', Comment = '%';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ToolTip = 'Specifies the value of the Customer Name field.', Comment = '%';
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
                field("Exchange Rate"; Rec."Exchange Rate")
                {
                    ToolTip = 'Specifies the value of the Exchange Rate field.', Comment = '%';
                }
                field("Posting Date"; Rec."Posting Date")
                {
                    ToolTip = 'Specifies the value of the Posting Date field.', Comment = '%';
                }

            }
        }
    }
    trigger OnOpenPage()
    begin
        GenLedSet.Get();
        FCYLabel := GenLedSet."Additional Reporting Currency";
        LCYLabel := GenLedSet."LCY Code";
    end;

    var
        FCYLabel: Text;
        LCYLabel: Text;
        GenLedSet: Record "General Ledger Setup";
}
