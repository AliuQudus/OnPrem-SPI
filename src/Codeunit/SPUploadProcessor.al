codeunit 50101 "SP Upload Processor"
{
    TableNo = "Job Queue Entry";
    Permissions =
        tabledata "SP Integration Setup" = R,
        tabledata "SP Upload Log" = RIM,
        tabledata "Document Attachment" = RM;

    trigger OnRun()
    begin
        ProcessPending();
    end;

    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", OnAfterInsertEvent, '', false, false)]
    local procedure OnAfterInsertAttachment(var Rec: Record "Document Attachment"; RunTrigger: Boolean)
    var
        Setup: Record "SP Integration Setup";
    begin
        if Rec.IsTemporary() then
            exit;
        if not Setup.Get() then
            exit;
        if not Setup.Enabled then
            exit;

        QueueAttachment(Rec);
    end;

    procedure EnqueueExisting(): Integer
    var
        DocAttachment: Record "Document Attachment";
        Counter: Integer;
    begin
        if DocAttachment.FindSet() then
            repeat
                if QueueAttachment(DocAttachment) then
                    Counter += 1;
            until DocAttachment.Next() = 0;
        exit(Counter);
    end;

    local procedure QueueAttachment(DocAttachment: Record "Document Attachment"): Boolean
    var
        Log: Record "SP Upload Log";
    begin
        Log.SetRange("Table ID", DocAttachment."Table ID");
        Log.SetRange("Document No.", DocAttachment."No.");
        Log.SetRange("Document Type", DocAttachment."Document Type");
        Log.SetRange("Line No.", DocAttachment."Line No.");
        Log.SetRange("Attachment ID", DocAttachment.ID);
        if not Log.IsEmpty() then
            exit(false);

        Log.Reset();
        Log.Init();
        Log."Table ID" := DocAttachment."Table ID";
        Log."Document No." := DocAttachment."No.";
        Log."Document Type" := DocAttachment."Document Type";
        Log."Line No." := DocAttachment."Line No.";
        Log."Attachment ID" := DocAttachment.ID;
        Log."File Name" := CopyStr(DocAttachment."File Name" + '.' + DocAttachment."File Extension", 1, MaxStrLen(Log."File Name"));
        Log.Status := Log.Status::Pending;
        Log."Created At" := CurrentDateTime();
        Log.Insert();
        exit(true);
    end;

    procedure ProcessPending()
    var
        Log: Record "SP Upload Log";
        Setup: Record "SP Integration Setup";
    begin
        if not Setup.Get() then
            exit;
        if not Setup.Enabled then
            exit;

        Log.SetRange(Status, Log.Status::Pending);
        Log.SetFilter(Attempts, '<5');
        if Log.FindSet(true) then
            repeat
                Log.Attempts += 1;
                if TryUpload(Log) then begin
                    Log.Status := Log.Status::Uploaded;
                    SaveLinkOnAttachment(Log);
                end else begin
                    Log."Error Message" := CopyStr(GetLastErrorText(), 1, MaxStrLen(Log."Error Message"));
                    if Log.Attempts >= 5 then
                        Log.Status := Log.Status::Error;
                end;
                Log.Modify();
                Commit();
            until Log.Next() = 0;
    end;

    // Fills in the link for files that were uploaded before the link was being saved.
    procedure BackfillLinks()
    var
        Log: Record "SP Upload Log";
    begin
        Log.SetRange(Status, Log.Status::Uploaded);
        Log.SetFilter("SharePoint Url", '<>%1', '');
        if Log.FindSet() then
            repeat
                SaveLinkOnAttachment(Log);
            until Log.Next() = 0;
    end;

    local procedure SaveLinkOnAttachment(Log: Record "SP Upload Log")
    var
        DocAttachment: Record "Document Attachment";
    begin
        if not DocAttachment.Get(Log."Table ID", Log."Document No.", Log."Document Type", Log."Line No.", Log."Attachment ID") then
            exit;
        DocAttachment."SharePoint Url" := Log."SharePoint Url";
        DocAttachment.Modify();
    end;

    [TryFunction]
    local procedure TryUpload(var Log: Record "SP Upload Log")
    var
        DocAttachment: Record "Document Attachment";
        GraphMgt: Codeunit "SP Graph Mgt";
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        OutS: OutStream;
        InS: InStream;
        FolderPath: Text;
    begin
        DocAttachment.Get(Log."Table ID", Log."Document No.", Log."Document Type", Log."Line No.", Log."Attachment ID");
        if not DocAttachment."Document Reference ID".HasValue() then
            Error('The attachment has no content.');

        TempBlob.CreateOutStream(OutS);
        DocAttachment.ExportToStream(OutS);
        TempBlob.CreateInStream(InS);

        RecRef.Open(Log."Table ID");
        FolderPath := GraphMgt.SanitiseSegment(RecRef.Name()) + '/' + GraphMgt.SanitiseSegment(Log."Document No.");
        RecRef.Close();

        Log."SharePoint Url" := CopyStr(
            GraphMgt.UploadFile(Log."File Name", FolderPath, InS, TempBlob.Length()),
            1, MaxStrLen(Log."SharePoint Url"));
    end;
}
