table 50100 "SP Integration Setup"
{
    Caption = 'SharePoint Integration Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; "Tenant Id"; Text[50]) { Caption = 'Tenant Id'; }
        field(3; "Client Id"; Text[50]) { Caption = 'Client Id'; }
        field(4; "Site Id"; Text[250]) { Caption = 'Site Id'; }
        field(5; "Drive Id"; Text[250]) { Caption = 'Drive (Library) Id'; }
        field(6; "Base Folder"; Text[250]) { Caption = 'Base Folder'; }
        field(7; Enabled; Boolean) { Caption = 'Enabled'; }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}