permissionset 50100 OnPremSPI
{
    Assignable = true;
    Caption = 'OnPremSPI', MaxLength = 30;
    Permissions =
        table "SP Upload Log" = X,
        tabledata "SP Upload Log" = RMID,
        table "SP Integration Setup" = X,
        tabledata "SP Integration Setup" = RMID,
        page "SP Upload Log" = X,
        page "SP Integration Setup" = X,
        codeunit "SP Graph Mgt" = X,
        codeunit "SP Upload Processor" = X;
}
