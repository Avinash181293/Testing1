pageextension 50002 CustomerCardExt extends "Customer Card"
{
    layout
    {
        addlast(General)
        {
            field("Place of Export"; Rec."Place of Export")
            {
                ApplicationArea = all;
                Editable = true;
            }
        }
    }

    actions
    {

    }

    var
        myInt: Integer;
        SuncData: Codeunit 50000;
        VendLed: Record "Bank Account Ledger Entry";
}