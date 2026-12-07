pageextension 90106 "Sales Order Ext" extends "Sales Order"
{
    layout
    {
        addafter(Status)
        {
            field("Sales Source"; Rec."Sales Source")
            {
                ApplicationArea = All;
            }
            field("Delivery Status"; Rec."Completely Delivered")
            {
                ApplicationArea = all;
                Editable = true;

            }
        }
        modify("Work Description")
        {
            Visible = Visible;
        }
        modify("Invoice Details")
        {
            Visible = Visible;
        }
        modify("Shipping and Billing")
        {
            Visible = Visible;
        }
        modify("Foreign Trade")
        {
            Visible = Visible;
        }
        modify(Control1900201301)
        {
            Visible = Visible;
        }
        // addafter("Completely Shipped")
        // {
        //     field("Shipping Number"; Rec."Shipping Number")
        //     {
        //         ApplicationArea = All;

        //     }
        // }

        addafter(SalesLines)
        {
            group("Paid Amount")
            {
                grid(MyGrid)
                {
                    GridLayout = Columns;

                    group("Paid Amounts")
                    {
                        field("Paid Amount LCY"; Rec."Paid Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Paid Amount ' + LCYLable;
                        }
                        field("Paid Amount FCY"; Rec."Paid Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Paid Amount ' + FCYLable;
                        }
                    }
                    group("Remaining Amounts")
                    {
                        field("Remaining Amount LCY"; Rec."Remaining Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Remaining Amount ' + LCYLable;
                        }
                        field("Remaining Amount FCY"; Rec."Remaining Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Remaining Amount ' + FCYLable;
                        }
                    }
                    group("Exchange Amounts")
                    {
                        field("Exchange Amount LCY"; Rec."Exchange Amount LCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Exchange Amount ' + LCYLable;
                        }
                        field("Exchange Amount FCY"; Rec."Exchange Amount FCY")
                        {
                            ApplicationArea = all;
                            CaptionClass = 'Exchange Amount ' + FCYLable;
                        }
                    }




                }

            }
            field(ShowImg; ShowImg)
            {
                ApplicationArea = all;
                ShowCaption = false;
                Style = StrongAccent;
                StyleExpr = true;
                Editable = false;
                trigger OnDrillDown()
                var
                    SalesHeader: Record "Sales Header";
                begin
                    Clear(SalesHeader);
                    SalesHeader.SetRange("No.", Rec."No.");
                    SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Invoice);
                    SalesHeader.FindFirst();
                    Page.RunModal(Page::"Invoice Images", SalesHeader);

                end;
            }




        }

    }
    actions
    {
        addafter(Post)
        {
            action("Add Image")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedIsBig = true;
                Image = Camera;
                trigger OnAction()
                var
                    Camera: Codeunit Camera;
                    PictureInStream: InStream;
                    OutStream: OutStream;
                    ImageIncoding: Enum "Image Encoding";
                    FileName: Text;
                begin
                    if Camera.IsAvailable() then begin
                        if Camera.GetPicture(PictureInStream, FileName) then begin
                            Rec."Money Image".CreateOutStream(OutStream);
                            CopyStream(OutStream, PictureInStream);
                            Rec.Modify();
                        end;
                    end;
                end;
            }
            action("Delivery Status2")
            {
                ApplicationArea = all;
                Caption = 'Delivery Status';
                Promoted = true;
                Image = Status;
                trigger OnAction()
                begin
                    Rec."Completely Delivered" := not Rec."Completely Delivered";
                    Rec.Modify();
                end;
            }
        }
        addafter("Send IC Sales Order")
        {
            action(CreateShipment)
            {
                ApplicationArea = All;
                Caption = 'Create Shipment';
                Image = ShipAddress;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var

                begin
                    ApiEngine.CreateShipmentForOrder(Rec);
                end;
            }



            action(GetBillConfirmation)
            {
                ApplicationArea = All;
                Caption = 'Get Bill Confirmation';
                Image = Download;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                begin
                    ApiEngine.GetBillConfirmation(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        GenLedSet: Record "General Ledger Setup";
    begin
        Visible := true;
        UserSetUp.Get(UserId);
        if UserSetUp."Is HandHeld" then
            Visible := false;
        GenLedSet.Get();
        FCYLable := GenLedSet."Additional Reporting Currency";
        LCYLable := GenLedSet."LCY Code";
    end;

    trigger OnAfterGetRecord()
    begin
        rec.CheckSalesPaidAmount();
    end;

    var
        UserSetUp: Record "User Setup";
        Visible: Boolean;
        def: Record "Default Dimension";
        ShowImg: Label 'Show Image';
        FCYLable: Text;
        LCYLable: Text;
        APIEngine: Codeunit "API Management";
}
