codeunit 50000 SyncData
{
    trigger OnRun()
    begin

    end;

    var
        myInt: Integer;
        codMat: codeunit math;

    procedure CustomerSync() /// From OnPrem
    var
        WebClient: HttpClient;
        HttpResponse: HttpResponseMessage;
        HttpRequest: HttpRequestMessage;
        Content: HttpContent;
        HttpHeader: HttpHeaders;
        JSON: Text;
        JOBJ: JsonObject;
        JToken: JsonToken;
        AuthString: Text;
        Base64Convert: Codeunit "Base64 Convert";
    begin
        HttpRequest.Method('GET');
        HttpRequest.GetHeaders(HttpHeader);
        HttpRequest.SetRequestUri('http://20.204.84.203:7048/BC200/ODataV4/Company(''DATAMAN_2425'')/CustomerCard');
        // HttpHeader.Clear();
        HttpHeader.Add('Authorization', 'NTLM ' + Base64Convert.ToBase64('navision:Dcspl?@#$123'));
        WebClient.Send(HttpRequest, HttpResponse);
        HttpResponse.Content.ReadAs(JSON);
        if HttpResponse.IsSuccessStatusCode then begin
            HttpResponse.Content.ReadAs(JSON);
            JOBJ.ReadFrom(JSON);
            JOBJ.Get('value', JToken);
            Message(JToken.AsValue().AsText());
        end else
            Error(JSON);
    end;

    procedure CustomerSync2()
    var
        Httpclient: HttpClient;
        RequestMessage: HttpRequestMessage;
        ResponseMessage: HttpResponseMessage;
        RequestHeaders: HttpHeaders;
        Base64Convert: Codeunit "Base64 Convert";
        Response: Text;
    begin
        RequestMessage.SetRequestUri('http://20.204.84.203:7048/BC200/ODataV4/Company(''DATAMAN_2425'')/Customer_Api');
        RequestMessage.Method('GET');
        RequestHeaders.Add('Authorization', 'Basic ' + Base64Convert.ToBase64('navision:Dcspl?@#$123'));
        RequestMessage.GetHeaders(RequestHeaders);
        if Httpclient.Send(RequestMessage, ResponseMessage) then begin
            ResponseMessage.Content.ReadAs(Response);
            if responseMessage.IsSuccessStatusCode then begin
                Message(Response);
            end
            else
                Error(Response);
        end;
    end;

    procedure GetAuthenticatedData()
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        Content: HttpContent;
        RequestUri: Text;
        Json: text;
        Base64Convert: Codeunit "Base64 Convert";
    begin

        Request.SetRequestUri('http://20.204.84.203:7048/BC200/ODataV4/Company(''DATAMAN_2425'')/Customer_Api');
        Request.Method := 'GET';
        Headers := Client.DefaultRequestHeaders();
        Headers.Add('Authorization', GetAutroization());
        Headers.Add('Accept', 'application/json');
        Request.GetHeaders(Headers);
        if Client.Send(Request, Response) then begin
            if Response.IsSuccessStatusCode then begin
                Response.Content.ReadAs(Json);
                Message(Json);
            end
            else
                Message('Failed to retrieve data: %1', Response.ReasonPhrase);
        end;

    end;

    procedure GetAutroization() AuthString: text
    var
        Base64Convert: Codeunit "Base64 Convert";
    begin
        AuthString := StrSubstNo('%1:%2', 'navision', 'Dcspl?@#$123');
        AuthString := Base64Convert.ToBase64(AuthString);
        AuthString := StrSubstNo('NTLM %1', AuthString);
    end;

    procedure GetOAuthToken(): Text
    var
        client: HttpClient;
        cont: HttpContent;
        header: HttpHeaders;
        response: HttpResponseMessage;
        Jobject: JsonObject;
        tmpString: Text;
        TypeHelper: Codeunit "Type Helper";
        Client_ID: Text;
        Client_Secret: Text;
        grant_type: Text;
        scope: Text[10000];
        ResponseText: Text;
        ResponseObject: JsonObject;
        AccessToken: JsonToken;
    begin
        Client_ID := '334b3ff8-4df8-46c5-9d23-e6fa42944bca';
        Client_Secret := 'joW8Q~7MrzGXoxSd24T69~jgjZ1JOY4bwIYl4bTJ';
        grant_type := 'client_credentials';
        scope := 'https://api.businesscentral.dynamics.com/.default';

        tmpString := 'client_id=' + TypeHelper.UrlEncode(Client_ID) +
         '&client_secret=' + TypeHelper.UrlEncode(Client_Secret) +
         '&scope=' + TypeHelper.UrlEncode(scope) +
         '&grant_type=' + TypeHelper.UrlEncode(grant_type);

        cont.WriteFrom(tmpString);
        cont.ReadAs(tmpString);
        cont.GetHeaders(header);
        header.Add('charset', 'UTF-8');
        header.Remove('Content-Type');
        header.Add('Content-Type', 'application/x-www-form-urlencoded');
        client.Post('https://login.microsoftonline.com/ad0d3602-1e71-47b2-b2db-d2054338869a/oauth2/v2.0/token', cont, response);
        response.Content.ReadAs(ResponseText);
        if (response.IsSuccessStatusCode) then begin
            response.Content.ReadAs(ResponseText);
            ResponseObject.ReadFrom(ResponseText);
            ResponseObject.Get('access_token', AccessToken);
            // Message('Access Token: %1', AccessToken);
            exit(AccessToken.AsValue().AsText());
            //   Message(AccessToken.AsValue().AsText());
        end
        else
            Message(ResponseText);
    end;

    procedure SendCustomer(AuthPayload: Text)
    var
        Genralledgersetup: Record "General Ledger Setup";
        AuthURL: Text;
        Token: Text;
        date: Record Date;
    begin

        Genralledgersetup.Get();
        Token := GetOAuthToken();
        AuthURL := 'https://api.businesscentral.dynamics.com/v2.0/ad0d3602-1e71-47b2-b2db-d2054338869a/PowerAppsDemo/ODataV4/Company(''CRONUS%20IN'')/salesDocumentLines';
        SendRequestPOST(AuthPayload, Token, AuthURL);
    end;

    procedure SendRequestPOST(ContentTxt: text; Credential: Text; TargetUri: Text)
    var
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Client: HttpClient;
        Headers: HttpHeaders;
        Content: HttpContent;
        ResponseText: Text;
        ResponseObject: JsonObject;
    begin
        Request.Method := 'POST';
        Request.SetRequestUri(TargetUri);
        Request.GetHeaders(Headers);
        Headers.Add('Authorization', SecretText.SecretStrSubstNo('Bearer %1', Credential));
        Content.WriteFrom(ContentTxt);
        Content.GetHeaders(Headers);
        Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/json');
        Request.Content := Content;
        Client.Send(Request, Response);
        if Response.IsSuccessStatusCode then begin
            response.Content.ReadAs(ResponseText);
            ResponseObject.ReadFrom(ResponseText);
            //Message('Data Sync Successfully');
        end
        else begin
            Response.Content.ReadAs(ResponseText);
            Error(ResponseText);
        end;



    end;

    procedure POSTSalesHeaderData(): Text;
    var
        WebClient: HttpClient;
        HttpResponse: HttpResponseMessage;
        HttpRequest: HttpRequestMessage;
        Content: HttpContent;
        HttpHeader: HttpHeaders;
        JSON: Text;
        JOBJ: JsonObject;
        JOBJ2: JsonObject;
        JToken: JsonToken;
        APIURL: Text;
        Genralledgersetup: Record 98;
        token: Text;
        jarray: JsonArray;
        APIFilter: Text;
        SENDJSON: Text;

    begin
        token := 'Bearer ' + GetOAuthToken_DATAMANCLOUD();
        Genralledgersetup.Get();
        APIURL := 'https://api.businesscentral.dynamics.com/v2.0/ad0d3602-1e71-47b2-b2db-d2054338869a/PowerAppsDemo/ODataV4/Company(''CRONUS%20IN'')/SaleHeaderApi';
        HttpRequest.GetHeaders(HttpHeader);
        HttpRequest.SetRequestUri(APIURL);
        HttpHeader.Clear();
        HttpHeader.Add('Authorization', token);
        WebClient.Send(HttpRequest, HttpResponse);
        if HttpResponse.IsSuccessStatusCode then begin
            HttpResponse.Content.ReadAs(JSON);
            JOBJ.ReadFrom(JSON);
            JOBJ.Get('value', JToken);
            if JToken.IsArray then begin
                jarray := JToken.AsArray();
                FillDataToSalesHeader_Local(jOBJ, Jtoken, Jarray);
                POSTSalesLines();
                // jarray.WriteTo(SENDJSON);
                // SENDJSON := SENDJSON.Replace('[', '');
                //SENDJSON := SENDJSON.Replace(']', '');
                // Message(SENDJSON);
                //SendCustomer(SENDJSON);
                //exit(SENDJSON);
                //JOBJ.ReadFrom(SENDJSON);
                // JOBJ2.Get('DocumentType', JToken);
                // documenttype := JToken.AsValue().AsText();
            end;
            if JToken.IsObject then begin
                JOBJ := JToken.AsObject();
                FillDataToSalesHeader_Local(jOBJ, Jtoken, Jarray);
                POSTSalesLines();
                //JOBJ.WriteTo(SENDJSON);
                //SENDJSON := SENDJSON.Replace('[', '');
                //SENDJSON := SENDJSON.Replace(']', '');
                // SendCustomer(SENDJSON);
                // Message(SENDJSON);
                //exit(SENDJSON);
            end;

        end else begin
            HttpResponse.Content.ReadAs(JSON);
            Error(JSON);
        end;
    end;

    procedure POSTSalesLines(): Text;
    var
        WebClient: HttpClient;
        HttpResponse: HttpResponseMessage;
        HttpRequest: HttpRequestMessage;
        Content: HttpContent;
        HttpHeader: HttpHeaders;
        JSON: Text;
        JOBJ: JsonObject;
        JOBJ2: JsonObject;
        JToken: JsonToken;
        APIURL: Text;
        Genralledgersetup: Record 98;
        token: Text;
        jarray: JsonArray;
        APIFilter: Text;
        SENDJSON: Text;

    begin
        token := 'Bearer ' + GetOAuthToken_DATAMANCLOUD();
        Genralledgersetup.Get();
        APIURL := 'https://api.businesscentral.dynamics.com/v2.0/ad0d3602-1e71-47b2-b2db-d2054338869a/PowerAppsDemo/ODataV4/Company(''CRONUS%20IN'')/SalesLineApi';
        HttpRequest.GetHeaders(HttpHeader);
        HttpRequest.SetRequestUri(APIURL);
        HttpHeader.Clear();
        HttpHeader.Add('Authorization', token);
        WebClient.Send(HttpRequest, HttpResponse);
        if HttpResponse.IsSuccessStatusCode then begin
            HttpResponse.Content.ReadAs(JSON);
            JOBJ.ReadFrom(JSON);
            JOBJ.Get('value', JToken);
            if JToken.IsArray then begin
                jarray := JToken.AsArray();
                FillDataToSalesLine_Local(jOBJ, Jtoken, Jarray);
                // jarray.WriteTo(SENDJSON);
                // SENDJSON := SENDJSON.Replace('[', '');
                //SENDJSON := SENDJSON.Replace(']', '');
                // Message(SENDJSON);
                //SendCustomer(SENDJSON);
                //exit(SENDJSON);
                //JOBJ.ReadFrom(SENDJSON);
                // JOBJ2.Get('DocumentType', JToken);
                // documenttype := JToken.AsValue().AsText();
            end;
            if JToken.IsObject then begin
                JOBJ := JToken.AsObject();
                FillDataToSalesLine_Local(jOBJ, Jtoken, Jarray);
                //JOBJ.WriteTo(SENDJSON);
                //SENDJSON := SENDJSON.Replace('[', '');
                //SENDJSON := SENDJSON.Replace(']', '');
                // SendCustomer(SENDJSON);
                // Message(SENDJSON);
                //exit(SENDJSON);
            end;

        end else begin
            HttpResponse.Content.ReadAs(JSON);
            Error(JSON);
        end;
    end;

    procedure GetOAuthToken_DATAMANCLOUD(): Text
    var
        client: HttpClient;
        cont: HttpContent;
        header: HttpHeaders;
        response: HttpResponseMessage;
        Jobject: JsonObject;
        tmpString: Text;
        TypeHelper: Codeunit "Type Helper";
        Client_ID: Text;
        Client_Secret: Text;
        grant_type: Text;
        scope: Text[10000];
        ResponseText: Text;
        ResponseObject: JsonObject;
        AccessToken: JsonToken;
    begin
        Client_ID := 'ed71975f-f8b1-45b9-ad11-40d7fdb22bb5';
        Client_Secret := 'pwP8Q~v7wA4qTzPGVgZ8a.glusS-ctW4i-CnhaS0';
        grant_type := 'client_credentials';
        scope := 'https://api.businesscentral.dynamics.com/.default';

        tmpString := 'client_id=' + TypeHelper.UrlEncode(Client_ID) +
         '&client_secret=' + TypeHelper.UrlEncode(Client_Secret) +
         '&scope=' + TypeHelper.UrlEncode(scope) +
         '&grant_type=' + TypeHelper.UrlEncode(grant_type);

        cont.WriteFrom(tmpString);
        cont.ReadAs(tmpString);
        cont.GetHeaders(header);
        header.Add('charset', 'UTF-8');
        header.Remove('Content-Type');
        header.Add('Content-Type', 'application/x-www-form-urlencoded');
        client.Post('https://login.microsoftonline.com/ad0d3602-1e71-47b2-b2db-d2054338869a/oauth2/v2.0/token', cont, response);
        response.Content.ReadAs(ResponseText);
        if (response.IsSuccessStatusCode) then begin
            response.Content.ReadAs(ResponseText);
            ResponseObject.ReadFrom(ResponseText);
            ResponseObject.Get('access_token', AccessToken);
            // Message('Access Token: %1', AccessToken);
            exit(AccessToken.AsValue().AsText());
            //  Message(AccessToken.AsValue().AsText());
        end
        else
            Error('Failed to connect  API to Authenticate Token');
    end;

    procedure FillDataToSalesHeader_Local(jOBJ: JsonObject; Jtoken: JsonToken; Jarray: JsonArray)
    var
        myInt: Integer;
        SalesHeader: Record "Sales Header";
        documenttype: Text;
        DoctypeEnum: Enum "Sales Document Type";
        PostingDate: Text;
        DocNo: Code[20];
    begin
        foreach JToken in jarray do begin
            JOBJ := JToken.AsObject();

            if JOBJ.get('DocumentType', JToken) then begin
                documenttype := JToken.AsValue().AsText();
                if documenttype = 'Quote' then
                    DoctypeEnum := "Sales Document Type"::Quote;
                if documenttype = 'Order' then
                    DoctypeEnum := "Sales Document Type"::Order;
                if documenttype = 'Invoice' then
                    DoctypeEnum := "Sales Document Type"::Invoice;
                if documenttype = 'Credit Memo' then
                    DoctypeEnum := "Sales Document Type"::"Credit Memo";
                if documenttype = 'Blanket Order' then
                    DoctypeEnum := "Sales Document Type"::"Blanket Order";
                if documenttype = 'Return Order' then
                    DoctypeEnum := "Sales Document Type"::"Return Order";

                if JOBJ.get('no', JToken) then begin
                    DocNo := JToken.AsValue().AsText();

                    SalesHeader.Reset();
                    SalesHeader.SetFilter("Document Type", '%1', DoctypeEnum);
                    SalesHeader.SetFilter("No.", '%1', DocNo);
                    if SalesHeader.FindFirst() then begin
                        if JOBJ.get('PostingDate', JToken) then begin
                            PostingDate := JToken.AsValue().AsText();
                            Evaluate(SalesHeader."Posting Date", PostingDate);
                        end;
                        if JOBJ.get('SelltoCustomerNo', JToken) then
                            SalesHeader."Sell-to Customer No." := JToken.AsValue().AsText();
                        if JOBJ.get('SelltoCustomerName', JToken) then
                            SalesHeader."Sell-to Customer Name" := JToken.AsValue().AsText();
                        SalesHeader.Modify();
                    end
                    else begin
                        SalesHeader.Init();
                        SalesHeader."Document Type" := DoctypeEnum;
                        SalesHeader."No." := DocNo;
                        if JOBJ.get('PostingDate', JToken) then begin
                            PostingDate := JToken.AsValue().AsText();
                            Evaluate(SalesHeader."Posting Date", PostingDate);
                        end;
                        if JOBJ.get('SelltoCustomerNo', JToken) then
                            SalesHeader."Sell-to Customer No." := JToken.AsValue().AsText();
                        if JOBJ.get('SelltoCustomerName', JToken) then
                            SalesHeader."Sell-to Customer Name" := JToken.AsValue().AsText();
                        SalesHeader.Insert();
                    end;
                end;
            end;
        end;
    end;


    procedure FillDataToSalesLine_Local(jOBJ: JsonObject; Jtoken: JsonToken; Jarray: JsonArray)
    var
        myInt: Integer;
        SalesLine: Record "Sales Line";
        documenttype: Text;
        DoctypeEnum: Enum "Sales Document Type";
        DocNo: Code[20];
        LineNo: Integer;
        TypeText: Text;
        TypeEnum: Enum "Sales Line Type";
    begin
        foreach JToken in jarray do begin
            JOBJ := JToken.AsObject();
            DocNo := '';
            LineNo := 0;
            if JOBJ.get('DocumentType', JToken) then begin
                documenttype := JToken.AsValue().AsText();
                if documenttype = 'Quote' then
                    DoctypeEnum := "Sales Document Type"::Quote;
                if documenttype = 'Order' then
                    DoctypeEnum := "Sales Document Type"::Order;
                if documenttype = 'Invoice' then
                    DoctypeEnum := "Sales Document Type"::Invoice;
                if documenttype = 'Credit Memo' then
                    DoctypeEnum := "Sales Document Type"::"Credit Memo";
                if documenttype = 'Blanket Order' then
                    DoctypeEnum := "Sales Document Type"::"Blanket Order";
                if documenttype = 'Return Order' then
                    DoctypeEnum := "Sales Document Type"::"Return Order";

                if JOBJ.get('DocumentNo', JToken) then begin
                    DocNo := JToken.AsValue().AsText();
                    if jOBJ.Get('LineNo', Jtoken) then
                        LineNo := Jtoken.AsValue().AsInteger();


                    if JOBJ.get('Type', JToken) then begin
                        TypeText := JToken.AsValue().AsText();
                        if TypeText = ' ' then
                            TypeEnum := "Sales Line Type"::" ";

                        if TypeText = 'G/L Account' then
                            TypeEnum := "Sales Line Type"::"G/L Account";

                        if TypeText = 'Item' then
                            TypeEnum := "Sales Line Type"::Item;

                        if TypeText = 'Resource' then
                            TypeEnum := "Sales Line Type"::Resource;

                        if TypeText = 'Fixed Asset' then
                            TypeEnum := "Sales Line Type"::"Fixed Asset";

                        if TypeText = 'Charge (Item)' then
                            TypeEnum := "Sales Line Type"::"Charge (Item)";

                        if TypeText = 'Allocation Account' then
                            TypeEnum := "Sales Line Type"::"Allocation Account";
                    end;
                    SalesLine.Reset();
                    SalesLine.SetFilter("Document Type", '%1', DoctypeEnum);
                    SalesLine.SetFilter("Document No.", '%1', DocNo);
                    SalesLine.SetFilter("Line No.", '%1', LineNo);
                    if SalesLine.FindFirst() then begin
                        SalesLine.Type := TypeEnum;
                        if JOBJ.get('No', JToken) then
                            SalesLine."No." := JToken.AsValue().AsText();
                        if JOBJ.get('Quantity', JToken) then
                            SalesLine.Quantity := JToken.AsValue().AsDecimal();
                        if JOBJ.get('UnitCost', JToken) then
                            SalesLine."Unit Cost" := JToken.AsValue().AsDecimal();
                        SalesLine.Modify();
                    end
                    else begin
                        SalesLine.Init();
                        SalesLine."Document Type" := DoctypeEnum;
                        SalesLine."Document No." := DocNo;
                        LineNo := LineNo;
                        SalesLine.Type := TypeEnum;
                        if JOBJ.get('No', JToken) then
                            SalesLine."No." := JToken.AsValue().AsText();
                        if JOBJ.get('Quantity', JToken) then
                            SalesLine.Quantity := JToken.AsValue().AsDecimal();
                        if JOBJ.get('UnitCost', JToken) then
                            SalesLine."Unit Cost" := JToken.AsValue().AsDecimal();
                        SalesLine.Insert();
                    end;
                end;
            end;
        end;
    end;

    // Call By Value and reference

    procedure MyProcedure(var x: Integer): Integer
    var
        myInt: Integer;
    begin
        X := 0;
        X := 1;
        exit(x);
    end;

    procedure MyProcedure1(x: Integer): Integer
    var
        myInt: Integer;
    begin
        X := 0;
        X := 2;
        exit(x);
    end;

    local procedure MyProcedure_Test()
    var
        myInt: Integer;
    begin
        ///Testing Procedure
    end;

    local procedure MyProcedure_Test1()
    var
        myInt: Integer;
    begin
        ///Testing Procedure1
    end;
}