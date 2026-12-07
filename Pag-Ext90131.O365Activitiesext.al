pageextension 90131 "O365 Activities ext" extends "O365 Activities"
{
    layout
    {
        addafter("Ongoing Purchases")
        {
            cuegroup(Visits)
            {
                Caption = 'Visits';
                field("Today's Visits"; Rec."Today's Visits")
                {
                    Caption = ' Today';
                    ApplicationArea = All;
                    DrillDownPageId = "Customer Tracking List";
                    trigger OnDrillDown()
                    var
                        CustTrack: Record "Customer Tracking";
                        userset: Record "User Setup";

                    begin
                        userset.get(UserId);
                        CustTrack.reset();
                        If userset."Is HandHeld" then
                            CustTrack.SetFilter(Salesperson, '%1', userset."Salespers./Purch. Code");
                        CustTrack.SetFilter("Created Date", '%1', Today);
                        CustTrack.SetFilter("Checked out", '%1|%2', true, false);
                        Page.Run(Page::"Customer Tracking List", CustTrack);

                    end;
                }
                field("Week's Visits"; Rec."Week's Visits")
                {
                    Caption = 'This Week';
                    ApplicationArea = All;
                    DrillDownPageId = "Customer Tracking List";
                    trigger OnDrillDown()
                    var
                        CustTrack: Record "Customer Tracking";
                        userset: Record "User Setup";

                    begin
                        userset.get(UserId);
                        CustTrack.reset();
                        If userset."Is HandHeld" then
                            CustTrack.SetFilter(Salesperson, '%1', userset."Salespers./Purch. Code");
                        CustTrack.SetFilter("Created Date", '<Cw-1w+1d..cw>');
                        CustTrack.SetFilter("Checked out", '%1|%2', true, false);
                        Page.Run(Page::"Customer Tracking List", CustTrack);

                    end;
                }
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId);
        if UserSetup."Salespers./Purch. Code" <> '' then begin
            Rec.SetRange("Sales Person Filter", UserSetup."Salespers./Purch. Code");
        end;

    end;
}
