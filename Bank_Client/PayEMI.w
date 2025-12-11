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
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
USING AccountServices.*.
/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER iAccNum AS INTEGER NO-UNDO.
/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS Btn_OK Btn_Cancel 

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

DEFINE VARIABLE FILL-IN-EMIAccount AS INTEGER FORMAT "->,>>>,>>9":U INITIAL 0 
     LABEL "To Account" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-EMIAmnt AS DECIMAL FORMAT "->>,>>9.99":U INITIAL 0 
     LABEL "Amount" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-EMIDate AS DATE FORMAT "99/99/99":U 
     LABEL "EMI Date" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     Btn_OK AT ROW 9.5 COL 10
     Btn_Cancel AT ROW 9.5 COL 32
     SPACE(7.12) SKIP(1.64)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "EMI Details"
         DEFAULT-BUTTON Btn_OK CANCEL-BUTTON Btn_Cancel WIDGET-ID 100.

DEFINE FRAME FRAME-EMIDetails
     FILL-IN-EMIDate AT ROW 1.5 COL 14 COLON-ALIGNED WIDGET-ID 2
     FILL-IN-EMIAmnt AT ROW 3 COL 14 COLON-ALIGNED WIDGET-ID 4
     FILL-IN-EMIAccount AT ROW 4.75 COL 14 COLON-ALIGNED WIDGET-ID 6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 4 ROW 1.75
         SIZE 47 BY 6.75
         TITLE "EMI Details" WIDGET-ID 200.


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
ASSIGN FRAME FRAME-EMIDetails:FRAME = FRAME Dialog-Frame:HANDLE.

/* SETTINGS FOR DIALOG-BOX Dialog-Frame
                                                                        */

DEFINE VARIABLE XXTABVALXX AS LOGICAL NO-UNDO.

ASSIGN XXTABVALXX = FRAME FRAME-EMIDetails:MOVE-BEFORE-TAB-ITEM (Btn_OK:HANDLE IN FRAME Dialog-Frame)
/* END-ASSIGN-TABS */.

ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FRAME FRAME-EMIDetails
                                                                        */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* EMI Details */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
  DEFINE VARIABLE oProcessor AS TxnServices NO-UNDO.
  DEFINE VARIABLE lcResult AS LONGCHAR NO-UNDO.
  DEFINE VARIABLE dAmount AS DECIMAL NO-UNDO.
  DEFINE VARIABLE dtEMI AS DATE NO-UNDO.
  DEFINE VARIABLE iToAcc AS INTEGER NO-UNDO.
  DEFINE VARIABLE oParser AS ObjectModelParser NO-UNDO.
  DEFINE VARIABLE oData AS JsonObject NO-UNDO.
  DEFINE VARIABLE cStatus AS CHARACTER NO-UNDO.
  DEFINE VARIABLE cMessage AS CHARACTER NO-UNDO.
  
  DO ON ERROR UNDO, THROW:
    /* Validate inputs */
    IF FILL-IN-EMIDate:SCREEN-VALUE IN FRAME FRAME-EMIDetails = "" OR 
       FILL-IN-EMIAmnt:SCREEN-VALUE = "" OR 
       FILL-IN-EMIAccount:SCREEN-VALUE = "" THEN DO:
        MESSAGE "Please fill all required fields" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    
    /* Convert screen values */
    ASSIGN
        dtEMI = DATE(FILL-IN-EMIDate:SCREEN-VALUE IN FRAME FRAME-EMIDetails)
        dAmount = DECIMAL(FILL-IN-EMIAmnt:SCREEN-VALUE IN FRAME FRAME-EMIDetails)
        iToAcc = INTEGER(FILL-IN-EMIAccount:SCREEN-VALUE IN FRAME FRAME-EMIDetails)
        NO-ERROR.
    
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "Invalid input values" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    
    IF dAmount <= 0 THEN DO:
        MESSAGE "EMI amount must be greater than zero" VIEW-AS ALERT-BOX ERROR.
        RETURN NO-APPLY.
    END.
    
    /* Process EMI payment */
    oProcessor = NEW TxnServices().
    lcResult = oProcessor:saveLoanEMIPayment(iAccNum, dtEMI, dAmount, iToAcc).
    DELETE OBJECT oProcessor NO-ERROR.
    
    /* Parse response - direct JSON, no wrapper */
    oParser = NEW ObjectModelParser().
    oData = CAST(oParser:Parse(lcResult), JsonObject) NO-ERROR.
    
    IF VALID-OBJECT(oData) THEN DO:
      /* Get status */
      cStatus = IF oData:Has("status") 
                THEN oData:GetCharacter("status") 
                ELSE "unknown".
      
      IF cStatus = "success" THEN DO:
        /* Build success message */
        cMessage = IF oData:Has("message") 
                   THEN oData:GetCharacter("message") 
                   ELSE "EMI payment processed successfully!".
        
        /* Add additional details */
        IF oData:Has("emi_number") THEN
          cMessage = cMessage + "~n~nEMI Number: " + oData:GetCharacter("emi_number").
        
        IF oData:Has("remaining_balance") THEN
          cMessage = cMessage + "~nRemaining Balance: " + oData:GetCharacter("remaining_balance").
        
        MESSAGE cMessage VIEW-AS ALERT-BOX INFORMATION TITLE "Success".
        
        /* Close the window */
        APPLY "CLOSE":U TO THIS-PROCEDURE.
      END.
      ELSE DO:
        /* Error response */
        cMessage = IF oData:Has("message") 
                   THEN oData:GetCharacter("message") 
                   ELSE "EMI payment failed!".
        
        MESSAGE cMessage VIEW-AS ALERT-BOX ERROR TITLE "Error".
      END.
    END.
    ELSE DO:
      MESSAGE "Invalid response from server" VIEW-AS ALERT-BOX ERROR.
    END.
    
  END.
  CATCH e AS Progress.Lang.Error:
    MESSAGE "Error processing EMI payment: " + e:GetMessage(1) 
      VIEW-AS ALERT-BOX ERROR.
  END CATCH.
  FINALLY:
    DELETE OBJECT oParser NO-ERROR.
    DELETE OBJECT oData NO-ERROR.
  END FINALLY.
    
    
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
  FILL-IN-EMIDate:SCREEN-VALUE IN FRAME FRAME-EMIDetails = STRING(TODAY, "99/99/9999").
    
    FILL-IN-EMIAccount:SCREEN-VALUE IN FRAME FRAME-EMIDetails = STRING(iAccNum).
    
    APPLY "ENTRY":U TO FILL-IN-EMIAmnt IN FRAME FRAME-EMIDetails.
  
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
  HIDE FRAME FRAME-EMIDetails.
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
  ENABLE Btn_OK Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
  DISPLAY FILL-IN-EMIDate FILL-IN-EMIAmnt FILL-IN-EMIAccount 
      WITH FRAME FRAME-EMIDetails.
  ENABLE FILL-IN-EMIDate FILL-IN-EMIAmnt FILL-IN-EMIAccount 
      WITH FRAME FRAME-EMIDetails.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-EMIDetails}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

