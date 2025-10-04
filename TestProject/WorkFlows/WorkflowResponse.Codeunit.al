codeunit 50018 "Workflow Response Codeunit1"
{
    trigger OnRun()
    begin

    end;


    var
        PO: page "Requests to Approve";
        PO1: page "Workflow Templates";
        T: Record "Workflow Step";
        CodeWorkflowResponseHandling: Codeunit "Workflow Response Handling";
        ReleaseRequisitionRequestDocumentTxt: label 'Release the Document Request Document.';
        OpenRequisitionRequestDocumentTxt: label 'Open the Document Request Document.';
        WorkflowEventHandlingstn: Codeunit "Workflow Event Handling";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', true, true)]
    local procedure openDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DocumentHeader: Record "Document Header";
    begin
        case RecRef.Number of
            Database::"Document Header":
                begin
                    RecRef.SetTable(DocumentHeader);
                    if DocumentHeader.Status = DocumentHeader.Status::"Pending Approval" then begin
                        DocumentHeader.Status := DocumentHeader.Status::Open;
                        DocumentHeader.Modify();
                        Commit();
                    end;
                end;
        end;
        handled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', true, true)]
    local procedure releaseDocument(RecRef: RecordRef; var Handled: Boolean)
    var
        DocumentHeader: Record "Document Header";
        DocumentHeaderRequestCompany: Record "Document Header";
    begin
        case RecRef.Number of
            database::"Document Header":
                begin
                    RecRef.SetTable(DocumentHeader);
                    if DocumentHeader.Status = DocumentHeader.Status::"Pending Approval" then begin
                        DocumentHeader.validate(DocumentHeader.Status, DocumentHeader.Status::Released);

                        DocumentHeaderRequestCompany.Reset();
                        //recDocumentHeaderRequestCompany.SetRange("Document Type", recDocumentHeader."Document Type");
                        DocumentHeaderRequestCompany.SetRange(DocumentHeaderRequestCompany."No.", DocumentHeader."No.");
                        IF DocumentHeaderRequestCompany.FindFirst() then begin
                            DocumentHeaderRequestCompany.Status := DocumentHeaderRequestCompany.Status::Released;
                            DocumentHeaderRequestCompany.Modify(true);
                        end;

                    end;
                end;
        end;
        Handled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnAddWorkflowResponsePredecessorsToLibrary', '', false, false)]
    local procedure OnAddWorkflowResponsePredecessorsToLibraryCall(ResponseFunctionName: Code[128])
    var
        WorkFlowResponseHandling: Codeunit 1521;
        WorkFlowEventHandlingCust: Codeunit 50017;
    begin
        case ResponseFunctionName of
            WorkFlowResponseHandling.SetStatusToPendingApprovalCode:
                WorkFlowResponseHandling.AddResponsePredecessor(WorkFlowResponseHandling.SetStatusToPendingApprovalCode, WorkFlowEventHandlingCust.RunWorkflowOnSendDocumentHeaderDocForApprovalCode);
            WorkFlowResponseHandling.SendApprovalRequestForApprovalCode:
                WorkFlowResponseHandling.AddResponsePredecessor(WorkFlowResponseHandling.SendApprovalRequestForApprovalCode, WorkFlowEventHandlingCust.RunWorkflowOnSendDocumentHeaderDocForApprovalCode);
            WorkFlowResponseHandling.CancelAllApprovalRequestsCode:
                WorkFlowResponseHandling.AddResponsePredecessor(WorkFlowResponseHandling.CancelAllApprovalRequestsCode, WorkFlowEventHandlingCust.RunWorkflowOnCancelDocumentHeaderApprovalRequestCode);
            WorkFlowResponseHandling.OpenDocumentCode:
                WorkFlowResponseHandling.AddResponsePredecessor(WorkFlowResponseHandling.OpenDocumentCode, WorkFlowEventHandlingCust.RunWorkflowOnCancelDocumentHeaderApprovalRequestCode);
        end;
    end;
}
