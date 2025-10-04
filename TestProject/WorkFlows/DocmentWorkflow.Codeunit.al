codeunit 50016 DocmentWorkflow
{
    trigger OnRun()
    begin

    end;

    var
        DocumentHeader: Record "Document Header";
        DocumentPrePostCheckErr: Label 'Document Request %1 must be approved and released before you can perform this action.', Comment = '%1=Document Request no., e.g. Document Request No. 321 must be approved...';

    procedure CheckDocumentHeaderApprovalsWorkflowEnabled(VAR DocumentHeader: Record "Document Header"): Boolean
    var
        NoWorkflowEnabledErr: Label 'No approval workflow for this record type is enabled.';
    begin
        IF NOT IsDocumentHeaderApprovalsWorkflowEnabled(DocumentHeader) THEN
            ERROR(NoWorkflowEnabledErr);
        EXIT(TRUE);

    end;

    procedure IsDocHeaderPendingApproval(var DocumentHeader: Record "Document Header"): Boolean
    begin
        if DocumentHeader.Status <> DocumentHeader.Status::Open then
            exit(false);

        exit(IsDocumentHeaderApprovalsWorkflowEnabled(DocumentHeader));
    end;

    procedure IsDocumentHeaderApprovalsWorkflowEnabled(VAR DocumentHeader: Record "Document Header"): Boolean
    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
        ExtendedCodeunit: Codeunit WorkflowExtenedCodeunit1;
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        EXIT(WorkflowManagement.CanExecuteWorkflow(DocumentHeader, ExtendedCodeunit.RunWorkflowOnSendDocumentHeaderDocForApprovalCode()));
    end;

    procedure PrePostApprovalCheckReq(var DocHeader: Record "Document Header"): Boolean
    begin
        if IsDocHeaderPendingApproval(DocumentHeader) then
            Error(DocumentPrePostCheckErr, DocHeader."No.");
        exit(true);
    end;

    [IntegrationEvent(false, false)]
    procedure OnCancelDocumentHeaderApprovalRequest(VAR DocumentHeader: Record "Document Header")
    begin

    end;

    [IntegrationEvent(false, false)]
    procedure OnSendDocumentHeaderDocForApproval(VAR DocumentHeader: Record "Document Header")
    begin
    end;
}
