&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

/*------------------------------------------------------
   Temp-Table for Loan EMI Detail (for Browse)
------------------------------------------------------*/
DEFINE TEMP-TABLE ttLoanEMI NO-UNDO
    FIELD EMINum            AS INTEGER   FORMAT ">>>>9"
    FIELD EMID              AS INTEGER   FORMAT ">>>>9"
    FIELD EMIDate           AS DATE      FORMAT "99/99/9999"
    FIELD EMIAmount         AS DECIMAL   FORMAT "->,>>>,>>9.99"
    FIELD EMIStatus         AS CHARACTER FORMAT "x(10)"
    FIELD EMIReminder       AS CHARACTER FORMAT "x(5)"
    FIELD RemainingBalance  AS DECIMAL   FORMAT "->,>>>,>>9.99".

/* Input Parameter - receives JSON string */
DEFINE INPUT PARAMETER plcAccountDetails AS LONGCHAR NO-UNDO.

/* JSON parsing objects */
DEFINE VARIABLE oJson    AS JsonObject       NO-UNDO.
DEFINE VARIABLE oParser  AS ObjectModelParser NO-UNDO.

/* Parsed data variables */
DEFINE VARIABLE iCustId          AS INTEGER   NO-UNDO.
DEFINE VARIABLE iAcctNum         AS INTEGER   NO-UNDO.
DEFINE VARIABLE dTotalLoan       AS DECIMAL   NO-UNDO.
DEFINE VARIABLE dBalanceAmount   AS DECIMAL   NO-UNDO.
DEFINE VARIABLE dRateOfInterest  AS DECIMAL   NO-UNDO.
DEFINE VARIABLE iLoanDuration    AS INTEGER   NO-UNDO.
DEFINE VARIABLE cType            AS CHARACTER NO-UNDO.
DEFINE VARIABLE cBranchCode      AS CHARACTER NO-UNDO.
DEFINE VARIABLE dPrincipalAmt    AS DECIMAL   NO-UNDO.

/* Parse JSON */
oParser = NEW ObjectModelParser().
oJson = CAST(oParser:Parse(plcAccountDetails), JsonObject).

/* Extract values from JSON - handle both direct format and nested "account_details" */
DEFINE VARIABLE oAccountDetails AS JsonObject NO-UNDO.

/* Check if data is in nested format */
IF oJson:Has("account_details") THEN
    oAccountDetails = oJson:GetJsonObject("account_details").
ELSE
    oAccountDetails = oJson.

/* Extract customer_id */
IF oAccountDetails:Has("customer_id") THEN 
    iCustId = INTEGER(oAccountDetails:GetCharacter("customer_id")).

/* Extract account_number */
IF oAccountDetails:Has("account_number") THEN 
    iAcctNum = INTEGER(oAccountDetails:GetCharacter("account_number")).
ELSE IF oAccountDetails:Has("AcctNum") THEN 
    iAcctNum = oAccountDetails:GetInteger("AcctNum").

/* Extract loan_amount */
IF oAccountDetails:Has("loan_amount") THEN 
    dTotalLoan = DECIMAL(oAccountDetails:GetCharacter("loan_amount")).
ELSE IF oAccountDetails:Has("TotalLoanAmount") THEN 
    dTotalLoan = oAccountDetails:GetDecimal("TotalLoanAmount").

/* Extract remaining_balance */
IF oAccountDetails:Has("remaining_balance") THEN 
    dBalanceAmount = DECIMAL(oAccountDetails:GetCharacter("remaining_balance")).
ELSE IF oAccountDetails:Has("BalanceAmount") THEN 
    dBalanceAmount = oAccountDetails:GetDecimal("BalanceAmount").

/* Extract interest_rate */
IF oAccountDetails:Has("interest_rate") THEN 
    dRateOfInterest = DECIMAL(oAccountDetails:GetCharacter("interest_rate")).
ELSE IF oAccountDetails:Has("RateOfInterest") THEN 
    dRateOfInterest = oAccountDetails:GetDecimal("RateOfInterest").

/* Extract loan_Duration */
IF oAccountDetails:Has("loan_Duration") THEN DO:
    iLoanDuration = INTEGER(oAccountDetails:GetCharacter("loan_Duration")).
    /* Duration is already in months from the service */
END.
ELSE IF oAccountDetails:Has("LoanDuration") THEN DO:
    iLoanDuration = oAccountDetails:GetInteger("LoanDuration").
    iLoanDuration = iLoanDuration * 12.  /* Convert years to months */
END.

/* Extract account_type */
IF oAccountDetails:Has("account_type") THEN 
    cType = oAccountDetails:GetCharacter("account_type").
ELSE IF oAccountDetails:Has("AccountType") THEN 
    cType = oAccountDetails:GetCharacter("AccountType").

/* Extract Principal_Amnt */
IF oAccountDetails:Has("Principal_Amnt") THEN 
    dPrincipalAmt = DECIMAL(oAccountDetails:GetCharacter("Principal_Amnt")).
ELSE IF oAccountDetails:Has("PrincipalAmt") THEN 
    dPrincipalAmt = oAccountDetails:GetDecimal("PrincipalAmt").

/* Extract ifsc_code/BranchCode */
IF oAccountDetails:Has("ifsc_code") THEN 
    cBranchCode = oAccountDetails:GetCharacter("ifsc_code").
ELSE IF oAccountDetails:Has("BranchCode") THEN 
    cBranchCode = oAccountDetails:GetCharacter("BranchCode").

DELETE OBJECT oParser NO-ERROR.
DELETE OBJECT oJson NO-ERROR.
DELETE OBJECT oAccountDetails NO-ERROR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME EmiDetails

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ttLoanEMI

/* Definitions for BROWSE EmiDetails                                    */
&Scoped-define FIELDS-IN-QUERY-EmiDetails ttLoanEMI.EMINum ttLoanEMI.EMID ttLoanEMI.EMIDate ttLoanEMI.EMIAmount ttLoanEMI.EMIStatus ttLoanEMI.RemainingBalance ttLoanEMI.EMIReminder   
&Scoped-define ENABLED-FIELDS-IN-QUERY-EmiDetails   
&Scoped-define SELF-NAME EmiDetails
&Scoped-define QUERY-STRING-EmiDetails FOR EACH ttLoanEMI
&Scoped-define OPEN-QUERY-EmiDetails OPEN QUERY {&SELF-NAME} FOR EACH ttLoanEMI.
&Scoped-define TABLES-IN-QUERY-EmiDetails ttLoanEMI
&Scoped-define FIRST-TABLE-IN-QUERY-EmiDetails ttLoanEMI


/* Definitions for DIALOG-BOX Dialog-Frame                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-16 RECT-19 FILL-IN-LoanAccNum ~
FILL-IN-PrincipalAmt FILL-IN-BranchCode FILL-IN-LoanROI FILL-IN-Balance ~
FILL-IN-LoanTTAmt COMBO-BOX-LoanAccType FILL-IN-LoanDuration BUTTON-PayEMI ~
EmiDetails Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-LoanAccNum FILL-IN-PrincipalAmt ~
FILL-IN-BranchCode FILL-IN-LoanROI FILL-IN-Balance FILL-IN-LoanTTAmt ~
COMBO-BOX-LoanAccType FILL-IN-LoanDuration 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Btn_Cancel AUTO-END-KEY 
     LABEL "Cancel" 
     SIZE 15 BY 1.13
     BGCOLOR 8 .

DEFINE BUTTON Btn_OK AUTO-GO 
     LABEL "OK" 
     SIZE 15 BY 1.13
     BGCOLOR 8 .

DEFINE BUTTON BUTTON-PayEMI 
     LABEL "Pay EMI" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE COMBO-BOX-LoanAccType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Account Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-Balance AS CHARACTER FORMAT "X(256)":U 
     LABEL "Remaining Balance" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-BranchCode AS CHARACTER FORMAT "X(256)":U INITIAL "0" 
     LABEL "Branch Code" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LoanAccNum AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Loan Account #" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LoanDuration AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Duration(Months)" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LoanROI AS DECIMAL FORMAT "->>,>>9.99":U INITIAL 0 
     LABEL "Rate of Interest" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LoanTTAmt AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Toatal Loan Amount" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-PrincipalAmt AS CHARACTER FORMAT "X(256)":U 
     LABEL "Principal Amount" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-16
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 72 BY 8.25.

DEFINE RECTANGLE RECT-19
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 72 BY 7.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY EmiDetails FOR 
      ttLoanEMI SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE EmiDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS EmiDetails Dialog-Frame _FREEFORM
  QUERY EmiDetails DISPLAY
      ttLoanEMI.EMINum COLUMN-LABEL "EMI#" WIDTH 8
      ttLoanEMI.EMID COLUMN-LABEL "Account#" WIDTH 10
      ttLoanEMI.EMIDate COLUMN-LABEL "EMI Date" WIDTH 12
      ttLoanEMI.EMIAmount COLUMN-LABEL "EMI Amount" WIDTH 15
      ttLoanEMI.EMIStatus COLUMN-LABEL "Status" WIDTH 10
      ttLoanEMI.RemainingBalance COLUMN-LABEL "Balance" WIDTH 15
      ttLoanEMI.EMIReminder COLUMN-LABEL "Reminder" WIDTH 8
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 67 BY 5 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-LoanAccNum AT ROW 3 COL 23 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-PrincipalAmt AT ROW 3 COL 59 COLON-ALIGNED WIDGET-ID 28
     FILL-IN-BranchCode AT ROW 4.5 COL 23 COLON-ALIGNED WIDGET-ID 8
     FILL-IN-LoanROI AT ROW 4.5 COL 59 COLON-ALIGNED WIDGET-ID 14
     FILL-IN-Balance AT ROW 6.25 COL 23 COLON-ALIGNED WIDGET-ID 20
     FILL-IN-LoanTTAmt AT ROW 6.25 COL 59 COLON-ALIGNED WIDGET-ID 12
     COMBO-BOX-LoanAccType AT ROW 8 COL 23 COLON-ALIGNED WIDGET-ID 18
     FILL-IN-LoanDuration AT ROW 8 COL 59 COLON-ALIGNED WIDGET-ID 16
     BUTTON-PayEMI AT ROW 9.5 COL 34 WIDGET-ID 24
     EmiDetails AT ROW 13 COL 8 WIDGET-ID 200
     Btn_OK AT ROW 19.25 COL 16
     Btn_Cancel AT ROW 19.25 COL 46
     "Loan Account Details" VIEW-AS TEXT
          SIZE 35 BY 1.5 AT ROW 1.25 COL 25 WIDGET-ID 2
          FONT 8
     "EMI Details" VIEW-AS TEXT
          SIZE 17 BY .75 AT ROW 12 COL 33 WIDGET-ID 26
          FONT 8
     RECT-16 AT ROW 2.75 COL 5 WIDGET-ID 4
     RECT-19 AT ROW 11.75 COL 5 WIDGET-ID 22
     SPACE(4.24) SKIP(1.90)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel WIDGET-ID 100.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
/* BROWSE-TAB EmiDetails BUTTON-PayEMI Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE EmiDetails
/* Query rebuild information for BROWSE EmiDetails
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH ttLoanEMI.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE EmiDetails */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* <insert dialog title> */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-PayEMI
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-PayEMI Dialog-Frame
ON CHOOSE OF BUTTON-PayEMI IN FRAME Dialog-Frame /* Pay EMI */
DO:
  
    RUN PayEMI.w(INPUT iAcctNum).

    DEFINE VARIABLE oSvc     AS AccountServices NO-UNDO.
    DEFINE VARIABLE lcResult AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE oParser  AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oJson    AS JsonObject NO-UNDO.

    DO ON ERROR UNDO, THROW:
        oSvc = NEW AccountServices().
        
        /* Call getAccountDetails method */
        lcResult = oSvc:getAccountDetails(iAcctNum).

        IF lcResult <> "" THEN DO:
            oParser = NEW ObjectModelParser().
            oJson = CAST(oParser:Parse(lcResult), JsonObject).
            
            /* Check if response is successful */
            IF oJson:Has("status") AND 
               oJson:GetCharacter("status") = "success" THEN DO:
                
               
                DO WITH FRAME Dialog-Frame:
                 
                    IF oJson:Has("BalanceAmount") THEN
                        FILL-IN-Balance:SCREEN-VALUE = STRING(oJson:GetDecimal("BalanceAmount")).

                    IF oJson:Has("TotalLoanAmount") THEN
                        FILL-IN-LoanTTAmt:SCREEN-VALUE = STRING(oJson:GetDecimal("TotalLoanAmount")).

                    IF oJson:Has("RateOfInterest") THEN
                        FILL-IN-LoanROI:SCREEN-VALUE = STRING(oJson:GetDecimal("RateOfInterest")).

                    IF oJson:Has("LoanDuration") THEN DO:
                        /* Convert years to months if needed */
                        FILL-IN-LoanDuration:SCREEN-VALUE = STRING(oJson:GetInteger("LoanDuration") * 12).
                    END.

                    IF oJson:Has("PrincipalAmt") THEN
                        FILL-IN-PrincipalAmt:SCREEN-VALUE = STRING(oJson:GetDecimal("PrincipalAmt")).

                END.
            
                MESSAGE "Account details updated successfully" 
                    VIEW-AS ALERT-BOX INFORMATION.
            END.
            ELSE DO:
                MESSAGE "Failed to reload account details - Invalid response status" 
                    VIEW-AS ALERT-BOX ERROR.
            END.
        END.
        ELSE DO:
            MESSAGE "Failed to reload account details - Empty response" 
                VIEW-AS ALERT-BOX ERROR.
        END.

        /*  Reload EMI history browse */
        RUN loadEMIHistory.

    END. 

    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error refreshing account details: " e:GetMessage(1) 
            VIEW-AS ALERT-BOX ERROR.
    END CATCH.

    FINALLY:
       
        IF VALID-OBJECT(oSvc) THEN DELETE OBJECT oSvc NO-ERROR.
        IF VALID-OBJECT(oParser) THEN DELETE OBJECT oParser NO-ERROR.
        IF VALID-OBJECT(oJson) THEN DELETE OBJECT oJson NO-ERROR.
    END FINALLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME EmiDetails
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN enable_UI.
  RUN initAccountTypes.
   FRAME Dialog-Frame:TITLE = "Loan Account Details".
  /* Initialize all screen values */
  DO WITH FRAME Dialog-Frame:
      ASSIGN
          FILL-IN-LoanAccNum:SCREEN-VALUE = STRING(iAcctNum)
          FILL-IN-LoanTTAmt:SCREEN-VALUE = STRING(dTotalLoan)
          FILL-IN-Balance:SCREEN-VALUE = STRING(dBalanceAmount)
          FILL-IN-LoanROI:SCREEN-VALUE = STRING(dRateOfInterest)
          FILL-IN-LoanDuration:SCREEN-VALUE = STRING(iLoanDuration)
          FILL-IN-BranchCode:SCREEN-VALUE = STRING(cBranchCode)
          FILL-IN-PrincipalAmt:SCREEN-VALUE = STRING(dPrincipalAmt).
      
      /* Set combo box value if available */
      IF cType <> "" AND cType <> ? THEN
          COMBO-BOX-LoanAccType:SCREEN-VALUE = cType.
  END.
  
  FILL-IN-LoanAccNum:SENSITIVE IN FRAME Dialog-Frame  = FALSE.
            FILL-IN-LoanTTAmt:SENSITIVE  IN FRAME Dialog-Frame  = FALSE.
            FILL-IN-Balance:SENSITIVE   IN FRAME Dialog-Frame   = FALSE.
            FILL-IN-LoanROI:SENSITIVE   IN FRAME Dialog-Frame   = FALSE.
            FILL-IN-LoanDuration:SENSITIVE IN FRAME Dialog-Frame= FALSE.
            FILL-IN-BranchCode:SENSITIVE  IN FRAME Dialog-Frame = FALSE.
            FILL-IN-PrincipalAmt:SENSITIVE  IN FRAME Dialog-Frame= FALSE.
            COMBO-BOX-LoanAccType:SENSITIVE    IN FRAME Dialog-Frame  = FALSE.
  /* Load EMI history */
      RUN loadEMIHistory.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY FILL-IN-LoanAccNum FILL-IN-PrincipalAmt FILL-IN-BranchCode 
          FILL-IN-LoanROI FILL-IN-Balance FILL-IN-LoanTTAmt 
          COMBO-BOX-LoanAccType FILL-IN-LoanDuration 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-16 RECT-19 FILL-IN-LoanAccNum FILL-IN-PrincipalAmt 
         FILL-IN-BranchCode FILL-IN-LoanROI FILL-IN-Balance FILL-IN-LoanTTAmt 
         COMBO-BOX-LoanAccType FILL-IN-LoanDuration BUTTON-PayEMI EmiDetails 
         Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initAccountTypes Dialog-Frame 
PROCEDURE initAccountTypes :
/*------------------------------------------------------------------------------
 Purpose: Initialize Account Type dropdown
 Notes:
------------------------------------------------------------------------------*/
DEFINE VARIABLE oSvc AS AccountTypeServices NO-UNDO.
DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
DEFINE VARIABLE oArr AS JsonArray NO-UNDO.
DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
DEFINE VARIABLE i AS INTEGER NO-UNDO.

DO ON ERROR UNDO, THROW:
    /* Clear existing items */
    COMBO-BOX-LoanAccType:LIST-ITEMS IN FRAME Dialog-Frame = "".
    
    /* Fetch account types from service */
    oSvc = NEW AccountTypeServices().
    oResponse = oSvc:getAccountTypes().
    
    /* Check if response is successful */
    IF oResponse:GetCharacter("status") = "success" THEN DO:
        oArr = oResponse:GetJsonArray("AccountTypes").
        
        /* Iterate through JsonArray and populate combo */
        DO i = 1 TO oArr:Length:
            oObj = oArr:GetJsonObject(i).
            COMBO-BOX-LoanAccType:ADD-LAST(oObj:GetCharacter("Type")).
        END.
    END.
    ELSE DO:
        MESSAGE "Failed to load Account Types" VIEW-AS ALERT-BOX ERROR.
    END.
END.

CATCH e AS Progress.Lang.Error:
    MESSAGE "Error loading account types: " e:GetMessage(1) 
        VIEW-AS ALERT-BOX ERROR.
END CATCH.

FINALLY:
    /* Clean up service object */
    IF VALID-OBJECT(oSvc) THEN DELETE OBJECT oSvc NO-ERROR.
    IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
    IF VALID-OBJECT(oArr) THEN DELETE OBJECT oArr NO-ERROR.
    IF VALID-OBJECT(oObj) THEN DELETE OBJECT oObj NO-ERROR.
END FINALLY.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE loadEMIHistory Dialog-Frame 
PROCEDURE loadEMIHistory :
DEFINE VARIABLE oTxnSvc   AS TxnServices        NO-UNDO.
    DEFINE VARIABLE lcResult  AS LONGCHAR           NO-UNDO.
    DEFINE VARIABLE oParser   AS ObjectModelParser  NO-UNDO.
    DEFINE VARIABLE oResponse AS JsonObject         NO-UNDO.
    DEFINE VARIABLE oData     AS JsonObject         NO-UNDO.
    DEFINE VARIABLE oEmiArray AS JsonArray          NO-UNDO.
    DEFINE VARIABLE oEmiObj   AS JsonObject         NO-UNDO.
    DEFINE VARIABLE i         AS INTEGER            NO-UNDO.

    DO ON ERROR UNDO, THROW:

        /* Clear temp-table */
        EMPTY TEMP-TABLE ttLoanEMI.

        /* Get EMI history */
        oTxnSvc = NEW TxnServices().
        lcResult = oTxnSvc:getLoanEMIHistory(iAcctNum).

        /* Parse JSON response */
        oParser = NEW ObjectModelParser().
        oResponse = CAST(oParser:Parse(lcResult), JsonObject).

        /* Check if response is success */
        IF oResponse:GetCharacter("response_type") = "success" THEN DO:

            /* Get data object safely */
            IF oResponse:Has("data") THEN
                oData = oResponse:GetJsonObject("data").
            ELSE
                oData = oResponse.

            /* Check if EMI array exists */
            IF oData:Has("emis") THEN DO:
                oEmiArray = oData:GetJsonArray("emis").
                IF VALID-OBJECT(oEmiArray) AND oEmiArray:Length > 0 THEN DO:

                    /* Populate temp-table */
                    DO i = 1 TO oEmiArray:Length:
                        oEmiObj = oEmiArray:GetJsonObject(i).

                        CREATE ttLoanEMI.
                        ASSIGN
                            ttLoanEMI.EMINum = 
                                (IF oEmiObj:Has("emi_number") THEN INTEGER(oEmiObj:GetCharacter("emi_number") ) ELSE 0)
                            ttLoanEMI.EMID = iAcctNum
                            ttLoanEMI.EMIDate = 
                                (IF oEmiObj:Has("emi_date") THEN DATE(oEmiObj:GetCharacter("emi_date") ) ELSE ?)
                            ttLoanEMI.EMIAmount = 
                                (IF oEmiObj:Has("emi_amount") THEN DECIMAL(oEmiObj:GetCharacter("emi_amount") ) ELSE 0)
                            ttLoanEMI.EMIStatus = 
                                (IF oEmiObj:Has("emi_status") THEN oEmiObj:GetCharacter("emi_status") ELSE "Unknown")
                            ttLoanEMI.EMIReminder = "No"
                            ttLoanEMI.RemainingBalance = 
                                (IF oEmiObj:Has("remaining_balance") THEN DECIMAL(oEmiObj:GetCharacter("remaining_balance") ) ELSE 0).
                    END.
                END.
            END.

        END.
        ELSE DO:
            /* Error response from service */
            MESSAGE oResponse:GetCharacter("message") 
                VIEW-AS ALERT-BOX ERROR.
        END.

        /* Refresh browse */
        {&OPEN-QUERY-EmiDetails}

    END.

    CATCH e AS Progress.Lang.Error:
        MESSAGE "Unable to load EMI history: " + e:GetMessage(1) 
            VIEW-AS ALERT-BOX INFO BUTTONS OK.
    END CATCH.

    FINALLY:
        IF VALID-OBJECT(oTxnSvc)   THEN DELETE OBJECT oTxnSvc NO-ERROR.
        IF VALID-OBJECT(oParser)   THEN DELETE OBJECT oParser NO-ERROR.
        IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        IF VALID-OBJECT(oData)     THEN DELETE OBJECT oData NO-ERROR.
        IF VALID-OBJECT(oEmiArray) THEN DELETE OBJECT oEmiArray NO-ERROR.
        IF VALID-OBJECT(oEmiObj)   THEN DELETE OBJECT oEmiObj NO-ERROR.
    END FINALLY.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

