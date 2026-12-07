pageextension 90126 "Posted Sales Credit Memos" extends "Posted Sales Credit Memos"
{
    trigger OnOpenPage()

    begin
        UserSetup.Get(UserId);
        if UserSetup."Is HandHeld" then begin
            Rec.FilterGroup(1);
            Rec.SetFilter("Salesperson Code", '=%1', UserSetup."Salespers./Purch. Code");
            Rec.FilterGroup(0);

        end;
        // Rec.SetFilter("Posting Date", '%1..%2', Today - 7, Today);
    end;

    var
        UserSetup: Record "User Setup";
}
