page 90102 "Customer Physical Count"
{
    ApplicationArea = All;
    Caption = 'Customer Physical Count';
    PageType = List;
    SourceTable = "Customer Physical Count";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                // field(Barcode; Rec.Barcode)
                // {
                //     ToolTip = 'Specifies the value of the Barcode field.', Comment = '%';
                //     ExtendedDatatype = Barcode;
                // }
                field("Item No."; Rec."Item No.")
                {
                    ToolTip = 'Specifies the value of the Item No. field.', Comment = '%';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                    Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ToolTip = 'Specifies the value of the Quantity field.', Comment = '%';
                }
            }

        }

    }



}
