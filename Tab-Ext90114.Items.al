tableextension 90114 "PSI Items" extends Item
{
    fields
    {
        // field(90100; Brand; Code[20])
        // {
        //     Caption = 'Brand';
        //     DataClassification = ToBeClassified;
        //     TableRelation = "PSI Brand" where(" Brand No." = field("Brand"));
        // }
        // field(90101; Status; Code[20])
        // {
        //     Caption = 'Status';
        //     DataClassification = ToBeClassified;
        //     TableRelation = "PSI Item Status" where("Status No." = field("Status"));
        // }
        // field(90102; Segment; Code[20])
        // {
        //     Caption = 'Segment';
        //     DataClassification = ToBeClassified;
        //     TableRelation = "PSI Item Segment" where("Segment No." = field("Segment"));
        // }
        // field(90103; Size; Code[20])
        // {
        //     Caption = 'Size';
        //     DataClassification = ToBeClassified;

        // }
        // field(90104; Variant; Code[20])
        // {
        //     Caption = 'Variant';
        //     DataClassification = ToBeClassified;
        // }
        // field(90105; Categories; Code[20])
        // {
        //     Caption = 'Category';
        //     DataClassification = ToBeClassified;
        //     TableRelation = "PSI Item Categories" where("Category" = field("Categories"));

        // }
        field(90106; "Qty. on Sales Invoice"; Decimal)
        {
            AccessByPermission = TableData "Sales Shipment Header" = R;
            CalcFormula = sum("Sales Line"."Outstanding Qty. (Base)" where("Document Type" = const(Invoice),
                                                                            Type = const(Item),
                                                                            "No." = field("No."),
                                                                            "Shortcut Dimension 1 Code" = field("Global Dimension 1 Filter"),
                                                                            "Shortcut Dimension 2 Code" = field("Global Dimension 2 Filter"),
                                                                            "Location Code" = field("Location Filter"),
                                                                            "Drop Shipment" = field("Drop Shipment Filter"),
                                                                            "Variant Code" = field("Variant Filter"),
                                                                            "Shipment Date" = field("Date Filter"),
                                                                            "Unit of Measure Code" = field("Unit of Measure Filter")));
            Caption = 'Qty. on Sales Invioce';
            DecimalPlaces = 0 : 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(90107; image; Blob)
        {
            Caption = 'Image';
            DataClassification = ToBeClassified;
            Subtype = Bitmap;

        }
        field(90108; "Item ID"; Integer)
        {
            Caption = 'Item ID';

        }

    }
    keys
    {
        key(MyKey; "Item ID")
        {

        }
    }
}
