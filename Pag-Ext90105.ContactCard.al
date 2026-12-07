pageextension 90105 "Contact Card" extends "Contact Card"
{

    layout
    {
        addafter(Name)
        {
            field(Category; Rec.Category)
            {
                ApplicationArea = All;

            }
            field(Order; Rec.Order)
            {
                ApplicationArea = All;
            }
            field("Sales Cycle Day"; Rec."Sales Cycle Day")
            {
                ApplicationArea = All;
            }
            field("Sales Cycle Week"; Rec."Sales Cycle Week")
            {
                ApplicationArea = All;
            }
        }
        addafter(ShowMap)
        {
            field(GetLoc; GetLoc)
            {
                ApplicationArea = all;
                Editable = false;
                ShowCaption = false;
                Style = StrongAccent;
                StyleExpr = true;
                Visible = NewCont;
                Caption = 'Get Address';
                trigger OnDrillDown()
                var
                    GeoLocationTble: Record Geolocation;
                    apiresults: text;
                begin
                    // GeoLocation.SetHighAccuracy(true);
                    // if GeoLocation.RequestGeolocation() then
                    //     GeoLocation.GetGeolocation(Latitude, Longtude);
                    Location.RequestLocationAsync();
                    // apiresults := callGEOAPI();
                    // ReadJSON(apiresults);
                    // if Rec.Address = '' then
                    //     Rec.Address := Address
                    // else
                    //     Rec."Address 2" := Address;
                    // if Rec.City = '' then
                    //     Rec.City := City;
                    // if Rec."Country/Region Code" = '' then
                    //     Rec."Country/Region Code" := Country;
                    // Rec."Post Code" := PostCode;
                    // Rec.Modify();

                    GeoLocationTble.Init();
                    GeoLocationTble.ID := CreateGuid();
                    GeoLocationTble.Validate(Latitude, Latitude);
                    GeoLocationTble.Validate(Longitude, Longtude);
                    GeoLocationTble.Insert();
                    Rec.Validate(GeoLocation, GeoLocationTble.ID);
                    Rec.Modify();
                    currPage.Update();
                end;

            }
        }
        modify("Foreign Trade")
        {
            Visible = visible;
        }

        modify(Address)
        {
            trigger OnAfterValidate()
            begin
                CurrPage.Update();
            end;
        }
        modify(Name)
        {
            trigger OnAfterValidate()
            var

            begin
                if StrLen(Rec.Name) > 50 then
                    Error('The Field Name Should Be Greater or Equal to 50 characters');


            end;
        }

        modify("Mobile Phone No.")
        {
            trigger OnAfterValidate()
            var
                myInt: Integer;
            begin
                if Rec."Phone No." = '' then
                    Rec."Phone No." := Rec."Mobile Phone No.";

            end;
        }
    }


    procedure callGEOAPI(): Text
    var
        lat: text;
        lon: Text;

        client: HttpClient;
        Response: HttpResponseMessage;
        JSONResponse: Text;

    begin
        lat := Format(Latitude);
        lon := Format(Longtude);
        URL := 'https://api.geoapify.com/v1/geocode/reverse?lat=' + lat + '&lon=' + lon + '&format=json&apiKey=d548c5ed24604be6a9dd0d989631f783';
        if client.Get(URL, Response) then begin
            Response.Content.ReadAs(JSONResponse);
            exit(JSONResponse);
        end;
    end;

    procedure ReadJSON(response: Text)
    var
        dataobject: JsonObject;
        ResultsArray: JsonArray;
        resultsToken: jsontoken;
        ResultsObject: JsonObject;


    begin
        if dataobject.ReadFrom(response) then begin
            dataobject.Get('results', resultsToken);
            ResultsArray := resultsToken.AsArray();
            foreach resultsToken in ResultsArray do begin
                ResultsObject := resultsToken.AsObject();
                if ResultsObject.Contains('formatted') then
                    Address := Readobject(ResultsObject, 'formatted').AsText();
                if ResultsObject.Contains('city') then
                    City := Readobject(ResultsObject, 'city').AsText();
                if ResultsObject.Contains('country') then
                    Country := Readobject(ResultsObject, 'country').AsText();
                if ResultsObject.Contains('postcode') then
                    PostCode := Readobject(ResultsObject, 'postcode').AsText();

            end;
            // Message(StrSubstNo('address %1 \n city %2'), Address, City);

        end;
    end;

    procedure Readobject(jsonobject: JsonObject; jsonkey: text[100]): JsonValue
    var
        jsonToken: JsonToken;
    begin
        jsonobject.Get(jsonkey, jsonToken);
        exit(jsonToken.AsValue());
    end;

    trigger OnOpenPage()
    var
    begin
        Visible := true;
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then
            Visible := false;


        NewCont := true;
        if (Rec.Address <> '') OR (Rec."Address 2" <> '') then
            NewCont := false;

        if Location.IsAvailable() then begin
            Location := Location.Create();
            LocationAvailable := true;
        end;
        LocationOptions := LocationOptions.LocationOptions();
        LocationOptions.EnableHighAccuracy;//for on prem
        Location.RequestLocationAsync();

    end;

    trigger Location::LocationChanged(Location: DotNet Location)
    begin

        if Location.Status = 0 then begin
            Latitude := Location.Coordinate.Latitude;
            Longtude := Location.Coordinate.Longitude;
        end
        else
            Message('Position not available');
    end;


    var
        GetLoc: Label 'Get Current Address';
        OnlineMapMang: Codeunit "Online Map Management";
        Longtude: Decimal;
        Latitude: Decimal;
        GeoLocation: Codeunit System.Device.Geolocation;
        URL: Text;
        Address: Text;
        NewCont: Boolean;
        City: Text;
        Country: Text;
        PostCode: Text;
        UserSetup: Record "User Setup";
        Visible: Boolean;
        [RunOnClient]
        [WithEvents]
        Location: DotNet LocationProvider;
        LocationAvailable: Boolean;
        LocationOptions: DotNet UT_LocationOptions;

}
