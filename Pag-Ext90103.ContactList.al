pageextension 90103 "Contact List" extends "Contact List"
{

    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";

    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            Rec.FilterGroup(1);
            Rec.SetFilter("Salesperson Code", '=%1', UserSetup."Salespers./Purch. Code");
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        MyEvents: Codeunit "My Events";
    begin
        //  MyEvents.OnAfterCreateContact(Rec);
    end;
}
