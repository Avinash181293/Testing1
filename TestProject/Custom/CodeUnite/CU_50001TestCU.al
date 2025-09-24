codeunit 50001 Testing
{
    trigger OnRun()
    begin

    end;

    var
        HeaderJsonObject: JsonObject;
        JsonArray: JsonArray;
        LineJsonObject: JsonObject;
        JsonArrayCount: Integer;
        json_Text: Text;

    [EventSubscriber(ObjectType::Page, Page::"Req. Worksheet", OnActionGetSalesOrdersOnBeforeGetSalesOrderRunModal, '', false, false)]
    local procedure "Req. Worksheet_OnActionGetSalesOrdersOnBeforeGetSalesOrderRunModal"(var GetSalesOrder: Report "Get Sales Orders"; var RequisitionLine: Record "Requisition Line")
    begin
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnBeforePostSalesDoc, '', false, false)]
    local procedure "Sales-Post_OnBeforePostSalesDoc"(var Sender: Codeunit "Sales-Post"; var SalesHeader: Record "Sales Header"; CommitIsSuppressed: Boolean; PreviewMode: Boolean; var HideProgressWindow: Boolean; var IsHandled: Boolean; var CalledBy: Integer)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-post", OnBeforePostSalesDoc, '', true, true)]
    local procedure MyProcedure()
    begin

    end;

    [EventSubscriber(ObjectType::Page, Page::"Customer Card", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AfterCustomerNameValidate(var Rec: Record Customer)
    begin
        Message('Customer %1 name validated: %2', Rec."No.", Rec.Name);
    end;

    [IntegrationEvent(false, false)]
    procedure OnAfterProcessCustomer(Customer: Record Customer)
    begin

    end;

    procedure JsonReturn(): Text
    var
        emp: Record Employee;

    begin
        Clear(LineJsonObject);
        Clear(JsonArray);
        Clear(HeaderJsonObject);
        emp.SetLoadFields("No.", "First Name");
        if emp.FindFirst() then
            repeat
                Clear(LineJsonObject);
                LineJsonObject.Add('Employee No.', emp."No.");
                LineJsonObject.Add('Employee Name', emp.FullName());
                JsonArray.Add(LineJsonObject);
            until emp.Next() = 0;
        JsonArrayCount := JsonArray.Count;
        if JsonArrayCount <> 0 then
            HeaderJsonObject.Add('value', JsonArray)
        else begin
            Clear(LineJsonObject);
            LineJsonObject.Add('NoRecord', 'No Reecord');
            JsonArray.add(LineJsonObject);
            HeaderJsonObject.Add('value', JsonArray)
        end;
        JsonArray.WriteTo(json_Text);
        Message(json_Text);
        exit(json_Text);
    end;

}