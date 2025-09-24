pageextension 50000 CustomerListExt extends 22
{
    layout
    {
        // Add changes to page layout here
    }

    actions
    {
        addafter("&Customer")
        {
            action(CustSync)
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                trigger OnAction()
                begin
                    SuncData.POSTSalesHeaderData();
                end;
            }
        }
        addafter("&Customer")
        {
            action(value)
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                begin
                    SuncData.MyProcedure1(5);
                end;
            }
            action(Refarence)
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                var
                    X: integer;
                begin
                    x := 5;
                    SuncData.MyProcedure(x);
                end;
            }
            action("Get Json")
            {
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                trigger OnAction()
                var
                    cuTest: Codeunit Testing;
                begin
                    cuTest.JsonReturn();
                end;
            }
        }
    }

    var
        myInt: Integer;
        SuncData: Codeunit 50000;
}