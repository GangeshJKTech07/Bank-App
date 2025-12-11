
/*------------------------------------------------------------------------
    File        : custom.p
    Purpose     : 

    Syntax      :

    Description : 

    Author(s)   : Gangesh.chaurasiya
    Created     : Thu Sep 18 18:24:36 IST 2025
    Notes       :
  ----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

BLOCK-LEVEL ON ERROR UNDO, THROW.

/* ********************  Preprocessor Definitions  ******************** */


/* ***************************  Main Block  *************************** */
/*CREATE Bank_DB.CustomerDetail.                  */
/*    ASSIGN                                      */
/*        CustomerDetail.CustID     = 1004        */
/*        CustomerDetail.FirstName  = "Gangesh"   */
/*        CustomerDetail.LastName   = "Chaurasiya"*/
/*        CustomerDetail.ZIPCode    = "INUP201".  */
/*       FOR EACH CustomerDetail NO-LOCK:         */
/*    DISPLAY CustID FirstName LastName.          */
/*END.                                            */
FIND CustomerAccounts WHERE CustomerAccounts.AcctNum = 1033 NO-LOCK NO-ERROR.
IF AVAILABLE CustomerAccounts THEN
    MESSAGE "Account 1033 exists for Customer: " + STRING(CustomerAccounts.CustID).
ELSE
    MESSAGE "Account 1033 does NOT exist!".