page 90103 "Whatsapp Customer Finder"
{
    ApplicationArea = All;
    Caption = 'Whatsapp Customer Finder';
    SourceTable = "WhatsApp Customer Location";
    PageType = Card;


    layout
    {

        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Whats URL"; Rec."Whatspp URL")
                {

                    trigger OnValidate()
                    var
                        ContBusRel: Record "Contact Business Relation";
                        Customers: Record Customer;
                        Contacts: Record Contact;
                    begin
                        "@pos" := StrPos(Rec."Whatspp URL", '@');
                        MIdtext := DelStr(Rec."Whatspp URL", 1, "@pos");
                        Evaluate(Rec.Latitude, SelectStr(1, MIdtext));
                        Evaluate(Rec.Longitude, SelectStr(2, MIdtext));
                        Rec.Modify();
                        //Message('Lats:%1\\Longs:%2', lats, Long);
                        GeolocationTable.Init();
                        GeolocationTable.ID := CreateGuid();
                        GeolocationTable.Latitude := Rec.Latitude;
                        GeolocationTable.Longitude := Rec.Longitude;
                        GeolocationTable.Insert(true);
                        PKGuid := GeolocationTable.ID;
                        if Rec."Customer No" <> '' then begin
                            Contacts.Get(Rec."Customer No");
                            if ContBusRel.FindByContact(ContBusRel."Link to Table"::Customer, Contacts."No.") then begin
                                ContBusRel.SetRange("Contact No.", Contacts."No.");
                                ContBusRel.SetRange("Link to Table", ContBusRel."Link to Table"::Customer);
                                ContBusRel.FindFirst();
                                Customers.Get(ContBusRel."No.");
                                Customers."Whats app Geolocation" := PKGuid;
                                Customers.Modify();
                            end
                            else begin
                                Contacts."Whats app Geolocation" := PKGuid;
                                Contacts.Modify();
                            end;

                        end;

                    end;
                }
                field(Customer; Rec."Customer No")
                {
                    ApplicationArea = all;
                    TableRelation = Customer."No.";
                    trigger OnValidate()
                    var
                        ContBusRel: Record "Contact Business Relation";
                        Customers: Record Customer;
                        Contacts: Record Contact;

                    begin
                        if Rec."Whatspp URL" <> '' then begin
                            Contacts.Get(Rec."Customer No");
                            if ContBusRel.FindByContact(ContBusRel."Link to Table"::Customer, Contacts."No.") then begin
                                ContBusRel.SetRange("Contact No.", Contacts."No.");
                                ContBusRel.SetRange("Link to Table", ContBusRel."Link to Table"::Customer);
                                ContBusRel.FindFirst();
                                Customers.Get(ContBusRel."No.");
                                Customers."Whats app Geolocation" := PKGuid;
                                Customers.Modify();
                            end
                            else begin
                                Contacts."Whats app Geolocation" := PKGuid;
                                Contacts.Modify();
                            end;
                        end;
                    end;

                }
                field(latitude; Rec.Latitude)
                {
                    ApplicationArea = all;
                    DecimalPlaces = 2 : 10;
                }
                field(Longitude; Rec.Longitude)
                {
                    ApplicationArea = all;
                    DecimalPlaces = 2 : 10;
                }

                field(ShowOnMap; ShowOnMap)
                {
                    ApplicationArea = All;
                    Style = StrongAccent;
                    Editable = false;
                    trigger OnDrillDown()
                    begin
                        GeolocationTable.Get(PKGuid);
                        onlineMapMang.MakeSelectionIfMapEnabled(Database::Geolocation, GeolocationTable.GetPosition());
                    end;
                }

            }
        }
    }

    var
        WhatsURL: Text;
        "@pos": Integer;
        MIdtext: Text;
        Long: Decimal;
        lats: Decimal;
        GeolocationTable: Record Geolocation;
        onlineMapMang: Codeunit "Online Map Management";
        PKGuid: Guid;
        ShowOnMap: Label 'Show On Map';
        Cust: Code[20];


}
