xmlport 50000 "Global Import Sales"
{
    Direction = Import;
    FieldDelimiter = '<None>';
    Format = VariableText;
    FormatEvaluate = Legacy;
    TableSeparator = '<NewLine>';
    TextEncoding = MSDOS;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {

            tableelement(SalesHeader; "Sales Header")
            {
                textelement("DocumentType")
                {

                }
                textelement(No)
                {

                }
                textelement(SellToCustomerNo)
                {

                }
                textelement(PostingDate)
                {

                }
                textelement(LocationCode)
                {

                }
                textelement(ReferenceOrderNo)
                {

                }
                textelement(NextOrderDate)
                {

                }
                textelement(LineNo)
                {

                }
                textelement(Type)
                {

                }
                textelement(ItemNo)
                {

                }
                textelement(Description)
                {

                }

                textelement(Quantity)
                {

                }
                textelement(UnitPrice)
                {
                }
                trigger OnAfterInsertRecord()
                var
                    myInt: Integer;
                begin
                    SalesHeader.init();

                    if DocumentType = 'Quote' then
                        Doctype := Doctype::Quote
                    else if DocumentType = 'Order' then
                        Doctype := Doctype::Order
                    else if DocumentType = 'Invoice' then
                        Doctype := Doctype::Invoice
                    else if DocumentType = 'Credit Memo' then
                        Doctype := Doctype::"Credit Memo"
                    else if DocumentType = 'Blanket Order' then
                        Doctype := Doctype::"Blanket Order"
                    else if DocumentType = 'Return Order' then
                        Doctype := Doctype::"Return Order";

                    SalesHeader.Validate("Document Type", Doctype);
                    SalesHeader.Validate("No.", No);
                    SalesHeader.Validate("Sell-to Customer No.", SellToCustomerNo);
                    Evaluate(POdate, PostingDate);
                    SalesHeader.validate("Posting Date", POdate);
                    // SalesHeader.Validate("reference Order No.", ReferenceOrderNo);
                    Evaluate(NextOrderDate1, NextOrderDate);
                    //SalesHeader.Validate("Next Order Date", NextOrderDate1);
                    SalesHeader.Insert();
                    SalesLine.init();
                    SalesLine.Validate("Document Type", Doctype);
                    SalesLine.Validate("Document No.", No);
                    Evaluate(LineNo1, LineNo);
                    SalesLine.Validate("Line No.", LineNo1);
                    if Type = '' then
                        Type1 := Type1::" "
                    else if type = 'G/L Account' then
                        Type1 := Type1::"G/L Account"
                    else if type = 'Item' then
                        Type1 := Type1::Item
                    else if type = 'Resource' then
                        Type1 := Type1::Resource
                    else if type = 'Fixed Asset' then
                        Type1 := Type1::"Fixed Asset"
                    else if type = 'Charge (Item)' then
                        Type1 := Type1::"Charge (Item)"
                    else if type = 'Allocation Account' then
                        Type1 := Type1::"Allocation Account";
                    SalesLine.Validate("Type", Type1);
                    SalesLine.Validate("No.", ItemNo);
                    SalesLine.Validate(Description, Description);
                    Evaluate(qty, Quantity);
                    SalesLine.Validate(Quantity, qty);
                    Evaluate(unitPrice1, UnitPrice);
                    SalesLine.Validate("Unit Price", unitPrice1);
                    SalesLine.Insert();

                end;
            }

        }
    }



    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                    // field(Name; SourceExpression)
                    // {

                    // }
                }
            }
        }

        actions
        {
            area(processing)
            {
                action(ActionName)
                {

                }
            }
        }
    }

    var
        myInt: Integer;
        SalesLine: Record "Sales Line";
        POdate: Date;
        Doctype: Enum "Sales Document Type";
        NextOrderDate1: Date;
        LineNo1: Integer;
        Type1: Enum "Sales Line Type";
        qty: Decimal;
        unitPrice1: Decimal;

}