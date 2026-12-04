permissionset 50100 "SP INTEGRATION ADMIN"
{
    Access = Public;
    Assignable = true;
    Caption = 'SharePoint Integration - Administrator';

    Permissions =
        tabledata "SP Integration Setup" = RIMD,
        tabledata "SP Upload Log" = RIMD,
        tabledata "Document Attachment" = RM,
        table "SP Integration Setup" = X,
        table "SP Upload Log" = X,
        page "SP Integration Setup" = X,
        page "SP Upload Log" = X,
        codeunit "SP Graph Mgt" = X,
        codeunit "SP Upload Processor" = X;
}

permissionset 50101 "SP INTEGRATION VIEW"
{
    Access = Public;
    Assignable = true;
    Caption = 'SharePoint Integration - View Log';

    Permissions =
        tabledata "SP Upload Log" = R,
        table "SP Upload Log" = X,
        page "SP Upload Log" = X;
}
