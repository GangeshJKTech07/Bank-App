&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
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
USING Progress.Json.ObjectModel.ObjectModelParser.
USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.
USING UI-proj1.*.
USING Progress.Lang.*.

/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/
DEFINE TEMP-TABLE ttTransaction NO-UNDO
    FIELD TxnId          AS INTEGER
    FIELD AcctNum        AS INTEGER
    FIELD TxnType        AS CHARACTER  /* "DEPOSIT" or "WITHDRAW" */
    FIELD DepositAmount  AS DECIMAL
    FIELD WithdrawAmount AS DECIMAL
    FIELD TxnDate        AS DATE
    FIELD TxnDetail      AS CHARACTER  
    FIELD Balance        AS DECIMAL
    .



/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER pcButtontype AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER iAccountNum AS INTEGER NO-UNDO.
DEFINE OUTPUT PARAMETER lSuccess AS LOGICAL   NO-UNDO.

/* Local Variable Definitions ---                                       */
DEFINE VARIABLE oProcessingTransactiondbtojson AS TxnServices NO-UNDO.
DEFINE VARIABLE lcDepositResult AS LONGCHAR NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON Cancel 
     LABEL "Cancel" 
     SIZE 15 BY 1.13.

DEFINE BUTTON OK 
     LABEL "OK" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE Source AS CHARACTER FORMAT "X(256)":U 
     LABEL "Source" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 25 BY 1 NO-UNDO.

DEFINE VARIABLE Amount AS CHARACTER FORMAT "X(256)":U 
     LABEL "Amount" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1 NO-UNDO.

DEFINE VARIABLE Deposit-Date AS CHARACTER FORMAT "X(256)":U 
     LABEL "Deposit Date" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1 NO-UNDO.

DEFINE VARIABLE To-Account AS CHARACTER FORMAT "X(256)":U 
     LABEL "To Account" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1 NO-UNDO.

DEFINE VARIABLE TRANSACTION-ID AS CHARACTER FORMAT "X(256)":U 
     LABEL "Transaction Id" 
     VIEW-AS FILL-IN 
     SIZE 25 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     SPACE(62.36) SKIP(13.80)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>" WIDGET-ID 100.

DEFINE FRAME FRAME-N
     Deposit-Date AT ROW 2 COL 19 COLON-ALIGNED WIDGET-ID 2
     Amount AT ROW 3.75 COL 19 COLON-ALIGNED WIDGET-ID 4
     To-Account AT ROW 5.5 COL 19 COLON-ALIGNED WIDGET-ID 6
     Source AT ROW 7.25 COL 19 COLON-ALIGNED WIDGET-ID 10
     TRANSACTION-ID AT ROW 8.75 COL 19 COLON-ALIGNED WIDGET-ID 8
     OK AT ROW 11 COL 11 WIDGET-ID 12
     Cancel AT ROW 11 COL 38 WIDGET-ID 14
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 2 ROW 1.5
         SIZE 60 BY 12.75
         TITLE "" WIDGET-ID 200.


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
/* REPARENT FRAME */
ASSIGN FRAME FRAME-N:FRAME = FRAME Dialog-Frame:HANDLE.

/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FRAME FRAME-N
                                                                        */
/* _RUN-TIME-ATTRIBUTES-END */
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


&Scoped-define FRAME-NAME FRAME-N
&Scoped-define SELF-NAME Cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Cancel Dialog-Frame
ON CHOOSE OF Cancel IN FRAME FRAME-N /* Cancel */
DO:
/*   lSuccess = FALSE.          */
/*  APPLY "GO" TO FRAME FRAME-N.*/
APPLY "END-ERROR" TO SELF.
  RETURN NO-APPLY.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL OK Dialog-Frame
ON CHOOSE OF OK IN FRAME FRAME-N /* OK */
DO:
      RUN process-transaction.

  /* Close dialog if transaction succeeded */
  IF lSuccess THEN
    APPLY "GO" TO FRAME Dialog-Frame.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME Dialog-Frame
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
       lSuccess = FALSE.
//    gTransactionSuccessful = FALSE.
  RUN enable_UI.
  IF pcButtontype = "FORDEPOSIT" THEN DO:
    FRAME FRAME-N:TITLE = "Deposit Amount".
     FRAME Dialog-Frame:TITLE = "Deposit Amount".
    RUN initialize-form-Deposit.
  END.
  ELSE IF pcButtontype = "FORWITHDRAW" THEN DO:
    FRAME FRAME-N:TITLE = "Withdraw Amount".
    FRAME Dialog-Frame:TITLE = "Withdraw Amount".
    Deposit-Date:LABEL IN FRAME FRAME-N = "Withdraw Date".
    RUN initialize-form-Withdraw.
  END.
  ELSE DO:
    MESSAGE "Invalid button type: " pcButtontype VIEW-AS ALERT-BOX WARNING.
    lSuccess = FALSE.
    RETURN.
  END.
  
  WAIT-FOR GO OF FRAME FRAME-N.
  
 
    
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
  HIDE FRAME FRAME-N.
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
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
  DISPLAY Deposit-Date Amount To-Account Source TRANSACTION-ID 
      WITH FRAME FRAME-N.
  ENABLE Deposit-Date Amount To-Account Source TRANSACTION-ID OK Cancel 
      WITH FRAME FRAME-N.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-N}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initialize-form-Deposit Dialog-Frame 
PROCEDURE initialize-form-Deposit :
DO ON ERROR UNDO, THROW:
    /* Set today's date */
    Deposit-Date:SCREEN-VALUE IN FRAME FRAME-N = STRING(TODAY, "99/99/9999").
    
    /* Set the account number from input parameter */
    To-Account:SCREEN-VALUE IN FRAME FRAME-N = STRING(iAccountNum).
    
    /* Generate Transaction ID using sequence */
    TRANSACTION-ID:SCREEN-VALUE IN FRAME FRAME-N = STRING(NEXT-VALUE(Seq_TxnId)).
    
    /* Set default source to Cash */
    
      IF Source:NUM-ITEMS IN FRAME FRAME-N = 0 THEN DO:
                    Source:ADD-LAST("Cash") IN FRAME FRAME-N.
                    Source:ADD-LAST("UPI") IN FRAME FRAME-N.
                    Source:ADD-LAST("Net Banking") IN FRAME FRAME-N.
                END.
    
    /* Set focus to Amount field */
    APPLY "ENTRY":U TO Amount IN FRAME FRAME-N.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error initializing form: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.

END PROCEDURE.

PROCEDURE initialize-form-Withdraw :

  DO ON ERROR UNDO, THROW:
    /* Set today's date */
    Deposit-Date:SCREEN-VALUE IN FRAME FRAME-N = STRING(TODAY, "99/99/9999").
   
    To-Account:SCREEN-VALUE IN FRAME FRAME-N = STRING(iAccountNum).
 
    TRANSACTION-ID:SCREEN-VALUE IN FRAME FRAME-N = STRING(NEXT-VALUE(Seq_TxnId)).

      IF Source:NUM-ITEMS IN FRAME FRAME-N = 0 THEN DO:
                    Source:ADD-LAST("Cash") IN FRAME FRAME-N.
                    Source:ADD-LAST("UPI") IN FRAME FRAME-N.
                    Source:ADD-LAST("Net Banking") IN FRAME FRAME-N.
                END.
    
    /* Set focus to Amount field */
    APPLY "ENTRY":U TO Amount IN FRAME FRAME-N.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error initializing form: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.

END PROCEDURE.



PROCEDURE process-transaction :
/*------------------------------------------------------------------------------
  Purpose:     Process deposit or withdraw transaction
------------------------------------------------------------------------------*/
  DEFINE VARIABLE dAmount      AS DECIMAL NO-UNDO.
  DEFINE VARIABLE cSource      AS CHARACTER NO-UNDO.
  DEFINE VARIABLE iTxnId       AS INTEGER NO-UNDO.
  DEFINE VARIABLE dtTxnDate    AS DATE NO-UNDO.
  DEFINE VARIABLE iAccNum      AS INTEGER NO-UNDO.
  DEFINE VARIABLE lcTxnResult  AS LONGCHAR NO-UNDO.
  DEFINE VARIABLE oTxnService  AS TxnServices NO-UNDO.

  lSuccess = FALSE.

  DO ON ERROR UNDO, THROW:

    ASSIGN
      dAmount    = DECIMAL(Amount:SCREEN-VALUE IN FRAME FRAME-N) 
      cSource    = Source:SCREEN-VALUE IN FRAME FRAME-N
      iTxnId     = INTEGER(TRANSACTION-ID:SCREEN-VALUE IN FRAME FRAME-N) 
      dtTxnDate  = DATE(Deposit-Date:SCREEN-VALUE IN FRAME FRAME-N) 
      iAccNum    = INTEGER(To-Account:SCREEN-VALUE IN FRAME FRAME-N) NO-ERROR.

    /* Validate inputs */
    IF dAmount <= 0 OR dAmount = ? THEN DO:
      MESSAGE "Enter a valid amount greater than 0" VIEW-AS ALERT-BOX WARNING.
      lSuccess = FALSE.
      RETURN.
    END.

    IF cSource = "" OR cSource = ? THEN DO:
      MESSAGE "Please select a source" VIEW-AS ALERT-BOX WARNING.
      lSuccess = FALSE.
      RETURN.
    END.

    /* Prepare temp-table record */
    EMPTY TEMP-TABLE ttTransaction.
    CREATE ttTransaction.
    ASSIGN
      ttTransaction.TxnId        = iTxnId
      ttTransaction.AcctNum      = iAccNum
      ttTransaction.TxnType      = IF pcButtontype = "FORDEPOSIT" THEN "DEPOSIT" ELSE "WITHDRAW"
      ttTransaction.TxnDate      = dtTxnDate
      ttTransaction.TxnDetail    = cSource
      ttTransaction.DepositAmount  = IF pcButtontype = "FORDEPOSIT" THEN dAmount ELSE 0
      ttTransaction.WithdrawAmount = IF pcButtontype = "FORWITHDRAW" THEN dAmount ELSE 0.

    /* Call backend service */
    oTxnService = NEW TxnServices().
    lcTxnResult = oTxnService:saveTransaction(INPUT TABLE ttTransaction).

    /* Display result and capture success status */
    RUN display-result(INPUT lcTxnResult).

  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Transaction error: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
    lSuccess = FALSE.
  END CATCH.
  FINALLY:
    IF VALID-OBJECT(oTxnService) THEN DELETE OBJECT oTxnService NO-ERROR.
  END FINALLY.
END PROCEDURE.


PROCEDURE display-result :

 DEFINE INPUT PARAMETER lcResult AS LONGCHAR NO-UNDO.

  DEFINE VARIABLE oParser   AS ObjectModelParser NO-UNDO.
  DEFINE VARIABLE oData     AS JsonObject NO-UNDO.
  DEFINE VARIABLE cStatus   AS CHARACTER NO-UNDO.
  DEFINE VARIABLE cMessage  AS CHARACTER NO-UNDO.

  lSuccess = FALSE.

  DO ON ERROR UNDO, THROW:

    IF lcResult = "" OR lcResult = ? THEN DO:
      MESSAGE "No response received from server" VIEW-AS ALERT-BOX ERROR.
      lSuccess = FALSE.
      RETURN.
    END.

    oParser = NEW ObjectModelParser().
    oData = CAST(oParser:Parse(lcResult), JsonObject) NO-ERROR.

    IF NOT VALID-OBJECT(oData) THEN DO:
      MESSAGE "Invalid JSON response from server" VIEW-AS ALERT-BOX ERROR.
      lSuccess = FALSE.
      RETURN.
    END.

    cStatus  = IF oData:Has("status")  THEN oData:GetCharacter("status")  ELSE "unknown".
    cMessage = IF oData:Has("message") THEN oData:GetCharacter("message") ELSE "".

    IF cStatus = "success" THEN DO:
      lSuccess = TRUE.
      IF oData:Has("new_balance") THEN
        cMessage = cMessage + "~n~nNew Balance: " + oData:GetCharacter("new_balance").
      MESSAGE cMessage VIEW-AS ALERT-BOX INFORMATION TITLE "Success".
       APPLY "END-ERROR" TO FRAME Dialog-Frame.
    END.
    ELSE DO:
      lSuccess = FALSE.
      MESSAGE cMessage VIEW-AS ALERT-BOX ERROR TITLE "Error".
    END.

  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error processing result: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
    lSuccess = FALSE.
  END CATCH.
  FINALLY:
    DELETE OBJECT oParser NO-ERROR.
    DELETE OBJECT oData NO-ERROR.
  END FINALLY.


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

