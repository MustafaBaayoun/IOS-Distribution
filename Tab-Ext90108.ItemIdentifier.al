tableextension 90108 "Item Identifier Ext" extends "Item Identifier"
{
    fields
    {
        field(90100; "No. of  Labels"; Integer)
        {
            Caption = 'No. of Labels';
            DataClassification = ToBeClassified;
        }
        field(90101; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = ToBeClassified;
        }
        field(90102; "Barcode Image"; Blob)
        {
            DataClassification = ToBeClassified;
            Subtype = Bitmap;
        }
        field(90103; "Barcode Media"; Media)
        {
            Caption = 'Barcode Media';
        }

    }
    keys
    {
        key(NewKey; "No. of  Labels")
        {

        }
    }
    trigger OnAfterInsert()
    var
        Items: Record Item;
    begin
        Items.Get("Item No.");
        Rec.Description := Items.Description;
        Rec.Modify();
    end;


}
