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
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
DEFINE TEMP-TABLE ttTransaction NO-UNDO
    FIELD TxnId          AS INTEGER
    FIELD AcctNum        AS INTEGER
   FIELD TxnType        AS CHARACTER  /* "DEPOSIT" or "WITHDRAW" */
    FIELD DepositAmount  AS DECIMAL
    FIELD WithdrawAmount AS DECIMAL
    FIELD TxnDate        AS DATE
    FIELD TxnDetail      AS CHARACTER  
    FIELD Balance        AS DECIMAL
    INDEX idx1 TxnId.

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER pcButtontype AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER iAccountNum AS INTEGER NO-UNDO.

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

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-15 FILL-IN-WithdrawTransID ~
FILL-IN-WithdrawAcc FILL-IN-WithdrawAmt COMBO-BOX-WithdrawSrc ~
FILL-IN-WithdrawDate Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-WithdrawTransID ~
FILL-IN-WithdrawAcc FILL-IN-WithdrawAmt COMBO-BOX-WithdrawSrc ~
FILL-IN-WithdrawDate 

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

DEFINE VARIABLE COMBO-BOX-WithdrawSrc AS CHARACTER FORMAT "X(256)":U 
     LABEL "Source" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Cash","UPI" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-WithdrawAcc AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL " To Account #" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-WithdrawAmt AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-WithdrawDate AS DATE FORMAT "99/99/99":U 
     LABEL "Withdraw Date" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-WithdrawTransID AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "Transaction ID" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-15
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 48 BY 7.75.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-WithdrawTransID AT ROW 3 COL 24 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-WithdrawAcc AT ROW 4.25 COL 24 COLON-ALIGNED WIDGET-ID 8
     FILL-IN-WithdrawAmt AT ROW 5.75 COL 24 COLON-ALIGNED WIDGET-ID 10
     COMBO-BOX-WithdrawSrc AT ROW 7.25 COL 24 COLON-ALIGNED WIDGET-ID 16
     FILL-IN-WithdrawDate AT ROW 8.5 COL 24 COLON-ALIGNED WIDGET-ID 12
     Btn_OK AT ROW 10.75 COL 12
     Btn_Cancel AT ROW 10.75 COL 41
     "Withdraw Info" VIEW-AS TEXT
          SIZE 22 BY 1.25 AT ROW 1.25 COL 25 WIDGET-ID 2
          FONT 8
     RECT-15 AT ROW 2.5 COL 11 WIDGET-ID 4
     SPACE(13.99) SKIP(2.02)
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
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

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
  RUN initialize-form-Withdraw.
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
  DISPLAY FILL-IN-WithdrawTransID FILL-IN-WithdrawAcc FILL-IN-WithdrawAmt 
          COMBO-BOX-WithdrawSrc FILL-IN-WithdrawDate 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-15 FILL-IN-WithdrawTransID FILL-IN-WithdrawAcc 
         FILL-IN-WithdrawAmt COMBO-BOX-WithdrawSrc FILL-IN-WithdrawDate Btn_OK 
         Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initialize-form-Withdraw Dialog-Frame 
PROCEDURE initialize-form-Withdraw :
DO ON ERROR UNDO, THROW:
    /* Set today's date */
//    Deposit-Date:SCREEN-VALUE IN FRAME FRAME-N = STRING(TODAY, "99/99/9999").
    
    /* Set the account number from input parameter */
    FILL-IN-WithdrawAcc:SCREEN-VALUE IN FRAME Dialog-Frame = STRING(iAccountNum).
    
    /* Generate Transaction ID using sequence */
    FILL-IN-WithdrawTransID:SCREEN-VALUE IN FRAME Dialog-Frame = STRING(NEXT-VALUE(Seq_TxnId)).
    
    /* Set default source to Cash */
    
      IF COMBO-BOX-WithdrawSrc:NUM-ITEMS IN FRAME Dialog-Frame = 0 THEN DO:
                    COMBO-BOX-WithdrawSrc:ADD-LAST("Cash") IN FRAME Dialog-Frame.
                    COMBO-BOX-WithdrawSrc:ADD-LAST("UPI") IN FRAME Dialog-Frame.
                    COMBO-BOX-WithdrawSrc:ADD-LAST("Net Banking") IN FRAME Dialog-Frame.
                END.
    
    /* Set focus to Amount field */
    APPLY "ENTRY":U TO FILL-IN-WithdrawAmt IN FRAME Dialog-Frame.
    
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
  DEFINE VARIABLE cAmount AS DECIMAL NO-UNDO.
  DEFINE VARIABLE dAmount AS DECIMAL NO-UNDO.
  DEFINE VARIABLE cSource AS CHARACTER NO-UNDO.
  DEFINE VARIABLE cTransactionId AS INTEGER NO-UNDO.
  DEFINE VARIABLE dtTransactionDate AS DATE NO-UNDO.
  DEFINE VARIABLE iAccNum AS INTEGER NO-UNDO.
  DEFINE VARIABLE lcTransactionResult AS LONGCHAR NO-UNDO.
  
  DO ON ERROR UNDO, THROW:
    /* Get values from screen */
    ASSIGN
      cAmount = DECIMAL(FILL-IN-WithdrawAmt:SCREEN-VALUE IN FRAME Dialog-Frame).
      cSource = COMBO-BOX-WithdrawSrc:SCREEN-VALUE IN FRAME Dialog-Frame.
      cTransactionId = INTEGER(FILL-IN-WithdrawTransID:SCREEN-VALUE IN FRAME Dialog-Frame).
      dtTransactionDate = DATE(FILL-IN-WithdrawDate:SCREEN-VALUE IN FRAME Dialog-Frame).
      iAccNum = INTEGER(FILL-IN-WithdrawAcc:SCREEN-VALUE IN FRAME Dialog-Frame).
    
    /* Validate amount */
    IF  cAmount = ? THEN DO:
      MESSAGE "Please enter an amount" VIEW-AS ALERT-BOX WARNING.
      RETURN.
    END.
    
    /* Convert amount to decimal */
    dAmount = DECIMAL(cAmount) NO-ERROR.
    IF dAmount <= 0 THEN DO:
      MESSAGE "Please enter a valid amount greater than 0" VIEW-AS ALERT-BOX WARNING.
      RETURN.
    END.
    
    /* Validate source */
    IF cSource = "" OR cSource = ? THEN DO:
      MESSAGE "Please select a source" VIEW-AS ALERT-BOX WARNING.
      RETURN.
    END.
    
    /* Create temp table record based on transaction type */
    EMPTY TEMP-TABLE ttTransaction.
    
    CREATE ttTransaction.
    ASSIGN
      ttTransaction.TxnId = cTransactionId
      ttTransaction.AcctNum = iAccNum
      ttTransaction.TxnType = IF pcButtontype = "FORDEPOSIT" THEN "DEPOSIT" ELSE "WITHDRAW"
      ttTransaction.TxnDate = dtTransactionDate
      ttTransaction.TxnDetail = cSource.
    
    /* Set deposit or withdraw amount based on transaction type */
    IF pcButtontype = "FORDEPOSIT" THEN DO:
      ASSIGN
        ttTransaction.DepositAmount = dAmount
        ttTransaction.WithdrawAmount = 0.
    END.
    ELSE DO:
      ASSIGN
        ttTransaction.DepositAmount = 0
        ttTransaction.WithdrawAmount = dAmount.
    END.
    
    /* Call backend to save transaction */
    oProcessingTransactiondbtojson = NEW TxnServices().
    
    lcTransactionResult = oProcessingTransactiondbtojson:saveTransaction(INPUT TABLE ttTransaction).
    
    /* Display result */
    RUN display-result(INPUT lcTransactionResult).
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error processing transaction: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.
  FINALLY:
    IF VALID-OBJECT(oProcessingTransactiondbtojson) THEN 
      DELETE OBJECT oProcessingTransactiondbtojson.
  END FINALLY.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

