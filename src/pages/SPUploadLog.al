
page 50101 "SP Upload Log"
{
    Caption = 'SharePoint Upload Log';
    PageType = List;
    ApplicationArea = All;
    SourceTable = "SP Upload Log";
    Editable = false;
    SourceTableView = order(descending);

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field("File Name"; Rec."File Name") { ApplicationArea = All; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; }
                field("Table ID"; Rec."Table ID") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; StyleExpr = StatusStyle; }
                field(Attempts; Rec.Attempts) { ApplicationArea = All; }
                field("Error Message"; Rec."Error Message") { ApplicationArea = All; }
                field("SharePoint Url"; Rec."SharePoint Url") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Retry)
            {
                Caption = 'Retry';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Pending;
                    Rec.Attempts := 0;
                    Rec."Error Message" := '';
                    Rec.Modify();
                end;
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Error:
                StatusStyle := 'Unfavorable';
            Rec.Status::Uploaded:
                StatusStyle := 'Favorable';
            else
                StatusStyle := 'Standard';
        end;
    end;
}
