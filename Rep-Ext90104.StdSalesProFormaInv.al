reportextension 90104 "Std Sales  ProFormaInv" extends "Standard Sales - Pro Forma Inv"
{
    dataset
    {
        add(line)
        {
            column(Barcodes; Barcodes) { }
            column(Line_Discount_Amount; "Line Discount Amount") { }
            column(No_; "No.") { }
            column(UnitOfMeasure; "Unit of Measure Code") { }
            column(Line_Discount_PCT; "Line Discount %") { }

        }
    }
}
