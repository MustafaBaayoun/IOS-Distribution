reportextension 90100 "GL Register" extends "G/L Register"
{
    dataset
    {
        add("G/L Entry")
        {
            // column(Source_Code;"Source Code"){}
            column(Source_Currency_Code; "Source Currency Code") { }
            column(Source_Currency_Amount; "Source Currency Amount") { }

        }





    }



    var
        SalesPerson: Text;
}
