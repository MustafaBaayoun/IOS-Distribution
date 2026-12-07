tableextension 90110 "PSI Transfer Line" extends "Transfer Line"
{
    fields
    {

        field(90100; Barcodes; Code[20])
        {
            Caption = 'Barcodes';
            DataClassification = ToBeClassified;
            TableRelation = "Item Identifier".Code where("Unit of Measure Code" = const('PCS'));
            trigger OnValidate()
            var
                ItemIden: Record "Item Identifier";
                TransfLine: Record "Transfer Line";
                LineNo: Integer;
                UOM: Record "Unit of Measure";
            begin
                if ItemIden.Get(Barcodes) then begin
                    Clear(TransfLine);
                    TransfLine.SetRange("Document No.", Rec."Document No.");
                    TransfLine.SetRange("Item No.", ItemIden."Item No.");
                    TransfLine.SetRange("Variant Code", ItemIden."Variant Code");
                    TransfLine.SetRange("Unit of Measure Code", ItemIden."Unit of Measure Code");
                    //if TransfLine.FindFirst() then
                    //Error('This Item Is Already Added');
                    Rec.Validate("Item No.", ItemIden."Item No.");
                    Rec.Validate("Variant Code", ItemIden."Variant Code");
                    Rec.Validate("Unit of Measure Code", ItemIden."Unit of Measure Code");
                    Rec.Validate(Quantity, 1);
                    Rec.Barcodes := ItemIden.Code;
                    UOM.Get(ItemIden."Unit of Measure Code");
                    Rec.Description := Rec.Description + ' - ' + UOM.Description;
                end;
            end;
        }


    }
}
