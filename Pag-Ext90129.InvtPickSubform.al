pageextension 90129 "Invt. Pick Subform" extends "Invt. Pick Subform"
{
    layout
    {

        modify("Item No.")
        {
            Editable = false;
            StyleExpr = SourcExpression;

        }
        modify("Qty. to Handle")
        {
            StyleExpr = SourcExpression;
            trigger OnAfterValidate()
            var
                myInt: Integer;
            begin
                CurrPage.Update();
            end;
        }
        modify(Quantity)
        {
            StyleExpr = SourcExpression;
        }
        modify(Description)
        {
            StyleExpr = SourcExpression;
        }
        modify("Qty. Handled")
        {
            StyleExpr = SourcExpression;
        }
        modify("Qty. Outstanding")
        {
            StyleExpr = SourcExpression;
        }
        modify("Unit of Measure Code")
        {
            StyleExpr = SourcExpression;
        }




    }
    trigger OnAfterGetRecord()
    var
    begin
        case
            Rec.Quantity
            of
            0:
                SourcExpression := 'Unfavorable';
            Rec."Qty. to Handle":
                SourcExpression := 'Favorable';
            else
                SourcExpression := 'attention';
        end;
    end;


    var
        SourcExpression: Text[100];

}
