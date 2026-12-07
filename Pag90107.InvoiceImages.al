page 90107 "Invoice Images"
{
    ApplicationArea = All;
    Caption = 'Invoice Images';
    PageType = Card;
    SourceTable = "Sales Header";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the number of the involved entry or record, according to the specified number series.';
                }
                field("Money Image"; Rec."Money Image")
                {
                    Editable = false;
                    Width = 100;
                    ToolTip = 'Specifies the value of the Money Image field.', Comment = '%';
                }
            }
        }
    }
}
