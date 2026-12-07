pageextension 90101 "Sales Manager Role" extends "Sales Manager Role Center"
{
    layout
    {
        addafter("User Tasks")
        {
            part(activities; "O365 Activities")
            {
                ApplicationArea = all;


            }
        }
    }
}
