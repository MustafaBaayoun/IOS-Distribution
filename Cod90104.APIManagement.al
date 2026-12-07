codeunit 90104 "API Management"
{
    var
        SalesSetup: Record "Sales & Receivables Setup";
        SetupRead: Boolean;
        CachedTokenKeyTxt: Label 'iCarryApiToken_V1', Locked = true;

    procedure CreateShipmentForOrder(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        Item: Record Item;
        RootJson: JsonObject;
        DropOffJson: JsonObject;
        ProductJson: JsonObject;
        ProductArray: JsonArray;
        ProductQTY: Integer;
        ResponseJson: JsonObject;
        IdToken: JsonToken;
        JsonPayloadText: Text;
        ApiResponseText: Text;
        ShipmentId: Text;
        CountryId: Integer;
        StateId: Integer;
        WarehouseId: Integer;
        MethodeID: Integer;
        methodeName: Text[100];
    begin
        SalesHeader.TestField("No.");
        SalesHeader.CalcFields("Amount Including VAT");
        GetSalesSetup();
        CountryId := GetCountryId(SalesHeader."Sell-to Country/Region Code");
        StateId := GetStateProvinceId(CountryId, SalesHeader."Sell-to City");
        WarehouseId := GetWarehouseId(SalesHeader."Location Code");
        GetCarrierMethode(SalesHeader, MethodeID, methodeName);
        RootJson.Add('ProcessOrder', true);
        RootJson.Add('ExternalId', SalesHeader."No.");
        RootJson.Add('pickupLocation', SalesHeader."Location Code");
        DropOffJson.Add('FirstName', SalesHeader."Sell-to Customer Name");
        DropOffJson.Add('LastName', '.');
        DropOffJson.Add('Email', SalesHeader."Sell-to E-Mail");
        DropOffJson.Add('PhoneNumber', SalesHeader."Sell-to Phone No.");
        DropOffJson.Add('Country', SalesHeader."Sell-to Country/Region Code");
        DropOffJson.Add('City', SalesHeader."Sell-to City");
        DropOffJson.Add('Address1', SalesHeader."Ship-to Address");
        DropOffJson.Add('Address2', SalesHeader."Ship-to Address 2");
        DropOffJson.Add('ZipPostalCode', SalesHeader."Ship-to Post Code");
        RootJson.Add('dropOffAddress', DropOffJson);
        SalesLine.Reset();
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if SalesLine.FindSet() then
            repeat
                Clear(ProductJson);
                Item.Get(SalesLine."No.");
                ProductQTY := SalesLine.Quantity;
                ProductJson.Add('ProductId', Item."Item ID");
                ProductJson.Add('WarehouseId', WarehouseId);
                ProductJson.add('Quantity', ProductQTY);
                ProductJson.Add('Color', '');
                ProductJson.Add('Size', '');
                ProductArray.Add(ProductJson);
            until SalesLine.Next() = 0;
        RootJson.Add('productDtos', ProductArray);
        RootJson.Add('CODAmount', SalesHeader."Amount Including VAT");
        RootJson.Add('COdCurrency', SalesHeader."Currency Code");
        RootJson.Add('ActualWeight', 1);
        RootJson.Add('PackageType', 'Product');
        RootJson.Add('Length', 1);
        RootJson.Add('Width', 1);
        RootJson.Add('Height', 1);
        RootJson.Add('VolumetricWeight', 1);
        RootJson.Add('Notes', SalesHeader."No.");
        RootJson.Add('SystemShipmentProvider', SalesSetup."System Shipment Provider");
        RootJson.Add('MethodId', MethodeID);
        RootJson.Add('MethodDescription', methodeName);
        RootJson.Add('Price', SalesHeader."Amount Including VAT");
        RootJson.Add('ParcelQuantity', ProductArray.Count());

        RootJson.WriteTo(JsonPayloadText);

        ApiResponseText :=
            ExecuteCommand(
                SalesSetup."Create Order Path",
                JsonPayloadText);
        if ResponseJson.ReadFrom(ApiResponseText) then begin

            if ResponseJson.Get('Id', IdToken) then begin
                ShipmentId := Format(IdToken.AsValue());

                Message(
                    'Shipment Created Successfully\\Shipment ID: %1',
                    ShipmentId);
                SalesHeader."External Document No." := ShipmentId;
                SalesHeader.Modify();
            end else
                Message(ApiResponseText);

        end else
            Error(ApiResponseText);
    end;

    procedure GetBillConfirmation(SalesHeader: Record "Sales Header")
    var
        RequestJson: JsonObject;
        JsonPayloadText: Text;
        ApiResponseText: Text;
        URL: Text[1000];
    begin
        SalesHeader.TestField("External Document No.");
        GetSalesSetup();
        URL := SalesSetup."Base URL" + StrSubstNo(SalesSetup."Download Bill Pdf Path", SalesHeader."External Document No.");
        Hyperlink(URL);
        Message('Check Your Downloads');
    end;



    local procedure ExecuteCommand(UrlCommand: Text; RequestBodyJson: Text): Text
    var
        FullUrl: Text;
    begin
        GetSalesSetup();

        FullUrl :=
            StrSubstNo(
                '%1/%2',
                SalesSetup."Base URL".TrimEnd('/'),
                UrlCommand.TrimStart('/'));

        exit(PostJson(FullUrl, RequestBodyJson, GetValidToken()));
    end;

    local procedure PostJson(Url: Text; PayloadText: Text; AuthToken: Text) ResponseText: Text
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        ResponseMessage: HttpResponseMessage;
    begin
        Content.WriteFrom(PayloadText);
        Content.GetHeaders(Headers);

        if Headers.Contains('Content-Type') then
            Headers.Remove('Content-Type');

        Headers.Add('Content-Type', 'application/json');

        if AuthToken <> '' then
            Client.DefaultRequestHeaders.Add(
                'Authorization',
                StrSubstNo('Bearer %1', AuthToken));

        if not Client.Post(Url, Content, ResponseMessage) then
            Error('Connection failed: %1', Url);

        ResponseMessage.Content().ReadAs(ResponseText);

        if not ResponseMessage.IsSuccessStatusCode() then
            Error(
                'API Error %1\%2',
                ResponseMessage.HttpStatusCode(),
                ResponseText);

        exit(ResponseText);
    end;

    local procedure GetValidToken(): Text
    var
        Token: Text;
    begin
        if IsolatedStorage.Get(CachedTokenKeyTxt, DataScope::Company, Token) then
            if Token <> '' then
                exit(Token);

        exit(FetchNewTokenFromServer());
    end;

    local procedure FetchNewTokenFromServer(): Text
    var
        RequestJson: JsonObject;
        ResponseJson: JsonObject;
        TokenToken: JsonToken;

        RequestText: Text;
        ResponseText: Text;
        NewToken: Text;
        AuthUrl: Text;
    begin
        GetSalesSetup();

        if (SalesSetup."API Email" = '') or (SalesSetup."API Password" = '') then
            Error('Missing API credentials.');

        RequestJson.Add('Email', SalesSetup."API Email");
        RequestJson.Add('Password', SalesSetup."API Password");

        RequestJson.WriteTo(RequestText);

        AuthUrl :=
            StrSubstNo(
                '%1/%2',
                SalesSetup."Base URL".TrimEnd('/'),
                SalesSetup."Auth Path".TrimStart('/'));

        ResponseText := PostJson(AuthUrl, RequestText, '');

        if ResponseJson.ReadFrom(ResponseText) then
            if ResponseJson.Get('token', TokenToken) then begin

                NewToken := TokenToken.AsValue().AsText();

                IsolatedStorage.Set(
                    CachedTokenKeyTxt,
                    NewToken,
                    DataScope::Company);

                exit(NewToken);
            end;

        Error('Token not found in auth response.');
    end;

    local procedure GetSalesSetup()
    begin
        if not SetupRead then begin
            SalesSetup.Get();
            SetupRead := true;
        end;
    end;

    local procedure GetWarehouseId(WarehouseName: Text): Integer
    var
        ResponseText: Text;

        RootObject: JsonObject;
        DataToken: JsonToken;
        DataArray: JsonArray;

        ItemToken: JsonToken;
        ItemObject: JsonObject;

        NameToken: JsonToken;
        IdToken: JsonToken;

        i: Integer;
    begin

        ResponseText :=
            ExecuteGetCommand(
                SalesSetup."Get Warehous Id Path");
        if not RootObject.ReadFrom(ResponseText) then
            Error('Invalid warehouse response (root is not JSON object).');
        if not RootObject.Get('Data', DataToken) then
            Error('Missing "Data" node in warehouse response.');
        DataArray := DataToken.AsArray();
        for i := 0 to DataArray.Count() - 1 do begin
            DataArray.Get(i, ItemToken);
            ItemObject := ItemToken.AsObject();
            if ItemObject.Get('Name', NameToken) then begin
                if LowerCase(NameToken.AsValue().AsText()) = LowerCase(WarehouseName) then begin
                    if ItemObject.Get('Id', IdToken) then
                        exit(IdToken.AsValue().AsInteger());
                end;
            end;
        end;

        Error('Warehouse %1 not found.', WarehouseName);
    end;

    local procedure GetCountryId(CountryName: Text): Integer
    var
        ResponseText: Text;
        JsonArray: JsonArray;
        JsonToken: JsonToken;
        JsonObject: JsonObject;
        NameToken: JsonToken;
        IdToken: JsonToken;
        i: Integer;
    begin
        ResponseText :=
            ExecuteGetCommand(
                SalesSetup."Get Coutnry Id Path");

        if not JsonArray.ReadFrom(ResponseText) then
            Error('Invalid country response.');

        for i := 0 to JsonArray.Count() - 1 do begin
            JsonArray.Get(i, JsonToken);
            JsonObject := JsonToken.AsObject();
            if JsonObject.Get('Name', NameToken) then
                if LowerCase(NameToken.AsValue().AsText()) = LowerCase(CountryName) then
                    if JsonObject.Get('Id', IdToken) then
                        exit(IdToken.AsValue().AsInteger());

            if JsonObject.Get('TwoLetterIsoCode', NameToken) then
                if LowerCase(NameToken.AsValue().AsText()) = LowerCase(CountryName) then
                    if JsonObject.Get('Id', IdToken) then
                        exit(IdToken.AsValue().AsInteger());

            if JsonObject.Get('ThreeLetterIsoCode', NameToken) then
                if LowerCase(NameToken.AsValue().AsText()) = LowerCase(CountryName) then
                    if JsonObject.Get('Id', IdToken) then
                        exit(IdToken.AsValue().AsInteger());
        end;

        Error('Country %1 not found.', CountryName);
    end;

    local procedure GetStateProvinceId(CountryId: Integer; StateName: Text): Integer
    var
        ResponseText: Text;
        JsonArray: JsonArray;
        JsonToken: JsonToken;
        JsonObject: JsonObject;

        IdToken: JsonToken;
        NameToken: JsonToken;
        i: Integer;
    begin
        ResponseText :=
            ExecuteGetCommand(
                StrSubstNo(
                    SalesSetup."Get State Id Path",
                    Format(CountryId)));

        if not JsonArray.ReadFrom(ResponseText) then
            Error('Invalid state response.');

        for i := 0 to JsonArray.Count() - 1 do begin
            JsonArray.Get(i, JsonToken);
            JsonObject := JsonToken.AsObject();

            if JsonObject.Get('name', NameToken) then
                if LowerCase(NameToken.AsValue().AsText()) = LowerCase(StateName) then
                    if JsonObject.Get('id', IdToken) then
                        exit(IdToken.AsValue().AsInteger());
        end;

        Error('State %1 not found.', StateName);
    end;

    local procedure GetCarrierMethode(SalesHeader: Record "Sales Header"; var MethodeID: integer; var MethodeName: Text[100])
    var

        TokenToken: JsonToken;
        Longitude: Decimal;
        Latitude: Decimal;
        i: Integer;
        GeolocId: Guid;
        Geotable: Record Geolocation;
        JsonObject: JsonObject;
        JsonArray: JsonArray;
        DimensionsObject: JsonObject;
        DropAddressObject: JsonObject;
        ParcelItemObject: JsonObject;
        ParcelArray: JsonArray;
        JsonToken: JsonToken;
        RequestText: Text;
        SalesLine: Record "Sales Line";
        Dimensions: Integer;
        JsonPayloadText: Text;
        ApiResponseText: Text;
        ResponseArray: JsonArray;
        Responseobject: JsonObject;
        GenledSt: Record "General Ledger Setup";
        Currcode: Code[10];

    begin
        GetSalesSetup();
        GenledSt.Get();
        SalesHeader.TestField("No.");
        SalesHeader.CalcFields("Amount Including VAT");
        GeolocId := GetLocationGuid(SalesHeader);
        if SalesHeader."Currency Code" = '' then
            Currcode := GenledSt."LCY Code"
        else
            Currcode := SalesHeader."Currency Code";
        SalesLine.Reset();
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if SalesLine.FindSet() then
            Dimensions := SalesLine.Count;
        if Geotable.Get(GeolocId) then begin
            Longitude := Geotable.Longitude;
            Latitude := Geotable.Latitude;
        end;
        JsonObject.Add('CODAmount', SalesHeader."Amount Including VAT");
        JsonObject.Add('COdCurrency', Currcode);
        JsonObject.Add('DropOffLocation', SalesHeader."Sell-to City");
        JsonObject.Add('ToLongitude', Longitude);
        JsonObject.Add('ToLatitude', Latitude);
        JsonObject.Add('ActualWeight', Dimensions);
        JsonObject.Add('PackageType', 'parcel');
        DimensionsObject.Add('Length', Dimensions);
        DimensionsObject.Add('Width', Dimensions);
        DimensionsObject.Add('Height', Dimensions);
        JsonObject.Add('Dimensions', DimensionsObject);
        DropAddressObject.Add('CountryCode', SalesHeader."Sell-to Country/Region Code");
        DropAddressObject.Add('City', SalesHeader."Sell-to City");
        JsonObject.Add('DropAddress', DropAddressObject);
        ParcelItemObject.Add('Quantity', Dimensions);
        ParcelItemObject.Add('Weight', Dimensions);
        ParcelItemObject.Add('Length', Dimensions);
        ParcelItemObject.Add('Width', Dimensions);
        ParcelItemObject.Add('Height', Dimensions);
        ParcelArray.Add(ParcelItemObject);
        JsonObject.Add('ParcelDimensionsList', ParcelArray);
        JsonObject.WriteTo(JsonPayloadText);
        ApiResponseText :=
          ExecuteCommand(
              SalesSetup."Get Method Id And Rates",
              JsonPayloadText);
        if ResponseArray.ReadFrom(ApiResponseText) then begin
            if ResponseArray.Count > 0 then begin
                // Get the first item from the response array
                ResponseArray.Get(0, JsonToken);
                ResponseObject := JsonToken.AsObject();

                if ResponseObject.Get('MethodId', JsonToken) then
                    MethodeID := JsonToken.AsValue().AsInteger();
                if ResponseObject.Get('MethodName', JsonToken) then
                    MethodeName := CopyStr(JsonToken.AsValue().AsText(), 1, 100);
            end;
        end
        else
            Error(ApiResponseText)
    end;


    local procedure GetLocationGuid(SalesHeader: Record "Sales Header"): Guid
    var
        Customer: Record Customer;
        SalesPerson: Record "Salesperson/Purchaser";
        salesrecsetup: Record "Sales & Receivables Setup";
    begin
        Customer.get(SalesHeader."Sell-to Customer No.");
        SalesPerson.get(SalesHeader."Salesperson Code");
        salesrecsetup.Get();
        if Customer.Geolocation.ToText() <> '' then
            exit(Customer.Geolocation);
        if SalesPerson."Main Geolocation Id".ToText() <> '' then
            exit(SalesPerson."Main Geolocation Id");
        exit(salesrecsetup."Default Geolocation Id");
    end;

    local procedure ExecuteGetCommand(Endpoint: Text): Text
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseText: Text;
        AuthToken: Text;
    begin
        GetSalesSetup();

        AuthToken := GetValidToken();

        Client.DefaultRequestHeaders.Add('Accept', 'application/json');
        Client.DefaultRequestHeaders.Add('Authorization', StrSubstNo('Bearer %1', AuthToken));

        if not Client.Get(SalesSetup."Base URL" + Endpoint, Response) then
            Error('HTTP GET failed: %1', Endpoint);

        Response.Content.ReadAs(ResponseText);

        if not Response.IsSuccessStatusCode() then
            Error(
                'API Error %1\%2',
                Response.HttpStatusCode(),
                ResponseText);

        exit(ResponseText);
    end;
}