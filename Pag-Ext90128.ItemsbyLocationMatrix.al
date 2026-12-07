pageextension 90128 "Items by Location Matrix " extends "Items by Location Matrix"
{
    layout
    {
        addafter("No.")
        {
            field(Barcode; Barcode)
            {
                ApplicationArea = All;
                Caption = 'Barcode';
                Editable = false;
                ToolTip = 'Specifies the barcode of the item.';
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        ItemIdentifier: Record "Item Identifier";

    begin
        ItemIdentifier.SetRange("Item No.", Rec."No.");
        ItemIdentifier.SetRange("Unit of Measure Code", Rec."Base Unit of Measure");
        ItemIdentifier.SetRange("Variant Code", '');
        if ItemIdentifier.FindFirst() then
            Barcode := ItemIdentifier.Code;
    end;

    var
        Barcode: Code[20];
}
