page 50100 "SP Integration Setup"
{
    Caption = 'SharePoint Integration Setup';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "SP Integration Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Enabled; Rec.Enabled) { ApplicationArea = All; }
                field("Tenant Id"; Rec."Tenant Id")
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field("Client Id"; Rec."Client Id")
                {
                    ApplicationArea = All;
                    ExtendedDatatype = Masked;
                }
                field(ClientSecretField; ClientSecret)
                {
                    ApplicationArea = All;
                    Caption = 'Client Secret';
                    ExtendedDatatype = Masked;
                    ToolTip = 'Stored in isolated storage, never in a table.';

                    trigger OnValidate()
                    begin
                        IsolatedStorage.Set(SPGraphMgt.SecretKey(), ClientSecret, DataScope::Company);
                        Clear(ClientSecret);
                        Message('Client secret saved.');
                    end;
                }
                field("Site Id"; Rec."Site Id") { ApplicationArea = All; }
                field("Drive Id"; Rec."Drive Id") { ApplicationArea = All; }
                field("Base Folder"; Rec."Base Folder") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestConnection)
            {
                Caption = 'Test Connection';
                ApplicationArea = All;
                Image = ValidateEmailLoggingSetup;

                trigger OnAction()
                begin
                    SPGraphMgt.TestConnection();
                    Message('Connected to SharePoint successfully.');
                end;
            }
            action(QueueExisting)
            {
                Caption = 'Queue Existing Attachments';
                ApplicationArea = All;
                Image = Import;

                trigger OnAction()
                var
                    Processor: Codeunit "SP Upload Processor";
                begin
                    Message('%1 attachment(s) queued.', Processor.EnqueueExisting());
                end;
            }
            action(ProcessNow)
            {
                Caption = 'Process Pending Now';
                ApplicationArea = All;
                Image = Start;

                trigger OnAction()
                begin
                    Codeunit.Run(Codeunit::"SP Upload Processor");
                end;
            }
            action(ViewLog)
            {
                Caption = 'Upload Log';
                ApplicationArea = All;
                Image = Log;
                RunObject = page "SP Upload Log";
            }
            action(BackfillLinks)
            {
                Caption = 'Backfill Links';
                ApplicationArea = All;
                Image = UpdateDescription;
                visible = false;

                trigger OnAction()
                var
                    Processor: Codeunit "SP Upload Processor";
                begin
                    Processor.BackfillLinks();
                    Message('Links updated.');
                end;
            }
        }

        area(Promoted)
        {
            actionref(TestConnection_Promote; TestConnection) { }
            actionref(QueueExisting_Promoted; QueueExisting) { }
            actionref(ProcessNow_Promoted; ProcessNow) { }
            actionref(ViewLog_Promoted; ViewLog) { }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;

    var
        SPGraphMgt: Codeunit "SP Graph Mgt";
        ClientSecret: Text;
}