pageextension 90100 UserSetupext extends "User Setup"
{
    layout
    {
        addafter("Salespers./Purch. Code")
        {
            field("Defualt Location"; Rec."Defualt Location")
            {
                ApplicationArea = all;
            }
            field("Is Hand Held"; Rec."Is HandHeld")
            {
                ApplicationArea = all;
            }
            field("Allow Warehouse Act"; Rec."Block Warehouse Act")
            {
                ApplicationArea = all;
            }
            field("Cash LBP Bank"; Rec."Cash LBP Bank")
            { ApplicationArea = all; }
            field("Cash USD Bank"; Rec."Cash USD Bank")
            { ApplicationArea = all; }


        }

    }

}
