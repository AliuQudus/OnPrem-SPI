codeunit 50100 "SP Graph Mgt"
{
    Permissions = tabledata "SP Integration Setup" = R;

    var
        SecretKeyTok: Label 'SPIntClientSecret', Locked = true;
        TokenUrlTxt: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token', Locked = true;
        GraphScopeTxt: Label 'https://graph.microsoft.com/.default', Locked = true;
        DriveUrlTxt: Label 'https://graph.microsoft.com/v1.0/drives/%1', Locked = true;
        UploadUrlTxt: Label 'https://graph.microsoft.com/v1.0/drives/%1/root:/%2:/content?@microsoft.graph.conflictBehavior=rename', Locked = true;
        MaxSimpleUploadBytes: Integer;

    procedure SecretKey(): Text
    begin
        exit(SecretKeyTok);
    end;

    procedure GetAccessToken(): Text
    var
        Setup: Record "SP Integration Setup";
        Uri: Codeunit Uri;
        Client: HttpClient;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        Json: JsonObject;
        TokenJson: JsonToken;
        Secret: Text;
        Body: Text;
        ResponseText: Text;
    begin
        Setup.Get();
        Setup.TestField("Tenant Id");
        Setup.TestField("Client Id");
        if not IsolatedStorage.Get(SecretKeyTok, DataScope::Company, Secret) then
            Error('The client secret has not been set up.');

        Body := 'grant_type=client_credentials' +
                '&client_id=' + Uri.EscapeDataString(Setup."Client Id") +
                '&client_secret=' + Uri.EscapeDataString(Secret) +
                '&scope=' + Uri.EscapeDataString(GraphScopeTxt);

        Content.WriteFrom(Body);
        Content.GetHeaders(ContentHeaders);
        ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/x-www-form-urlencoded');

        if not Client.Post(StrSubstNo(TokenUrlTxt, Setup."Tenant Id"), Content, Response) then
            Error('Could not reach Microsoft Entra ID. Check outbound HTTPS and Allow HttpClient Requests.');

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('Token request failed (%1): %2', Response.HttpStatusCode(), ResponseText);

        Json.ReadFrom(ResponseText);
        Json.Get('access_token', TokenJson);
        exit(TokenJson.AsValue().AsText());
    end;

    procedure TestConnection()
    var
        Setup: Record "SP Integration Setup";
        Client: HttpClient;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        ResponseText: Text;
    begin
        Setup.Get();
        Setup.TestField("Drive Id");
        Client.DefaultRequestHeaders().Add('Authorization', 'Bearer ' + GetAccessToken());
        if not Client.Get(StrSubstNo(DriveUrlTxt, Setup."Drive Id"), Response) then
            Error('Could not reach Microsoft Graph.');
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('Drive check failed (%1): %2', Response.HttpStatusCode(), ResponseText);
    end;

    // Simple upload: Graph allows up to 4 MB per PUT. Larger files need an upload session (not implemented yet).
    procedure UploadFile(FileName: Text; FolderPath: Text; var FileInStream: InStream; FileSize: Integer): Text
    var
        Setup: Record "SP Integration Setup";
        Client: HttpClient;
        Request: HttpRequestMessage;
        RequestHeaders: HttpHeaders;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
        Response: HttpResponseMessage;
        Json: JsonObject;
        UrlJson: JsonToken;
        ResponseText: Text;
        FullPath: Text;
    begin
        MaxSimpleUploadBytes := 4 * 1024 * 1024;
        if FileSize > MaxSimpleUploadBytes then
            Error('%1 is larger than 4 MB. Kindly reduce the size or upload a different document.', FileName);

        Setup.Get();
        Setup.TestField("Drive Id");

        FullPath := EscapePath(Setup."Base Folder" + '/' + FolderPath + '/' + FileName);

        Content.WriteFrom(FileInStream);
        Content.GetHeaders(ContentHeaders);
        ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/octet-stream');

        Request.Method := 'PUT';
        Request.SetRequestUri(StrSubstNo(UploadUrlTxt, Setup."Drive Id", FullPath));
        Request.GetHeaders(RequestHeaders);
        RequestHeaders.Add('Authorization', 'Bearer ' + GetAccessToken());
        Request.Content := Content;

        if not Client.Send(Request, Response) then
            Error('Could not reach Microsoft Graph.');

        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('Upload failed (%1): %2', Response.HttpStatusCode(), ResponseText);

        Json.ReadFrom(ResponseText);
        if Json.Get('webUrl', UrlJson) then
            exit(UrlJson.AsValue().AsText());
        exit('');
    end;

    procedure SanitiseSegment(Segment: Text): Text
    begin
        exit(DelChr(Segment, '=', '#%&*:<>?\|"~{}/'));
    end;

    local procedure EscapePath(FolderPath: Text): Text
    var
        Uri: Codeunit Uri;
        Segment: Text;
        Result: Text;
    begin
        foreach Segment in FolderPath.Split('/') do
            if Segment <> '' then begin
                if Result <> '' then
                    Result += '/';
                Result += Uri.EscapeDataString(Segment);
            end;
        exit(Result);
    end;

}
