pageextension 50100 "SP Doc. Attachment Factbox" extends "Doc. Attachment List Factbox"
{
    layout
    {
        addafter(Name)
        {
            field(SharePointLink; LinkCaption)
            {
                ApplicationArea = All;
                Caption = 'SharePoint Link';
                Editable = false;
                Style = StandardAccent;
                ToolTip = 'Opens the document in SharePoint.';

                trigger OnDrillDown()
                begin
                    if Rec."SharePoint Url" <> '' then
                        Hyperlink(Rec."SharePoint Url");
                end;
            }
        }
    }

    var
        LinkCaption: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec."SharePoint Url" <> '' then
            LinkCaption := 'Open'
        else
            LinkCaption := '';
    end;
}
