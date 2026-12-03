table 50101 "SP Upload Log"
{
    Caption = 'SharePoint Upload Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Table ID"; Integer) { }
        field(3; "Document No."; Code[20]) { }
        field(4; "Document Type"; Enum "Attachment Document Type") { }
        field(5; "Line No."; Integer) { }
        field(6; "Attachment ID"; Integer) { }
        field(7; "File Name"; Text[250]) { }
        field(8; Status; Option)
        {
            OptionMembers = Pending,Uploaded,Error;
        }
        field(9; "Error Message"; Text[2048]) { }
        field(10; "SharePoint Url"; Text[2048]) { ExtendedDatatype = URL; }
        field(11; Attempts; Integer) { }
        field(12; "Created At"; DateTime) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Status; Status) { }
    }
}