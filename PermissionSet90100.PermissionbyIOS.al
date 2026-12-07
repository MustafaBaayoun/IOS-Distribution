permissionset 90100 PermissionbyIOS
{
    Assignable = true;
    Permissions = tabledata "Customer Physical Count" = RIMD,
        tabledata "Customer Tracking" = RIMD,
        table "Customer Physical Count" = X,
        table "Customer Tracking" = X,
        codeunit "Sales Utilties" = X,
        page "Customer Physical Count" = X,
        page CustomerTrackingCard = X,
        page "Customer Tracking List" = X,
        tabledata "Time-off Field" = RIMD,
        table "Time-off Field" = x,
        page "Manage Time-Off Field" = x,
        tabledata "Time Off Reason" = rimd,
        table "Time Off Reason" = X,
        page "Time Off Field Reason List" = x,
        tabledata "Contact Speciality" = RIMD,
        table "Contact Speciality" = x,
        page "Specialies" = x
        ;
}