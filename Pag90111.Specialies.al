page 90111 Specialies
{
    ApplicationArea = All;
    Caption = 'Specialies';
    PageType = List;
    SourceTable = "Contact Speciality";
    UsageCategory = Tasks;
    
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Speciality Code"; Rec."Speciality Code")
                {
                    ToolTip = 'Specifies the value of the speciality Code field.', Comment = '%';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the value of the Description field.', Comment = '%';
                }
            }
        }
    }
}
