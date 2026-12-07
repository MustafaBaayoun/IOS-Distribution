page 90106 "InStock Items"
{
    ApplicationArea = All;
    Caption = 'InStock Items';
    PageType = List;
    SourceTable = Item;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                // field("No."; Rec."No.")
                // {
                //     Editable = false;
                // }
                field(Description; Rec.Description)
                {
                    Editable = False;
                    ToolTip = 'Specifies a description of the item.';
                }
                field(Picture; Rec.Picture)
                {
                    ToolTip = 'Specifies the picture that has been inserted for the item.';
                }
                field(Inventory; Rec.Inventory)
                {
                    ToolTip = 'Specifies the total quantity of the item that is currently in inventory at all locations.';
                }
                field("Unit Price"; Rec."Unit Price")
                {
                    Editable = false;
                    ToolTip = 'Specifies the price of one unit of the item or resource.';
                }
                field(Selected; TempSelected)
                {
                    ToolTip = 'Select this item to process.';
                    trigger OnValidate()
                    begin
                        SetSelected(Rec."No.", TempSelected);
                    end;
                }
                field(Qty; TempQty)
                {
                    ToolTip = 'Enter the quantity for this item.';
                    trigger OnValidate()
                    begin
                        SetQty(Rec."No.", TempQty);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessSelectedItems)
            {
                Caption = 'Process Selected Items';
                Promoted = true;
                Image = Process;
                PromotedIsBig = true;
                ApplicationArea = all;
                trigger OnAction()
                var
                    SelectedCount: Integer;
                    ModifyFirstLine: Integer;
                begin
                    SelectedCount := 0;
                    SalesDoc.Reset();
                    SalesDoc.SetRange("Document No.", DocumentNO);
                    SalesDoc.SetRange("Document Type", DocumentType);
                    if SalesDoc.FindFirst() then
                        ModifyFirstLine += 1;
                    Rec.Reset();
                    if Rec.FindSet() then
                        repeat
                            if GetSelected(Rec."No.") then begin
                                SelectedCount += 1;
                                if (SalesDoc."Line No." > 0) and (SalesDoc.Type = SalesDoc.Type::Item) and (SalesDoc."No." = '') then begin
                                    SalesDoc.Validate("No.", Rec."No.");
                                    SalesDoc.Validate(Quantity, GetQty(Rec."No."));
                                    SalesDoc.Modify(true);


                                    // if (SalesDoc.Get(DocumentType, DocumentNO, SalesDoc."Line No.")) And (ModifyFirstLine = 0) then begin
                                    //     SalesDoc.Validate("No.", Rec."No.");
                                    //     SalesDoc.Validate(Quantity, GetQty(Rec."No."));
                                    //     SalesDoc.Modify(true);
                                    //     ModifyFirstLine += 1;
                                end else begin
                                    SalesDoc.Init();
                                    SalesDoc.Validate("Document Type", DocumentType);
                                    SalesDoc.Validate("Document No.", DocumentNO);
                                    SalesDoc."Line No." += 1000;
                                    SalesDoc.Insert(true);
                                    SalesDoc.Validate(Type, SalesDoc.Type::Item);
                                    SalesDoc.Validate("No.", Rec."No.");
                                    SalesDoc.Validate("Unit of Measure Code", Rec."Base Unit of Measure");
                                    SalesDoc.Validate(Quantity, GetQty(Rec."No."));
                                    SalesDoc.Modify(true);

                                end;
                            end;
                        until Rec.Next() = 0;

                    if SelectedCount > 0 then
                        Message('%1 items processed successfully.', SelectedCount)
                    else
                        Message('No items were selected for processing.');
                end;
            }
        }
    }

    var
        SelectedDict: Dictionary of [Code[20], Boolean];
        QtyDict: Dictionary of [Code[20], Decimal];
        TempSelected: Boolean;
        TempQty: Decimal;
        SalesDoc: Record "Sales Line";
        DocumentNO: Code[20];
        DocumentType: Enum "Sales Document Type";

    procedure GetSelected(ItemNo: Code[20]): Boolean
    begin
        if not SelectedDict.ContainsKey(ItemNo) then
            exit(false);
        exit(SelectedDict.Get(ItemNo));
    end;

    procedure SetSelected(ItemNo: Code[20]; Selected: Boolean)
    begin
        if not Selected then
            SelectedDict.Remove(ItemNo)
        else
            SelectedDict.Add(ItemNo, Selected);
    end;

    procedure GetQty(ItemNo: Code[20]): Decimal
    begin
        if not QtyDict.ContainsKey(ItemNo) then
            exit(0); // Default value
        exit(QtyDict.Get(ItemNo));
    end;

    procedure SetQty(ItemNo: Code[20]; Qty: Decimal)
    begin
        if Qty = 0 then
            QtyDict.Remove(ItemNo)
        else
            QtyDict.Add(ItemNo, Qty);
    end;

    procedure getSalesLineFilter(DocType: Enum "Sales Document Type"; DocNo: Code[20])
    begin
        DocumentNO := DocNo;
        DocumentType := DocType;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        // Load current record values into temporary variables for display
        TempSelected := GetSelected(Rec."No.");
        TempQty := GetQty(Rec."No.");
    end;

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        Clear(SelectedDict);
        Clear(QtyDict);
        if UserSetup.Get(UserId) and (UserSetup."Defualt Location" <> '') then
            Rec.SetFilter("Location Filter", UserSetup."Defualt Location");

        Rec.SetFilter(Inventory, '<>%1', 0);
    end;
}
