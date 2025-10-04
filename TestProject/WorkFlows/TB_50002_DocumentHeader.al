table 50100 "Document Header"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
        }

        field(2; "Description"; Text[100])
        {
            Caption = 'Description';
        }

        field(4; "Status"; Enum "Purchase Document Status")
        {
            Caption = 'Status';
            DataClassification = ToBeClassified;

        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}
