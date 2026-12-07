tableextension 90107 "Sales Line Ext" extends "Sales Line"
{
    fields
    {
        // modify("No.")
        // {
        //     trigger OnAfterValidate()
        //     var
        //         ItemIden: Record "Item Identifier";
        //     begin
        //         if Rec.Type = Rec.Type::Item then begin
        //             Clear(ItemIden);
        //             ItemIden.SetRange("Item No.", Rec."No.");
        //             ItemIden.SetRange("Unit of Measure Code", Rec."Unit of Measure Code");
        //             ItemIden.SetRange("Variant Code", Rec."Variant Code");
        //             if ItemIden.FindFirst() then
        //                 Rec.Barcodes := ItemIden.Code;
        //         end;

        //     end;
        // }
        modify(Quantity)
        {
            trigger OnAfterValidate()
            var
                Items: Record Item;
                AvailabilityByLoc: Record "Item Availability Line";
                AvailabilityMgt: Codeunit AvailabilityManagement;
                ExpectedQty: Decimal;
                SalesUtil: Codeunit "Sales Utilties";
                SaleRec: Record "Sales & Receivables Setup";
            begin

                if (Rec."Document Type" = Rec."Document Type"::"Credit Memo") or (Rec."Document Type" = rec."Document Type"::"Return Order") then
                    exit;
                SaleRec.Get();
                if Rec.Type = Rec.Type::Item then begin
                    Items.Get(Rec."No.");
                    Items.CalcFields("Assembly BOM");
                    if SaleRec."Over-Stock Prevention" then begin
                        Rec.TestField("Location Code");
                        if Items.Type = Items.Type::Inventory then
                            if not Items."Assembly BOM" then begin
                                ExpectedQty := SalesUtil.GetExpectedAvailableQty(Rec."No.", Rec."Location Code", Rec."Document No.", Rec.Quantity, Rec."Line No.");
                                if Rec.Quantity > ExpectedQty then
                                    Error('Quantity cannot be greater than expected available quantity of %1', ExpectedQty);
                            end;

                    end;
                end;
            end;
        }
        field(90100; Barcodes; Code[20])
        {
            Caption = 'Barcodes';
            DataClassification = ToBeClassified;
            TableRelation = "Item Identifier".Code;

        }

    }
}
