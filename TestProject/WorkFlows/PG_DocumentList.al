page 50100 "Document List"
{
    PageType = List;
    SourceTable = "Document Header";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; rec."No.") { ApplicationArea = All; }
                field(Description; rec.Description) { ApplicationArea = All; }
                field(Status; rec.Status) { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(processing)
        {
            group("Request Approval")
            {
                action("Send Approval Request")
                {
                    ApplicationArea = All;
                    Ellipsis = true;
                    Enabled = not SendApproval and CanRequestApprovalForFlow;
                    Image = SendApprovalRequest;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = True;
                    trigger OnAction()
                    var
                        ApprovalMgmt: Codeunit DocmentWorkflow;
                    begin
                        if Rec.Status = Rec.Status::Open then begin
                            if ApprovalMgmt.CheckDocumentHeaderApprovalsWorkflowEnabled(Rec) then
                                ApprovalMgmt.OnSendDocumentHeaderDocForApproval(Rec);
                        end;
                    end;
                }

                action(CancelApprovalRequest)
                {
                    ApplicationArea = Basic;
                    Caption = 'Cancel Approval Re&quest';
                    Ellipsis = true;
                    Enabled = (Rec."Status" = Rec."Status"::"Pending Approval");
                    Image = Cancel;
                    Promoted = true;
                    PromotedCategory = Process;
                    PromotedIsBig = True;
                    trigger OnAction()
                    var
                        ApprovalMgmt: Codeunit DocmentWorkflow;
                    begin
                        ApprovalMgmt.OnCancelDocumentHeaderApprovalRequest(Rec);
                        Message('Cancel Approval');
                    End;
                }
            }
            group(Approval)
            {
                Caption = 'Approval';
                action(Approve)
                {
                    ApplicationArea = All;
                    Caption = 'Approve';
                    Image = Approve;
                    ToolTip = 'Approve the requested changes.';
                    Visible = OpenApprovalEntriesExistForCurrUser;
                    ShortcutKey = 'F8';
                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        ApprovalsMgmt.ApproveRecordApprovalRequest(Rec.RecordId);
                    end;
                }
                action(Reject)
                {
                    ApplicationArea = All;
                    Caption = 'Reject';
                    Image = Reject;
                    ToolTip = 'Reject the approval request.';
                    Visible = OpenApprovalEntriesExistForCurrUser;

                    trigger OnAction()
                    var
                        ApprovalCommentLine: Record "Approval Comment Line";
                        ApprovalEnty: Record "Approval Entry";
                        ApprovalComments: Page "Approval Comments";
                    begin
                        ApprovalEnty.Reset();
                        ApprovalEnty.SetRange("Document No.", Rec."No.");
                        ApprovalEnty.FindFirst();
                        ApprovalCommentLine.Reset();
                        ApprovalCommentLine.SetRange("Record ID to Approve", ApprovalEnty."Record ID to Approve");
                        ApprovalCommentLine.SetRange("Table ID", Database::"Document Header");
                        ApprovalComments.SetTableView(ApprovalCommentLine);
                        ApprovalComments.Editable := True;
                        ApprovalComments.SetWorkflowStepInstanceID(ApprovalEnty."Workflow Step Instance ID");
                        if ApprovalComments.RunModal() = ACTION::OK then;
                        Commit();
                        ApprovalsMgmt.RejectRecordApprovalRequest(Rec.RecordId);

                        Clear(ApprovalComments);
                    end;
                }

                action(Comments)
                {
                    ApplicationArea = Suite;
                    Caption = 'Comments';
                    Image = ViewComments;
                    Scope = Repeater;
                    ToolTip = 'View or add comments for the record.';
                    trigger OnAction()
                    var

                        RecRef: RecordRef;
                        ApprovalEnty: Record "Approval Entry";
                    begin
                        ApprovalEnty.Reset();
                        ApprovalEnty.SetRange("Document No.", Rec."No.");
                        ApprovalEnty.FindFirst();
                        RecRef.Get(ApprovalEnty."Record ID to Approve");
                        Clear(ApprovalsMgmt);
                        ApprovalsMgmt.GetApprovalCommentForWorkflowStepInstanceID(RecRef, ApprovalEnty."Workflow Step Instance ID");
                    end;
                }
                action(Delegate)
                {
                    ApplicationArea = Suite;
                    Caption = 'Delegate';
                    Image = Delegate;
                    ToolTip = 'Delegate the requested changes to the substitute approver.';
                    Visible = OpenApprovalEntriesExistForCurrUser;

                    trigger OnAction()
                    var
                        ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                    begin
                        ApprovalsMgmt.DelegateRecordApprovalRequest(Rec.RecordId);
                    end;
                }
            }
            action(Approvals)
            {
                AccessByPermission = TableData "Approval Entry" = R;
                ApplicationArea = Suite;
                Caption = 'Approvals';
                Image = Approvals;
                ToolTip = 'View a list of the records that are waiting to be approved. For example, you can see who requested the record to be approved, when it was sent, and when it is due to be approved.';

                trigger OnAction()
                var
                    ApprovalsMgmt: Codeunit "Approvals Mgmt.";
                begin
                    ApprovalsMgmt.RunWorkflowEntriesPage(rec.RecordId, DATABASE::"Document Header", "Approval Document Type"::" ", rec."No.");
                end;
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
        WorkflowWebhookMgt: Codeunit "Workflow Webhook Management";
    begin
        SendApproval := ApprovalsMgmt.HasOpenApprovalEntries(Rec.RecordId());
        OpenApprovalEntriesExistForCurrUser := ApprovalsMgmt.HasOpenApprovalEntriesForCurrentUser(Rec.RecordId());
        WorkflowWebhookMgt.GetCanRequestAndCanCancel(Rec.RecordId(), CanRequestApprovalForFlow, CanCancelApprovalForFlow);
    end;

    var
        PurchOrdPage: page "Purchase Order";
        CanRequestApprovalForFlow: Boolean;
        CanCancelApprovalForFlow: Boolean;
        OpenApprovalEntriesExistForCurrUser: Boolean;
        SendApproval: Boolean;
        ApprovalsMgmt: Codeunit "Approvals Mgmt.";

}
