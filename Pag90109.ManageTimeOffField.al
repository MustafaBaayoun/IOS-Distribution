page 90109 "Manage Time-Off Field"
{
    ApplicationArea = All;
    Caption = 'Manage Time-Off Field';
    PageType = List;
    SourceTable = "Time-off Field";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Time Off"; Rec."Time Off")
                {

                    ToolTip = 'Specifies the value of the Time Off field.', Comment = '%';
                }
                field(Reason; Rec.Reason)
                {

                    ToolTip = 'Specifies the value of the Reason field.', Comment = '%';
                }
                field("Employee ID"; Rec."Employee ID")
                {
                    Editable = false;

                    ToolTip = 'Specifies the value of the Employee ID field.', Comment = '%';
                }
                field("Denied By"; Rec."Denied By")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Denied By field.', Comment = '%';
                }
                field(Denied; Rec.Denied)
                {
                    Editable = not Rec.Denied;
                    ToolTip = 'Specifies the value of the Denied field.', Comment = '%';
                }
                field("Requested Time"; Rec."Requested Time")
                {

                    ToolTip = 'Specifies the value of the Requested Time field.', Comment = '%';
                }
                field("Requested date"; Rec."Requested date")
                {

                    ToolTip = 'Specifies the value of the Requested date field.', Comment = '%';
                }
                field("Denied Time"; Rec."Denied Time")
                {
                    Editable = false;
                    ToolTip = 'Specifies the value of the Denied Time field.', Comment = '%';
                }
            }
        }
    }


}
