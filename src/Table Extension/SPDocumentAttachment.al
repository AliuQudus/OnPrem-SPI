tableextension 50100 "SP Document Attachment" extends "Document Attachment"
{
    fields
    {
        field(50100; "SharePoint Url"; Text[2048])
        {
            Caption = 'SharePoint Link';
            ExtendedDatatype = URL;
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}
