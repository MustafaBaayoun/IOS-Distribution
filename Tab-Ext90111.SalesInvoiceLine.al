tableextension 90111 "Sales Invoice Line Ext" extends "Sales Invoice Line"
{
    fields
    {
        field(90100; Barcodes; Code[20])
        {
            Caption = 'Barcodes';
            DataClassification = ToBeClassified;
        }
        modify("No.")
        {

            trigger OnAfterValidate()
            var
                ItemIden: Record "Item Identifier";
            begin
                Clear(ItemIden);

                if Type = Type::Item then begin
                    ItemIden.SetRange("Item No.", "No.");
                    ItemIden.SetRange("Variant Code", "Variant Code");
                    ItemIden.SetRange("Unit of Measure Code", "Unit of Measure Code");
                    if ItemIden.FindFirst() then
                        Barcodes := ItemIden.Code;
                end;

            end;
        }

    }
}
