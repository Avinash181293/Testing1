page 50000 SalesHeaderAPI
{
    PageType = API;
    Caption = 'SalesHeaderAPI';
    APIPublisher = 'Dataman';
    APIGroup = 'Sales';
    APIVersion = 'v1.0';
    EntityName = 'SalesHeaderAPI';
    EntitySetName = 'SalesHeaderAPI';
    SourceTable = 50000;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field(DocumentType; rec."Document Type")
                {
                    Caption = 'fieldCaption';

                }
                field(no; rec."No.")
                {
                    Caption = 'fieldCaption';

                }
                field(PostingDate; rec."Posting Date")
                {
                    Caption = 'fieldCaption';

                }
                field(SelltoCustomerNo; rec."Sell-to Customer No.")
                {
                    Caption = 'fieldCaption';

                }
                field(SelltoCustomerName; rec."Sell-to Customer Name")
                {
                    Caption = 'fieldCaption';

                }
            }
        }
    }
}