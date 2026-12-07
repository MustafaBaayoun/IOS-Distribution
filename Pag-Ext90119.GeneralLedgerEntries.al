pageextension 90119 "PSI General Ledger Entries" extends "General Ledger Entries"
{
    layout
    {
        addafter("document no.")
        {
            field(GLEntryNo; GLEntryNo)
            {
                ApplicationArea = All;
                Caption = 'G/L Register No.';
                Editable = false;
                trigger OnDrillDown()
                var
                    glreg: record "G/L Register";
                begin
                    glreg.Reset();
                    glreg.SetFilter("No.", '=%1', GLEntryNo);
                    if glreg.FindFirst() then
                        PAGE.RunModal(PAGE::"G/L Registers", glreg);
                end;
            }

        }
    }

    actions
    {

        addafter(ChangeDimensions)
        {
            action(ChageAmountACY)
            {
                Caption = 'Correct Add-Currency Amount';
                Image = CalculateBalanceAccount;
                ApplicationArea = all;

                trigger OnAction()
                var
                    GLEntry: Record "G/L Entry";
                begin
                    GLEntry.SetFilter("Entry No.", '=%1', Rec."Entry No.");
                    Report.Run(90102, true, true, GLEntry);
                end;

            }
        }
        addafter(ChangeDimensions_Promoted)
        {
            // actionref(ChageAmountACY_Promoted; ChageAmountACY)
            // {

            // }
        }
        addafter("Value Entries")
        {
            action("G/L Regester")
            {
                Caption = 'G/L Register';
                Image = Navigate;
                ApplicationArea = all;

                trigger OnAction()
                var
                    Glregslist: page "G/L Registers";
                    Glreg: record "G/L Register";
                begin
                    Glreg.Reset();
                    glreg.SetFilter("From Entry No.", '<=%1', Rec."Entry No.");
                    Glreg.SetFilter("To Entry No.", '>=%1', Rec."Entry No.");
                    if Glreg.FindFirst() then begin
                        Glregslist.SetTableView(Glreg);
                        Glregslist.RunModal();
                    end else
                        Message('No G/L Register found for this Entry');
                end;

            }
        }

    }
    trigger OnafterGetRecord()
    var
        Glreg: record "G/L Register";
    begin
        Glreg.Reset();
        Glreg.SetFilter("From Entry No.", '<=%1', Rec."Entry No.");
        Glreg.SetFilter("To Entry No.", '>=%1', Rec."Entry No.");
        if Glreg.FindFirst() then begin
            GLEntryNo := Glreg."No.";
        end else
            GLEntryNo := 0;

    end;

    var
        GLEntryNo: Integer;

}
