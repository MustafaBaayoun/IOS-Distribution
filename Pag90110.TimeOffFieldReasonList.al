page 90110 "Time Off Field Reason List"
{
    ApplicationArea = All;
    Caption = 'Time Off Field Reason List';
    PageType = List;
    SourceTable = "Time Off Reason";
    Editable = true;
    UsageCategory = Lists;


    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Reason Code"; Rec."Reason Code")
                {
                    ApplicationArea = all;

                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = all;
                }
            }
        }
    }
}
