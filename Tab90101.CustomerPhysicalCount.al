table 90101 "Customer Physical Count"
{
    Caption = 'Customer Physical Count';
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer."No.";
        }
        field(2; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = Item."No.";
            trigger OnValidate()
            var
                Items: Record Item;
            begin
                Items.Get(Rec."Item No.");
                Rec.Description := Items.Description;
            end;
        }
        field(3; Barcode; Text[100])
        {
            Caption = 'Barcode';
            TableRelation = "Item Identifier".Code;

            trigger OnValidate()
            var
                ItemIden: Record "Item Identifier";
            begin
                if ItemIden.Get(Barcode) then begin
                    Rec.Validate("Item No.", ItemIden."Item No.");
                    Rec."Variant Code" := ItemIden."Variant Code";
                end;
            end;
        }
        field(4; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description';
            TableRelation = Item.Description;
        }
        field(6; "Variant Code"; code[20])
        {
            Caption = 'Variant Code';
            TableRelation = "Item Variant".Code;
        }
        // field(6;"Item Image";Blob){
        //     Caption='Item Image';

        // }
    }

    keys
    {
        key(PK; "Customer No.", "Item No.")
        {
            Clustered = true;
        }
    }
    // trigger OnInsert()
    // var
    //     Items: Record Item;
    // begin
    //     Items.Get("Item No.");
    //     Rec.Description := Items.Description;
    // end;
}
