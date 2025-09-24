table 50001 "Key Test"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; MyField; Integer)
        {
            DataClassification = ToBeClassified;

        }
        field(2; MyField1; Date)
        {
            DataClassification = ToBeClassified;

        }
        field(3; Amount; Decimal)
        {
            DataClassification = ToBeClassified;

        }
        field(4; "My Guid"; Guid)
        {
            DataClassification = SystemMetadata;

        }

    }

    keys
    {
        key(Key1; MyField)
        {
            Clustered = true;
        }
        key(Key2; "My Guid")
        {
            SumIndexFields = Amount;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
        Status: Char;

    trigger OnInsert()
    begin
        if IsNullGuid("My Guid") then
            "My Guid" := CreateGuid();
    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}