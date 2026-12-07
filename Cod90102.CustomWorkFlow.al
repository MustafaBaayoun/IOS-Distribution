codeunit 90102 CustomWorkFlow
{
    procedure CreateContact(): Code[128]
    begin

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', true, true)]
    procedure AddCreateContactToLibrary()
    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        WorkflowEventHandling.AddEventToLibrary(CreateContact(), Database::Contact, 'My workflow event description', 0, false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"My Events", OnAfterCreateContact, '', true, true)]
    local procedure RunWorkflowOnAfterCreateContact(var Contact: Record Contact)
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(CreateContact(), Contact);
    end;
}
