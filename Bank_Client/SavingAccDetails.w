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
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
USING AccountTypeServices.*.
/* ***************************  Definitions  ************************** */
DEFINE INPUT PARAMETER plcAccountDetails AS LONGCHAR NO-UNDO.
DEFINE TEMP-TABLE ttAcctDetails NO-UNDO
    FIELD TxnId          AS INTEGER   FORMAT ">>>>>>>>9" COLUMN-LABEL "Txn ID"
    FIELD TxnDate        AS DATE      FORMAT "99/99/9999" COLUMN-LABEL "Transaction Date"
    FIELD AcctNum        AS INTEGER   FORMAT ">>>>>>>>9" COLUMN-LABEL "Account Number"  
    FIELD TxnDetail      AS CHARACTER FORMAT "x(30)" COLUMN-LABEL "Transaction Detail"
    FIELD WithdrawAmount AS DECIMAL   FORMAT ">>>,>>>,>>9.99" COLUMN-LABEL "Withdraw Amount"
    FIELD DepositAmount  AS DECIMAL   FORMAT ">>>,>>>,>>9.99" COLUMN-LABEL "Deposit Amount"
    FIELD Balance        AS DECIMAL   FORMAT ">>>,>>>,>>9.99" COLUMN-LABEL "Balance".


/* JSON parsing objects */
DEFINE VARIABLE oJson    AS JsonObject       NO-UNDO.
DEFINE VARIABLE oParser  AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE oReportService AS ReportServices NO-UNDO.


//DEFINE INPUT PARAMETER lcAccountData AS LONGCHAR NO-UNDO.
//DEFINE INPUT PARAMETER iAccountNum AS INTEGER NO-UNDO.

/* Local Variable Definitions ---                                       */

DEFINE VARIABLE passaccount AS INTEGER NO-UNDO.


//DEFINE VARIABLE oParser AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE oJsonResponse AS JsonObject NO-UNDO.
DEFINE VARIABLE oDataObject AS JsonObject NO-UNDO.
DEFINE VARIABLE oAccountsArray AS JsonArray NO-UNDO.
DEFINE VARIABLE oAccountObj AS JsonObject NO-UNDO.
DEFINE VARIABLE cResponseType AS CHARACTER NO-UNDO.
DEFINE VARIABLE iLoop AS INTEGER NO-UNDO.
DEFINE VARIABLE bAccountFound AS LOGICAL NO-UNDO INITIAL FALSE.

DEFINE VARIABLE cFilterType AS CHARACTER NO-UNDO.


/* Parsed data variables */
DEFINE VARIABLE iAcctNum         AS INTEGER   NO-UNDO.
DEFINE VARIABLE iCustId         AS INTEGER   NO-UNDO.
DEFINE VARIABLE dBalance         AS DECIMAL   NO-UNDO.
DEFINE VARIABLE dTransferLimit   AS DECIMAL   NO-UNDO.
DEFINE VARIABLE cBranchCode      AS CHARACTER NO-UNDO.
DEFINE VARIABLE cAccType         AS CHARACTER NO-UNDO.

/* Parse JSON */
oParser = NEW ObjectModelParser().
oJson = CAST(oParser:Parse(plcAccountDetails), JsonObject).
DELETE OBJECT oParser NO-ERROR.

/* Extract values from JSON */
IF oJson:Has("AcctNum") THEN 
    iAcctNum = oJson:GetInteger("AcctNum").
IF oJson:Has("Balance") THEN 
    dBalance = oJson:GetDecimal("Balance").
IF oJson:Has("TransferLimit") THEN 
    dTransferLimit = oJson:GetDecimal("TransferLimit").
IF oJson:Has("BranchCode") THEN 
    cBranchCode = oJson:GetCharacter("BranchCode").
IF oJson:Has("AccountType") THEN
    cAccType = oJson:GetCharacter("AccountType").
    IF oJson:Has("CustId") THEN 
    iCustId = oJson:GetInteger("CustId").


MESSAGE iAcctNum VIEW-AS ALERT-BOX.

DELETE OBJECT oJson NO-ERROR.

/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME SavingAccDetails

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ttAcctDetails

/* Definitions for BROWSE SavingAccDetails                              */
&Scoped-define FIELDS-IN-QUERY-SavingAccDetails ttAcctDetails.TxnId ttAcctDetails.TxnDate ttAcctDetails.AcctNum ttAcctDetails.TxnDetail ttAcctDetails.WithdrawAmount ttAcctDetails.DepositAmount ttAcctDetails.Balance   
&Scoped-define ENABLED-FIELDS-IN-QUERY-SavingAccDetails   
&Scoped-define SELF-NAME SavingAccDetails
&Scoped-define QUERY-STRING-SavingAccDetails FOR EACH ttAcctDetails
&Scoped-define OPEN-QUERY-SavingAccDetails OPEN QUERY {&SELF-NAME} FOR EACH ttAcctDetails.
&Scoped-define TABLES-IN-QUERY-SavingAccDetails ttAcctDetails
&Scoped-define FIRST-TABLE-IN-QUERY-SavingAccDetails ttAcctDetails


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-SavingAccDetails}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-12 RECT-13 RECT-17 RECT-18 ~
FILL-IN-SavingAccNumber BUTTON-SavingDeposit FILL-IN-SavingAccBalance ~
FILL-IN-SavingdtTransferlmt FILL-IN-SavingAccIfsc BUTTON-SavingWithdraw ~
COMBO-BOX-SavingAccType COMBO-BOX-FilterSavingAccTrans BUTTON-Report ~
SavingAccDetails Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-SavingAccNumber ~
FILL-IN-SavingAccBalance FILL-IN-SavingdtTransferlmt FILL-IN-SavingAccIfsc ~
COMBO-BOX-SavingAccType COMBO-BOX-FilterSavingAccTrans 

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

DEFINE BUTTON BUTTON-Report 
     LABEL "Generate Report" 
     SIZE 17 BY 1.13.

DEFINE BUTTON BUTTON-SavingDeposit 
     LABEL "Deposit" 
     SIZE 15 BY 1.13.

DEFINE BUTTON BUTTON-SavingWithdraw 
     LABEL "Withdraw" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE COMBO-BOX-FilterSavingAccTrans AS CHARACTER FORMAT "X(256)":U 
     LABEL "Filter" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "Deposit","Deposit",
                     "Withdraw","Withdraw",
                     "All","All"
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-SavingAccType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Account Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-SavingAccBalance AS INTEGER FORMAT "->>>>>>9":U INITIAL 0 
     LABEL "Balance" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-SavingAccIfsc AS CHARACTER FORMAT "X(256)":U 
     LABEL "IFSC Code" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-SavingAccNumber AS INTEGER FORMAT "->>>>>>9":U INITIAL 0 
     LABEL "Account #" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-SavingdtTransferlmt AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Transfer Limit" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-12
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 90 BY 6.5.

DEFINE RECTANGLE RECT-13
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 67 BY 4.5.

DEFINE RECTANGLE RECT-17
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 85 BY 7.25.

DEFINE RECTANGLE RECT-18
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 90 BY 9.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY SavingAccDetails FOR 
      ttAcctDetails SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE SavingAccDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS SavingAccDetails Dialog-Frame _FREEFORM
  QUERY SavingAccDetails DISPLAY
      ttAcctDetails.TxnId WIDTH 12
ttAcctDetails.TxnDate WIDTH 18
ttAcctDetails.AcctNum WIDTH 15
ttAcctDetails.TxnDetail WIDTH 25
ttAcctDetails.WithdrawAmount WIDTH 18
ttAcctDetails.DepositAmount WIDTH 18
ttAcctDetails.Balance WIDTH 18
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 81 BY 5.25 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-SavingAccNumber AT ROW 4.5 COL 20 COLON-ALIGNED WIDGET-ID 4
     BUTTON-SavingDeposit AT ROW 4.5 COL 76 WIDGET-ID 20
     FILL-IN-SavingAccBalance AT ROW 4.75 COL 49 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-SavingdtTransferlmt AT ROW 6 COL 20 COLON-ALIGNED WIDGET-ID 10
     FILL-IN-SavingAccIfsc AT ROW 6 COL 49 COLON-ALIGNED WIDGET-ID 8
     BUTTON-SavingWithdraw AT ROW 6.75 COL 76 WIDGET-ID 22
     COMBO-BOX-SavingAccType AT ROW 7.5 COL 19 COLON-ALIGNED WIDGET-ID 12
     COMBO-BOX-FilterSavingAccTrans AT ROW 11.25 COL 9 COLON-ALIGNED WIDGET-ID 26
     BUTTON-Report AT ROW 11.25 COL 70 WIDGET-ID 28
     SavingAccDetails AT ROW 12.75 COL 6 WIDGET-ID 200
     Btn_OK AT ROW 20 COL 21
     Btn_Cancel AT ROW 20 COL 58
     "Saving Account Details" VIEW-AS TEXT
          SIZE 40 BY 1.25 AT ROW 1.25 COL 33 WIDGET-ID 18
          FONT 8
     "Transaction Details" VIEW-AS TEXT
          SIZE 29 BY 1 AT ROW 10 COL 6 WIDGET-ID 34
          FONT 8
     RECT-12 AT ROW 2.75 COL 2 WIDGET-ID 2
     RECT-13 AT ROW 4.25 COL 4 WIDGET-ID 14
     RECT-17 AT ROW 11 COL 5 WIDGET-ID 30
     RECT-18 AT ROW 9.75 COL 2 WIDGET-ID 32
     SPACE(2.37) SKIP(2.77)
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
   FRAME-NAME                                                           */
/* BROWSE-TAB SavingAccDetails BUTTON-Report Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE SavingAccDetails
/* Query rebuild information for BROWSE SavingAccDetails
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH ttAcctDetails.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE SavingAccDetails */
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


&Scoped-define SELF-NAME BUTTON-Report
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-Report Dialog-Frame
ON CHOOSE OF BUTTON-Report IN FRAME Dialog-Frame /* Generate Report */
DO:
     IF NOT VALID-OBJECT(oReportService) THEN
        oReportService = NEW ReportServices().
    
    DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO.
    
   RUN ReportDialog(
   INPUT iAcctNum,
   INPUT oReportService,
   OUTPUT lSuccess
   )  .
   IF lSuccess THEN
        RUN load-transaction-history.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-SavingDeposit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-SavingDeposit Dialog-Frame
ON CHOOSE OF BUTTON-SavingDeposit IN FRAME Dialog-Frame /* Deposit */
DO:
   DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO.
  DEFINE VARIABLE iAccNum AS INTEGER NO-UNDO.
  
  iAccNum = INTEGER(FILL-IN-SavingAccNumber:SCREEN-VALUE) NO-ERROR.
  
  IF iAccNum = 0 OR iAccNum = ? THEN DO:
    MESSAGE "Invalid account number" VIEW-AS ALERT-BOX ERROR.
    RETURN.
  END.
  
  /* Call deposit dialog */
  RUN Account-dialog-box(
    INPUT "FORDEPOSIT", 
    INPUT iAccNum,
    OUTPUT lSuccess
  ).
  
  /* Only refresh if transaction was successful */
  IF lSuccess THEN DO:
    RUN refresh-account-data.
   
    
  END.
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-SavingWithdraw
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-SavingWithdraw Dialog-Frame
ON CHOOSE OF BUTTON-SavingWithdraw IN FRAME Dialog-Frame /* Withdraw */
DO:
  DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO.
  DEFINE VARIABLE iAccNum AS INTEGER NO-UNDO.
  
  iAccNum = INTEGER(FILL-IN-SavingAccNumber:SCREEN-VALUE) NO-ERROR.
  
  IF iAccNum = 0 OR iAccNum = ? THEN DO:
    MESSAGE "Invalid account number" VIEW-AS ALERT-BOX ERROR.
    RETURN.
  END.
  
  RUN Account-dialog-box(
    INPUT "FORWITHDRAW", 
    INPUT iAccNum,
    OUTPUT lSuccess
  ).
  
  /* Debug message - remove after testing */
  MESSAGE "Withdraw dialog returned. Success = " + STRING(lSuccess) 
    VIEW-AS ALERT-BOX INFORMATION.
  
  IF lSuccess THEN DO:
    RUN refresh-account-data.
    MESSAGE "Balance and transaction history updated!" 
      VIEW-AS ALERT-BOX INFO BUTTONS OK.
  END.
  ELSE DO:
    MESSAGE "Transaction was not completed successfully." 
      VIEW-AS ALERT-BOX WARNING.
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-FilterSavingAccTrans
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-FilterSavingAccTrans Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-FilterSavingAccTrans IN FRAME Dialog-Frame /* Filter */
DO:
   RUN load-transaction-history.
     
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME SavingAccDetails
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
   oReportService = NEW ReportServices().
  RUN initAccountTypes.
   FRAME Dialog-Frame:TITLE = "Savings Account Details".
   DO WITH FRAME Dialog-Frame:
      ASSIGN
          FILL-IN-SavingAccNumber:SCREEN-VALUE = STRING(iAcctNum)
          FILL-IN-SavingAccBalance:SCREEN-VALUE = STRING(dBalance)
          FILL-IN-SavingdtTransferlmt:SCREEN-VALUE = STRING(dTransferLimit)
          FILL-IN-SavingAccIfsc:SCREEN-VALUE = cBranchCode
          COMBO-BOX-SavingAccType:SCREEN-VALUE = cAccType.
  END.
            FILL-IN-SavingAccNumber:SENSITIVE IN FRAME Dialog-Frame    = FALSE.
            FILL-IN-SavingAccBalance:SENSITIVE  IN FRAME Dialog-Frame   = FALSE.
            FILL-IN-SavingdtTransferlmt:SENSITIVE IN FRAME Dialog-Frame = FALSE.
            FILL-IN-SavingAccIfsc:SENSITIVE      IN FRAME Dialog-Frame  = FALSE.
            COMBO-BOX-SavingAccType:SENSITIVE    IN FRAME Dialog-Frame  = FALSE.
   RUN populate-account-details.
  
  /* Set initial filter to DEPOSIT */
  COMBO-BOX-FilterSavingAccTrans:SCREEN-VALUE IN FRAME Dialog-Frame = "DEPOSIT".
  
  RUN load-transaction-history.
  
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
  IF VALID-OBJECT(oReportService) THEN 
    DELETE OBJECT oReportService NO-ERROR.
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
  DISPLAY FILL-IN-SavingAccNumber FILL-IN-SavingAccBalance 
          FILL-IN-SavingdtTransferlmt FILL-IN-SavingAccIfsc 
          COMBO-BOX-SavingAccType COMBO-BOX-FilterSavingAccTrans 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-12 RECT-13 RECT-17 RECT-18 FILL-IN-SavingAccNumber 
         BUTTON-SavingDeposit FILL-IN-SavingAccBalance 
         FILL-IN-SavingdtTransferlmt FILL-IN-SavingAccIfsc 
         BUTTON-SavingWithdraw COMBO-BOX-SavingAccType 
         COMBO-BOX-FilterSavingAccTrans BUTTON-Report SavingAccDetails Btn_OK 
         Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initAccountTypes Dialog-Frame 
PROCEDURE initAccountTypes :
/*------------------------------------------------------------------------------
 Purpose:
 Notes:
------------------------------------------------------------------------------*/
DEFINE VARIABLE oSvc AS AccountTypeServices NO-UNDO.
DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
DEFINE VARIABLE oArr AS JsonArray NO-UNDO.
DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
DEFINE VARIABLE i AS INTEGER NO-UNDO.

/* Clear existing items */
    COMBO-BOX-SavingAccType:LIST-ITEMS IN FRAME Dialog-Frame = "".
    
    /* Fetch account types from service */
    oSvc = NEW AccountTypeServices().
    oResponse = oSvc:getAccountTypes().
    
    /* Check if response is successful */
    IF oResponse:GetCharacter("status") = "success" THEN DO:
        oArr = oResponse:GetJsonArray("AccountTypes").
        
        /* Iterate through JsonArray and populate combo */
        DO i = 1 TO oArr:Length:
            oObj = oArr:GetJsonObject(i).
            COMBO-BOX-SavingAccType:ADD-LAST(oObj:GetCharacter("Type")).
        END.
    END.
    ELSE DO:
        MESSAGE "Failed to load Account Types" VIEW-AS ALERT-BOX ERROR.
    END.
    
    /* Clean up service object */
    DELETE OBJECT oSvc NO-ERROR.
    



END PROCEDURE.


PROCEDURE populate-account-details :
/*------------------------------------------------------------------------------
  Purpose:     Populate the account detail fields from JSON data
  Parameters:  <none>
  Notes:       Uses the input parameters lcAccountData and iAccountNum
------------------------------------------------------------------------------*/
  
  DEFINE VARIABLE oParser AS ObjectModelParser NO-UNDO.
  DEFINE VARIABLE oData AS JsonObject NO-UNDO.
  DEFINE VARIABLE oAccountObj AS JsonObject NO-UNDO.
  DEFINE VARIABLE cStatus AS CHARACTER NO-UNDO.
  
  DO ON ERROR UNDO, THROW:
    /* Check if we have data */
    IF plcAccountDetails = "" OR plcAccountDetails = ? THEN DO:
      MESSAGE "No account data provided" VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    /* Parse the JSON response - direct response, no wrapper */
    oParser = NEW ObjectModelParser().
    oData = CAST(oParser:Parse(plcAccountDetails), JsonObject) NO-ERROR.
    
    IF NOT VALID-OBJECT(oData) THEN DO:
      MESSAGE "Invalid JSON response" VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    /* Check status */
    cStatus = IF oData:Has("status") 
              THEN oData:GetCharacter("status") 
              ELSE "unknown".
    
    IF cStatus = "error" THEN DO:
      MESSAGE "Error loading account: " + 
              (IF oData:Has("message") THEN oData:GetCharacter("message") ELSE "Unknown error")
        VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    IF cStatus = "success" THEN DO:
      /* Get the account_details object */
      IF oData:Has("account_details") THEN DO:
        oAccountObj = oData:GetJsonObject("account_details") NO-ERROR.
        
        IF VALID-OBJECT(oAccountObj) THEN DO:
          /* Populate the form fields with account data */
          IF oAccountObj:Has("account_number") THEN
            FILL-IN-SavingAccNumber:SCREEN-VALUE IN FRAME Dialog-Frame = 
              oAccountObj:GetCharacter("account_number").
          
          IF oAccountObj:Has("account_type") THEN
            COMBO-BOX-SavingAccType:SCREEN-VALUE IN FRAME Dialog-Frame = 
              oAccountObj:GetCharacter("account_type").
          
          /* Populate savings-specific fields */
          IF oAccountObj:Has("balance") THEN
            FILL-IN-SavingAccBalance:SCREEN-VALUE IN FRAME Dialog-Frame = 
              oAccountObj:GetCharacter("balance").
          ELSE
            FILL-IN-SavingAccBalance:SCREEN-VALUE IN FRAME Dialog-Frame = "0.00".
          
          IF oAccountObj:Has("transfer_limit") THEN
            FILL-IN-SavingdtTransferlmt:SCREEN-VALUE IN FRAME Dialog-Frame = 
              oAccountObj:GetCharacter("transfer_limit").
          ELSE
            FILL-IN-SavingdtTransferlmt:SCREEN-VALUE IN FRAME Dialog-Frame = "50000.00".
          
          IF oAccountObj:Has("ifsc_code") THEN
            FILL-IN-SavingAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = 
              oAccountObj:GetCharacter("ifsc_code").
          ELSE
            FILL-IN-SavingAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = "".
        END.
        ELSE DO:
          MESSAGE "Account details object is invalid" VIEW-AS ALERT-BOX WARNING.
        END.
      END.
/*      ELSE DO:                                                                    */
/*        MESSAGE "Account details not found in response" VIEW-AS ALERT-BOX WARNING.*/
/*      END.                                                                        */
    END.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error populating account details: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.
  FINALLY:
    DELETE OBJECT oParser NO-ERROR.
    DELETE OBJECT oData NO-ERROR.
    DELETE OBJECT oAccountObj NO-ERROR.
  END FINALLY.
  END PROCEDURE.


PROCEDURE Account-dialog-box:
 DEFINE INPUT  PARAMETER pcButtonType AS CHARACTER NO-UNDO.
    DEFINE INPUT  PARAMETER iaccnum      AS INTEGER   NO-UNDO.
    DEFINE OUTPUT PARAMETER lSuccess     AS LOGICAL   NO-UNDO.
    
    /* Initialize output parameter */
    lSuccess = FALSE.
    
    IF pcButtonType = "FORDEPOSIT" THEN DO:
        RUN Deposit-Screen.w(
            INPUT "FORDEPOSIT", 
            INPUT iaccnum,
            OUTPUT lSuccess  /* ✅ Capture success status from child window */
        ).
    END.
    ELSE IF pcButtonType = "FORWITHDRAW" THEN DO:
        RUN Deposit-Screen.w(
            INPUT "FORWITHDRAW", 
            INPUT iaccnum,
            OUTPUT lSuccess  /* ✅ Capture success status from child window */
        ).
    END.
    
    
END PROCEDURE.

PROCEDURE load-transaction-history :
/*------------------------------------------------------------------------------
  Purpose:     Load transaction history from backend with filter
  Parameters:  <none>
  Notes:       Calls the backend method getTransactionHistoryFiltered
------------------------------------------------------------------------------*/
  DEFINE VARIABLE oBackend AS CLASS TxnServices NO-UNDO.
  DEFINE VARIABLE lcTxnData AS LONGCHAR NO-UNDO.
  DEFINE VARIABLE iAccNum AS INTEGER NO-UNDO.
  DEFINE VARIABLE cFilterType AS CHARACTER NO-UNDO.
  
  DO ON ERROR UNDO, THROW:
    /* Get account number from screen */
    iAccNum = INTEGER(FILL-IN-SavingAccNumber:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
    
    IF iAccNum = 0 OR iAccNum = ? THEN DO:
      MESSAGE "Invalid account number" VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    /* Get current filter value */
    cFilterType = COMBO-BOX-FilterSavingAccTrans:SCREEN-VALUE IN FRAME Dialog-Frame.
   
    /* Call backend to get filtered transaction history */
    oBackend = NEW TxnServices().
    lcTxnData = oBackend:getTransactionHistoryFiltered(iAccNum, cFilterType).
   
    /* Parse and populate temp-table */
    RUN populate-transaction-table(lcTxnData).
    
    /* Close and reopen query to refresh browse */
    IF QUERY SavingAccDetails:IS-OPEN THEN  
      CLOSE QUERY SavingAccDetails.
    
    OPEN QUERY SavingAccDetails FOR EACH ttAcctDetails.
    
/*    /* Force browse to refresh display */    */
   // SavingAccDetails:REFRESH() IN FRAME Dialog-Frame.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error loading transaction history: " + e:GetMessage(1)
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.
  FINALLY:
    IF VALID-OBJECT(oBackend) THEN DELETE OBJECT oBackend NO-ERROR.
  END FINALLY.
END PROCEDURE.

PROCEDURE populate-transaction-table :
/*------------------------------------------------------------------------------
  Purpose:     Parse JSON and populate temp-table with transaction data
  Parameters:  INPUT lcJsonData - JSON string from backend
  Notes:       
------------------------------------------------------------------------------*/
 DEFINE INPUT PARAMETER lcJsonData AS LONGCHAR NO-UNDO.
  
  DEFINE VARIABLE oParser AS ObjectModelParser NO-UNDO.
  DEFINE VARIABLE oData AS JsonObject NO-UNDO.
  DEFINE VARIABLE oTxnArray AS JsonArray NO-UNDO.
  DEFINE VARIABLE oTxn AS JsonObject NO-UNDO.
  DEFINE VARIABLE cStatus AS CHARACTER NO-UNDO.
  DEFINE VARIABLE i AS INTEGER NO-UNDO.
  
  DO ON ERROR UNDO, THROW:
    /* Empty existing temp-table */
    EMPTY TEMP-TABLE ttAcctDetails.
    
    /* Parse JSON - direct response, no wrapper */
    oParser = NEW ObjectModelParser().
    oData = CAST(oParser:Parse(lcJsonData), JsonObject) NO-ERROR.
    
    IF NOT VALID-OBJECT(oData) THEN DO:
      MESSAGE "Invalid JSON response" VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    /* Check status */
    cStatus = IF oData:Has("status") 
              THEN oData:GetCharacter("status") 
              ELSE "unknown".
    
    IF cStatus = "error" THEN DO:
      MESSAGE "Error from backend: " + 
              (IF oData:Has("message") THEN oData:GetCharacter("message") ELSE "Unknown error")
        VIEW-AS ALERT-BOX ERROR.
      RETURN.
    END.
    
    /* Extract transaction history array */
    IF oData:Has("transaction_history") THEN DO:
      oTxnArray = oData:GetJsonArray("transaction_history") NO-ERROR.
      
      IF VALID-OBJECT(oTxnArray) THEN DO:
        DO i = 1 TO oTxnArray:Length:
          oTxn = oTxnArray:GetJsonObject(i) NO-ERROR.
          
          IF VALID-OBJECT(oTxn) THEN DO:
            CREATE ttAcctDetails.
            ASSIGN
              ttAcctDetails.TxnId = INTEGER(oTxn:GetCharacter("txn_id")) 
              ttAcctDetails.TxnDate = DATE(oTxn:GetCharacter("txn_date")) 
              ttAcctDetails.AcctNum = INTEGER(oTxn:GetCharacter("account_number"))
              ttAcctDetails.TxnDetail = oTxn:GetCharacter("txn_detail") 
              ttAcctDetails.WithdrawAmount = DECIMAL(oTxn:GetCharacter("withdraw_amount")) 
              ttAcctDetails.DepositAmount = DECIMAL(oTxn:GetCharacter("deposit_amount")) 
              ttAcctDetails.Balance = DECIMAL(oTxn:GetCharacter("balance")) NO-ERROR.
          END.
        END.
      END.
    END.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error parsing transaction data: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.
  FINALLY:
    DELETE OBJECT oParser NO-ERROR.
    DELETE OBJECT oData NO-ERROR.
    DELETE OBJECT oTxnArray NO-ERROR.
  END FINALLY.
END PROCEDURE.

PROCEDURE refresh-account-data:
/*------------------------------------------------------------------------------
 Purpose: Refresh account balance and transaction history after deposit/withdraw
 Notes:   Calls backend to get latest account details and transaction history
------------------------------------------------------------------------------*/
   DEFINE VARIABLE lcAccountData AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE oParser AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oData AS JsonObject NO-UNDO.
    DEFINE VARIABLE iAccNum AS INTEGER NO-UNDO.
    DEFINE VARIABLE dBalance AS DECIMAL NO-UNDO.
    DEFINE VARIABLE iBalance AS INTEGER NO-UNDO.
    DEFINE VARIABLE dTransferLimit AS DECIMAL NO-UNDO.
    DEFINE VARIABLE oAcctSvc     AS AccountServices NO-UNDO.
    
    DO ON ERROR UNDO, THROW:
        
        /* Get current account number */
        iAccNum = INTEGER(FILL-IN-SavingAccNumber:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
        
        IF iAccNum = 0 OR iAccNum = ? THEN DO:
            MESSAGE "Invalid account number" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        
        
        oAcctSvc = NEW AccountServices().
        /* Call getAccountDetails method directly */
        lcAccountData = oAcctSvc:getAccountDetails(iAccNum).
        
        /* Parse response */
        oParser = NEW ObjectModelParser().
        oData = CAST(oParser:Parse(lcAccountData), JsonObject) NO-ERROR.
        
        IF NOT VALID-OBJECT(oData) THEN DO:
            MESSAGE "Failed to parse JSON" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        
        /* Check status */
        IF NOT oData:Has("status") THEN DO:
            MESSAGE "Response missing 'status' field!" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        
        IF oData:GetCharacter("status") <> "success" THEN DO:
            MESSAGE "Backend returned error status" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        
        /* Get balance directly from response */
        IF NOT oData:Has("Balance") THEN DO:
            MESSAGE "Response missing 'Balance' field!" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        
        /* Get balance as decimal directly (not string) */
        dBalance = oData:GetDecimal("Balance") NO-ERROR.
        
        /* Convert to integer for the fill-in */
        iBalance = INTEGER(dBalance) NO-ERROR.
        
        ASSIGN
            FILL-IN-SavingAccBalance:SCREEN-VALUE IN FRAME Dialog-Frame = STRING(iBalance) NO-ERROR.
        
        /* Also update transfer limit */
        IF oData:Has("TransferLimit") THEN DO:
            dTransferLimit = oData:GetDecimal("TransferLimit") NO-ERROR.
            ASSIGN
                FILL-IN-SavingdtTransferlmt:SCREEN-VALUE IN FRAME Dialog-Frame = 
                    STRING(INTEGER(dTransferLimit)) NO-ERROR.
            DISPLAY FILL-IN-SavingdtTransferlmt WITH FRAME Dialog-Frame.
        END.
      
        RUN load-transaction-history.
        
        MESSAGE "Balance updated successfully to: " + STRING(iBalance)
          VIEW-AS ALERT-BOX INFORMATION TITLE "Success".
        
    END.
    
    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error in refresh-account-data:" SKIP
                e:GetMessage(1)
          VIEW-AS ALERT-BOX ERROR.
    END CATCH.
    
    FINALLY:
        IF VALID-OBJECT(oParser) THEN DELETE OBJECT oParser NO-ERROR.
        IF VALID-OBJECT(oData) THEN DELETE OBJECT oData NO-ERROR.
        IF VALID-OBJECT(oAcctSvc) THEN DELETE OBJECT oAcctSvc NO-ERROR.
    END FINALLY.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

