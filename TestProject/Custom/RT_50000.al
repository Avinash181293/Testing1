report 50124 MyWordReport
{
    WordMergeDataItem = Customer; // Set this if you want to iterate the report layout over each customer
                                  // Maybe also set other report properties
    DefaultRenderingLayout = MyWordLayout;

    dataset
    {
        dataitem(Customer; Customer)
        {
            column(Name; Name)
            {
            }
            column(No_; "No.")
            {
            }
        }
    }

    rendering
    {
        layout(MyWordLayout)
        {
            Type = Word;
            Caption = 'Customer list for print';
            Summary = 'Customer list in Word that is designed for printing.';
            LayoutFile = 'MyWordReport.docx';
        }
    }
}