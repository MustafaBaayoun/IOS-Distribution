page 90112 "Sales Source List"
{
    ApplicationArea = All;
    Caption = 'Sales Source List';
    PageType = List;
    SourceTable = "Sales Source";
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Source Code"; Rec."Source Code")
                {
                    ApplicationArea = All;
                    Caption = 'Code';
                }
                field("Source Desc"; Rec."Source Desc")
                {
                    ApplicationArea = All;
                    Caption = 'Description';
                }
            }
        }
    }
}
