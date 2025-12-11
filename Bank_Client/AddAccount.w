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
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
USING Progress.Json.ObjectModel.JsonElement.*.
/* Parameters Definitions ---                                           */

DEFINE INPUT PARAMETER iCustID    AS INTEGER   NO-UNDO.
DEFINE INPUT PARAMETER cFirstName AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER cLastName  AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER cMode      AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER iAcctNum  AS INTEGER NO-UNDO.


/* Local Variable Definitions ---                                       */
DEFINE VARIABLE oSvc      AS AccountTypeServices NO-UNDO.
DEFINE VARIABLE oResponse AS JsonObject          NO-UNDO.
DEFINE VARIABLE oArr      AS JsonArray           NO-UNDO.
DEFINE VARIABLE oObj      AS JsonObject          NO-UNDO.
DEFINE VARIABLE i         AS INTEGER             NO-UNDO.
  DEFINE VARIABLE cAccType  AS CHARACTER           NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-10 RECT-11 FILL-IN-AddAccCustId ~
FILL-IN-AddAccFirstName FILL-IN-AddAccLastName COMBO-BOX-AccType ~
COMBO-BOX-AccSubType FILL-IN-AddAccIfsc FILL-IN-AddTransfer FILL-IN-ROI ~
FILL-IN-LoanAmt COMBO-BOX-LoanDuration Btn_Create Btn_Save Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-AddAccCustId ~
FILL-IN-AddAccFirstName FILL-IN-AddAccLastName COMBO-BOX-AccType ~
COMBO-BOX-AccSubType FILL-IN-AddAccIfsc FILL-IN-AddTransfer FILL-IN-ROI ~
FILL-IN-LoanAmt COMBO-BOX-LoanDuration 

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

DEFINE BUTTON Btn_Create AUTO-GO 
     LABEL "Create" 
     SIZE 15 BY 1.13
     BGCOLOR 8 .

DEFINE BUTTON Btn_Save 
     LABEL "Save" 
     SIZE 15 BY 1.13.

DEFINE VARIABLE COMBO-BOX-AccSubType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Acc Sub Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-AccType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Account Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-LoanDuration AS CHARACTER FORMAT "X(256)":U 
     LABEL "Loan Duration(Years)" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "1","2","3","4","5","6","7","8","9","10" 
     DROP-DOWN-LIST
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAccCustId AS CHARACTER FORMAT "X(256)":U 
     LABEL "Cust Id" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAccFirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "First Name" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAccIfsc AS CHARACTER FORMAT "X(256)":U 
     LABEL "IFSC Code" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAccLastName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Last Name" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddTransfer AS CHARACTER FORMAT "X(256)":U 
     LABEL "Transfer Limit" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LoanAmt AS CHARACTER FORMAT "X(256)":U INITIAL "0" 
     LABEL "Loan Amount" 
     VIEW-AS FILL-IN 
     SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-ROI AS CHARACTER FORMAT "X(256)":U 
     LABEL "Rate of Interest(%)" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-10
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 89 BY 2.

DEFINE RECTANGLE RECT-11
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 89 BY 6.5.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-AddAccCustId AT ROW 2.5 COL 15 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-AddAccFirstName AT ROW 2.5 COL 41 COLON-ALIGNED WIDGET-ID 8
     FILL-IN-AddAccLastName AT ROW 2.5 COL 68 COLON-ALIGNED WIDGET-ID 18
     COMBO-BOX-AccType AT ROW 5.75 COL 22 COLON-ALIGNED WIDGET-ID 28
     COMBO-BOX-AccSubType AT ROW 5.75 COL 65 COLON-ALIGNED WIDGET-ID 24
     FILL-IN-AddAccIfsc AT ROW 7.25 COL 22 COLON-ALIGNED WIDGET-ID 10
     FILL-IN-AddTransfer AT ROW 7.25 COL 65 COLON-ALIGNED WIDGET-ID 14
     FILL-IN-ROI AT ROW 7.25 COL 65 COLON-ALIGNED WIDGET-ID 12
     FILL-IN-LoanAmt AT ROW 9 COL 22 COLON-ALIGNED WIDGET-ID 16
     COMBO-BOX-LoanDuration AT ROW 9 COL 65 COLON-ALIGNED WIDGET-ID 26
     Btn_Create AT ROW 12.75 COL 18
     Btn_Save AT ROW 12.75 COL 18 WIDGET-ID 30
     Btn_Cancel AT ROW 12.75 COL 64
     RECT-10 AT ROW 2 COL 6 WIDGET-ID 2
     RECT-11 AT ROW 5.25 COL 6 WIDGET-ID 4
     SPACE(4.37) SKIP(3.12)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>"
         DEFAULT-BUTTON Btn_Create CANCEL-BUTTON Btn_Cancel WIDGET-ID 100.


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


&Scoped-define SELF-NAME Btn_Create
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Create Dialog-Frame
ON CHOOSE OF Btn_Create IN FRAME Dialog-Frame /* Create */
DO:
       DO ON ERROR UNDO, THROW:
    
    DEFINE VARIABLE oInput  AS JsonObject NO-UNDO.
    DEFINE VARIABLE iAccNum AS INTEGER    NO-UNDO.
    DEFINE VARIABLE lValid  AS LOGICAL    NO-UNDO.
    
    RUN ValidateAccountFields(OUTPUT lValid).
    
    IF NOT lValid THEN DO:
        RETURN NO-APPLY.
    END.
  
    RUN BuildAccountJSON(OUTPUT oInput).
    
    RUN addAcc(INPUT oInput, OUTPUT iAccNum).
    
    IF iAccNum > 0 THEN DO:
        MESSAGE "Account created successfully!" SKIP
            "Account Number: " iAccNum
            VIEW-AS ALERT-BOX INFO BUTTONS OK.
        
        /* Close window on success */
       // APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
    END.
    ELSE DO:
        MESSAGE "Account creation failed. No account number returned." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        RETURN NO-APPLY.
    END.
    
    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error while creating account:" SKIP
            e:GetMessage(1)
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        RETURN NO-APPLY.
    END CATCH.
    
    FINALLY:
        IF VALID-OBJECT(oInput) THEN DELETE OBJECT oInput NO-ERROR.
    END FINALLY.
    
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_Save
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Save Dialog-Frame
ON CHOOSE OF Btn_Save IN FRAME Dialog-Frame /* Save */
DO:
        DEFINE VARIABLE oInput   AS JsonObject NO-UNDO.
        DEFINE VARIABLE lUpdated AS LOGICAL    NO-UNDO.
        DEFINE VARIABLE lcInput  AS CHARACTER  NO-UNDO. 
   
        DO ON ERROR UNDO, THROW:
//These 4 fields are common in both Acctype

            oInput = NEW JsonObject().
            oInput:Add("AcctNum", INTEGER(iAcctNum)).
            oInput:Add("CustId",  INTEGER(FILL-IN-AddAccCustId:SCREEN-VALUE)).
            oInput:Add("AccountType", COMBO-BOX-AccType:SCREEN-VALUE).

            IF FILL-IN-AddAccIfsc:SCREEN-VALUE <> "" THEN
                oInput:Add("BranchCode", FILL-IN-AddAccIfsc:SCREEN-VALUE).

            IF COMBO-BOX-AccType:SCREEN-VALUE = "Loan" THEN 
            DO:
                IF COMBO-BOX-LoanDuration:SCREEN-VALUE <> "" THEN
                    oInput:Add("LoanDuration", INTEGER(COMBO-BOX-LoanDuration:SCREEN-VALUE)).
                IF FILL-IN-LoanAmt:SCREEN-VALUE <> "" THEN
                    oInput:Add("LoanAmount", DECIMAL(FILL-IN-LoanAmt:SCREEN-VALUE)).
                IF FILL-IN-ROI:SCREEN-VALUE <> "" THEN
                    oInput:Add("RateOfInterest", DECIMAL(FILL-IN-ROI:SCREEN-VALUE)).
                    
            END.

            IF COMBO-BOX-AccType:SCREEN-VALUE = "Saving" THEN 
            DO:
                IF FILL-IN-AddTransfer:SCREEN-VALUE <> "" THEN
                    oInput:Add("TransferLimit", DECIMAL(FILL-IN-AddTransfer:SCREEN-VALUE)).
            END.
            oInput:Write(lcInput).
            MESSAGE lcInput VIEW-AS ALERT-BOX.
            /* Call server update */
            RUN updateAcc.p(INPUT oInput, OUTPUT lUpdated).

            IF lUpdated THEN
            DO:
                MESSAGE "Account updated successfully!" VIEW-AS ALERT-BOX INFO.
                APPLY "GO" TO FRAME Dialog-Frame.
                
                 END.
            ELSE
                MESSAGE "No changes applied to account." VIEW-AS ALERT-BOX INFO.

            CATCH e AS Progress.Lang.Error:
                MESSAGE "Error while updating account: " e:GetMessage(1)
                    VIEW-AS ALERT-BOX ERROR.
            END CATCH.
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-AccSubType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-AccSubType Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-AccSubType IN FRAME Dialog-Frame /* Acc Sub Type */
DO:
        DEFINE VARIABLE cSelectedSubType AS CHARACTER NO-UNDO.
    
        cSelectedSubType = SELF:SCREEN-VALUE.
    
        IF cSelectedSubType <> "" AND cSelectedSubType <> ? THEN 
        DO:
            MESSAGE "Selected: " + COMBO-BOX-AccType:SCREEN-VALUE + " - " + cSelectedSubType 
                VIEW-AS ALERT-BOX INFORMATION. 
        END.  
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-AccType
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-AccType Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-AccType IN FRAME Dialog-Frame /* Account Type */
DO:
        DEFINE VARIABLE cAccType  AS CHARACTER           NO-UNDO.
        DEFINE VARIABLE oSvc      AS AccountTypeServices NO-UNDO.
        DEFINE VARIABLE oResponse AS JsonObject          NO-UNDO.
        DEFINE VARIABLE oArr      AS JsonArray           NO-UNDO.
        DEFINE VARIABLE oObj      AS JsonObject          NO-UNDO.
        DEFINE VARIABLE i         AS INTEGER             NO-UNDO.
    
        cAccType = COMBO-BOX-AccType:SCREEN-VALUE.
    
        COMBO-BOX-AccSubType:LIST-ITEMS = "".
    
        IF cAccType <> "" AND cAccType <> ? THEN 
        DO:
            oSvc = NEW AccountTypeServices().
            oResponse = oSvc:getSubTypes(cAccType).
        
            IF oResponse:GetCharacter("status") = "success" THEN 
            DO:
                oArr = oResponse:GetJsonArray("SubTypes").
            
                DO i = 1 TO oArr:Length:
                    oObj = oArr:GetJsonObject(i).
                    COMBO-BOX-AccSubType:ADD-LAST(oObj:GetCharacter("SubType")).
                END.
            
                /* Default select first SubType if available */
                IF COMBO-BOX-AccSubType:NUM-ITEMS > 0 THEN
                    COMBO-BOX-AccSubType:SCREEN-VALUE = ENTRY(1, COMBO-BOX-AccSubType:LIST-ITEMS IN FRAME Dialog-Frame).
            END.
            ELSE 
            DO:
                MESSAGE "Failed to load Sub Types for " + cAccType VIEW-AS ALERT-BOX WARNING.
            END.

            DELETE OBJECT oSvc NO-ERROR.
        END.
    
      
        CASE cAccType:
            WHEN "Saving" THEN
                DO:
                    ENABLE FILL-IN-AddTransfer FILL-IN-AddAccIfsc WITH FRAME Dialog-Frame.
                    HIDE COMBO-BOX-LoanDuration NO-PAUSE.
                    HIDE FILL-IN-LoanAmt NO-PAUSE.
                    HIDE FILL-IN-ROI NO-PAUSE.
                END.
            WHEN "Loan" THEN
                DO:
                    ENABLE COMBO-BOX-LoanDuration FILL-IN-LoanAmt FILL-IN-ROI FILL-IN-AddAccIfsc WITH FRAME Dialog-Frame.
                    HIDE FILL-IN-AddTransfer NO-PAUSE.
           // HIDE FILL-IN-AddAccIfsc NO-PAUSE.
                END.
            OTHERWISE
            DO:

                HIDE FILL-IN-AddTransfer NO-PAUSE.
                HIDE FILL-IN-AddAccIfsc NO-PAUSE.
                HIDE COMBO-BOX-LoanDuration NO-PAUSE.
                HIDE FILL-IN-LoanAmt NO-PAUSE.
                HIDE FILL-IN-ROI NO-PAUSE.
            END.
        END CASE.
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
  
    RUN initAccountTypes.
   
    FILL-IN-AddAccCustId:SCREEN-VALUE IN FRAME {&FRAME-NAME}    = STRING(iCustID).
    FILL-IN-AddAccFirstName:SCREEN-VALUE IN FRAME {&FRAME-NAME} = cFirstName.
    FILL-IN-AddAccLastName:SCREEN-VALUE IN FRAME {&FRAME-NAME}  = cLastName.
  
    FILL-IN-AddAccCustId:SENSITIVE    = FALSE.
    FILL-IN-AddAccFirstName:SENSITIVE = FALSE.
    FILL-IN-AddAccLastName:SENSITIVE  = FALSE.
    CASE cMode:
        WHEN "ADD" THEN DO:
            FRAME Dialog-Frame:TITLE = "Add Account".
            ENABLE Btn_Create WITH FRAME Dialog-Frame.
            HIDE   Btn_Save   IN FRAME Dialog-Frame.
           
            HIDE FILL-IN-AddTransfer NO-PAUSE.
            HIDE FILL-IN-AddAccIfsc NO-PAUSE.
            HIDE COMBO-BOX-LoanDuration NO-PAUSE.
            HIDE FILL-IN-LoanAmt NO-PAUSE.
            HIDE FILL-IN-ROI NO-PAUSE.
        END.
        
        WHEN "UPDATE" THEN DO:
             FRAME Dialog-Frame:TITLE = "Update Account".
            ENABLE Btn_Save   WITH FRAME Dialog-Frame.
            HIDE   Btn_Create IN FRAME Dialog-Frame.
           
            RUN loadAccountForUpdate.
        END.
    END CASE.

    /* Wait for user action - dialog stays open until user clicks OK/Cancel */
    WAIT-FOR GO OF FRAME {&FRAME-NAME} OR
        WINDOW-CLOSE OF CURRENT-WINDOW.

END.

RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE addAcc Dialog-Frame 
PROCEDURE addAcc :
/*------------------------------------------------------------------------------
         Purpose:
         Notes:
        ------------------------------------------------------------------------------*/
    DEFINE INPUT PARAMETER oInput AS JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER iAccNum AS INTEGER NO-UNDO.
    DEFINE VARIABLE CCHECK  AS CHARACTER       NO-UNDO.
    DEFINE VARIABLE Ccheck1 AS LONGCHAR        NO-UNDO.
    DEFINE VARIABLE oSvc    AS AccountServices NO-UNDO.

    DO ON ERROR UNDO, THROW:

      
        IF oInput = ? THEN 
        DO:
            UNDO, THROW NEW Progress.Lang.AppError("Input JSON object cannot be empty.").
        END.

        IF NOT oInput:Has("CustId") OR
            NOT oInput:Has("AccountType") OR
            NOT oInput:Has("AccountSubType") OR
            NOT oInput:Has("BranchCode") THEN 
        DO:
            UNDO, THROW NEW Progress.Lang.AppError(
                "Missing required fields in JSON: CustId, AccountType, AccountTypeId, BranchCode."
                ).
        END.
    
        oInput:Write(Ccheck1, TRUE).
    
        oSvc = NEW AccountServices().
    
        iAccNum = oSvc:createAccount(oInput).

        CATCH e AS Progress.Lang.Error:
            MESSAGE "Error while creating account in procedure: " e:GetMessage(1)
                VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        END CATCH.
    END.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  DISPLAY FILL-IN-AddAccCustId FILL-IN-AddAccFirstName FILL-IN-AddAccLastName 
          COMBO-BOX-AccType COMBO-BOX-AccSubType FILL-IN-AddAccIfsc 
          FILL-IN-AddTransfer FILL-IN-ROI FILL-IN-LoanAmt COMBO-BOX-LoanDuration 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-10 RECT-11 FILL-IN-AddAccCustId FILL-IN-AddAccFirstName 
         FILL-IN-AddAccLastName COMBO-BOX-AccType COMBO-BOX-AccSubType 
         FILL-IN-AddAccIfsc FILL-IN-AddTransfer FILL-IN-ROI FILL-IN-LoanAmt 
         COMBO-BOX-LoanDuration Btn_Create Btn_Save Btn_Cancel 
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
    COMBO-BOX-AccType:LIST-ITEMS IN FRAME Dialog-Frame = "".
 
    oSvc = NEW AccountTypeServices().
    oResponse = oSvc:getAccountTypes().

    IF oResponse:GetCharacter("status") = "success" THEN 
    DO:
        oArr = oResponse:GetJsonArray("AccountTypes").

        DO i = 1 TO oArr:Length:
            oObj = oArr:GetJsonObject(i).
            COMBO-BOX-AccType:ADD-LAST(oObj:GetCharacter("Type")).
        END.
    END.
    ELSE 
    DO:
        MESSAGE "Failed to load Account Types" VIEW-AS ALERT-BOX ERROR.
    END.

    DELETE OBJECT oSvc NO-ERROR.
    

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE loadAccountForUpdate Dialog-Frame 
PROCEDURE loadAccountForUpdate :
DEFINE VARIABLE oSvc            AS AccountServices NO-UNDO.
    DEFINE VARIABLE lcResult        AS LONGCHAR        NO-UNDO.
    DEFINE VARIABLE oParser         AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oResult         AS JsonObject      NO-UNDO.
    DEFINE VARIABLE cAccountType    AS CHARACTER       NO-UNDO.
    DEFINE VARIABLE cAccountSubType AS CHARACTER       NO-UNDO.

    DO ON ERROR UNDO, LEAVE:

        oSvc = NEW AccountServices().
        lcResult = oSvc:getAccountDetails(iAcctNum).

        IF lcResult <> "" THEN DO:
            oParser = NEW ObjectModelParser().
            oResult = CAST(oParser:Parse(lcResult), JsonObject).
            DELETE OBJECT oParser. 
        END.

        IF VALID-OBJECT(oResult) THEN DO:
            IF oResult:GetCharacter("status") = "success" THEN DO:
                /* Extract account type and subtype */
                cAccountType = (IF oResult:Has("AccountType") THEN oResult:GetCharacter("AccountType") ELSE "").
                cAccountSubType = (IF oResult:Has("AccountSubType") THEN oResult:GetCharacter("AccountSubType") ELSE "").

                IF cAccountType <> "" THEN
                    COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = cAccountType.

                /* Trigger cascade to populate subtypes */
                APPLY "VALUE-CHANGED" TO COMBO-BOX-AccType IN FRAME Dialog-Frame.
                PROCESS EVENTS.

                /* Set subtype after list is populated */
                IF cAccountSubType <> "" THEN
                    COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame = cAccountSubType.

                CASE CAPS(cAccountType):
                    WHEN "SAVING" THEN DO:
                        IF oResult:Has("BranchCode") THEN
                            FILL-IN-AddAccIfsc:SCREEN-VALUE = oResult:GetCharacter("BranchCode").

                        IF oResult:Has("TransferLimit") THEN DO:
                            DEFINE VARIABLE dTransferLimit AS DECIMAL NO-UNDO.
                            dTransferLimit = oResult:GetDecimal("TransferLimit") NO-ERROR.
                            IF NOT ERROR-STATUS:ERROR THEN
                                FILL-IN-AddTransfer:SCREEN-VALUE = STRING(dTransferLimit).
                        END.

                        IF oResult:Has("Balance") THEN
                            MESSAGE "Current Balance: " + STRING(oResult:GetDecimal("Balance"))
                                VIEW-AS ALERT-BOX INFO.

                        RUN showSavingFields.
                    END.

                    WHEN "LOAN" THEN DO:
                        IF oResult:Has("BranchCode") THEN
                            FILL-IN-AddAccIfsc:SCREEN-VALUE = oResult:GetCharacter("BranchCode").

                        IF oResult:Has("RateOfInterest") THEN DO:
                            DEFINE VARIABLE dROI AS DECIMAL NO-UNDO.
                            dROI = oResult:GetDecimal("RateOfInterest") NO-ERROR.
                            IF NOT ERROR-STATUS:ERROR THEN
                                FILL-IN-ROI:SCREEN-VALUE = STRING(dROI).
                        END.

                        IF oResult:Has("PrincipalAmt") THEN DO:
                            DEFINE VARIABLE dLoanAmt AS DECIMAL NO-UNDO.
                            dLoanAmt = oResult:GetDecimal("PrincipalAmt") NO-ERROR.
                            IF NOT ERROR-STATUS:ERROR THEN
                                FILL-IN-LoanAmt:SCREEN-VALUE = STRING(dLoanAmt).
                        END.

                        IF oResult:Has("LoanDuration") THEN DO:
                            DEFINE VARIABLE iLoanDur AS INTEGER NO-UNDO.
                            iLoanDur = oResult:GetInteger("LoanDuration") NO-ERROR.
                            IF NOT ERROR-STATUS:ERROR THEN
                                COMBO-BOX-LoanDuration:SCREEN-VALUE = STRING(iLoanDur).
                        END.

                        RUN showLoanFields.
                    END.
                END CASE.

                /* Disable non-editable fields after loading */
                RUN disableNonEditableFields.
            END.
            ELSE DO:
                MESSAGE (IF oResult:Has("message") THEN oResult:GetCharacter("message")
                    ELSE "Error loading account data")
                    VIEW-AS ALERT-BOX ERROR.
                APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
            END.
        END.
        ELSE DO:
            MESSAGE "Error parsing account data response"
                VIEW-AS ALERT-BOX ERROR.
            APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
        END.

    END. /* DO ON ERROR */

    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error loading account: " + e:GetMessage(1)
            VIEW-AS ALERT-BOX ERROR.
        APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
    END CATCH.

    FINALLY:
        DELETE OBJECT oSvc NO-ERROR.
        DELETE OBJECT oResult NO-ERROR.
    END FINALLY.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE updateAcc Dialog-Frame 
PROCEDURE updateAcc :
DEFINE INPUT  PARAMETER oInput   AS JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER lUpdated AS LOGICAL    NO-UNDO.

    DEFINE VARIABLE oServer AS AccountServices NO-UNDO. 

    DO ON ERROR UNDO, THROW:
        
        oServer = NEW AccountServices().

        lUpdated = oServer:updateAccount(oInput).

        DELETE OBJECT oServer.
    END.

END PROCEDURE.



PROCEDURE showSavingFields :
   
    DO WITH FRAME Dialog-Frame:
        /* Show saving-specific fields */
        FILL-IN-AddAccIfsc:VISIBLE = TRUE.
        FILL-IN-AddTransfer:VISIBLE = TRUE.
        
        /* Enable editable fields */
        ENABLE FILL-IN-AddAccIfsc.
        ENABLE FILL-IN-AddTransfer.
        
        /* Hide loan-specific fields */
        COMBO-BOX-LoanDuration:VISIBLE = FALSE.
        FILL-IN-LoanAmt:VISIBLE = FALSE.
        FILL-IN-ROI:VISIBLE = FALSE.
        
        DISABLE COMBO-BOX-LoanDuration.
        DISABLE FILL-IN-LoanAmt.
        DISABLE FILL-IN-ROI.
    END.
END PROCEDURE.


PROCEDURE showLoanFields :
    /*------------------------------------------------------------------------------
     Purpose: Show and enable fields for Loan accounts in UPDATE mode
     Notes:
    ------------------------------------------------------------------------------*/
    DO WITH FRAME Dialog-Frame:
        /* Show loan-specific fields */
        FILL-IN-AddAccIfsc:VISIBLE = TRUE.
        FILL-IN-ROI:VISIBLE = TRUE.
        FILL-IN-LoanAmt:VISIBLE = TRUE.
        COMBO-BOX-LoanDuration:VISIBLE = TRUE.
        
        /* Enable editable fields */
        ENABLE FILL-IN-AddAccIfsc.
        ENABLE FILL-IN-ROI.
        ENABLE FILL-IN-LoanAmt.
        ENABLE COMBO-BOX-LoanDuration.
        
        /* Hide saving-specific fields */
        FILL-IN-AddTransfer:VISIBLE = FALSE.
        DISABLE FILL-IN-AddTransfer.
    END.
END PROCEDURE.


PROCEDURE disableNonEditableFields :
    /*------------------------------------------------------------------------------
     Purpose: Disable fields that should not be editable in UPDATE mode
     Notes:
    ------------------------------------------------------------------------------*/
  
    COMBO-BOX-AccType:SENSITIVE IN FRAME Dialog-FRAME= FALSE.
    COMBO-BOX-AccSubType:SENSITIVE = FALSE.
    
    
END PROCEDURE.

PROCEDURE ValidateAccountFields:
    DEFINE OUTPUT PARAMETER plValid AS LOGICAL NO-UNDO.
    
    plValid = FALSE.
   
    IF FILL-IN-AddAccCustId:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       FILL-IN-AddAccCustId:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Customer ID is required." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-AddAccCustId IN FRAME Dialog-Frame.
        RETURN.
    END.
    
    /* Validate Customer ID is numeric */
    INTEGER(FILL-IN-AddAccCustId:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "Customer ID must be a valid number." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-AddAccCustId IN FRAME Dialog-Frame.
        RETURN.
    END.
    
    IF COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Account Type is required." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO COMBO-BOX-AccType IN FRAME Dialog-Frame.
        RETURN.
    END.
  
    IF COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = "SAVING" THEN DO:
        RUN ValidateSavingAccount(OUTPUT plValid).
        IF NOT plValid THEN RETURN.
    END.
  
    IF COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = "LOAN" THEN DO:
        RUN ValidateLoanAccount(OUTPUT plValid).
        IF NOT plValid THEN RETURN.
    END.
    
    /* All validations passed */
    plValid = TRUE.
    
END PROCEDURE.


/* ----------------------------------------------------------------------
   Procedure: ValidateSavingAccount
   Purpose:   Validates Saving Account specific fields
   Parameters: OUTPUT plValid - TRUE if all validations pass
---------------------------------------------------------------------- */
PROCEDURE ValidateSavingAccount:
    DEFINE OUTPUT PARAMETER plValid AS LOGICAL NO-UNDO.
    
    plValid = FALSE.
    
    IF FILL-IN-AddAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       FILL-IN-AddAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "IFSC/Branch Code is mandatory for Saving Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-AddAccIfsc IN FRAME Dialog-Frame.
        RETURN.
    END.
   
    IF COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Account SubType is required for Saving Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO COMBO-BOX-AccSubType IN FRAME Dialog-Frame.
        RETURN.
    END.
    
    IF FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame <> "" AND
       FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame <> ? THEN DO:
        INTEGER(FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN DO:
            MESSAGE "Transfer Limit must be a valid number." 
                VIEW-AS ALERT-BOX ERROR BUTTONS OK.
            APPLY "ENTRY" TO FILL-IN-AddTransfer IN FRAME Dialog-Frame.
            RETURN.
        END.
        
        IF INTEGER(FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame) < 0 THEN DO:
            MESSAGE "Transfer Limit cannot be negative." 
                VIEW-AS ALERT-BOX ERROR BUTTONS OK.
            APPLY "ENTRY" TO FILL-IN-AddTransfer IN FRAME Dialog-Frame.
            RETURN.
        END.
    END.
    
    plValid = TRUE.
    
END PROCEDURE.


/* ----------------------------------------------------------------------
   Procedure: ValidateLoanAccount
   Purpose:   Validates Loan Account specific fields
   Parameters: OUTPUT plValid - TRUE if all validations pass
---------------------------------------------------------------------- */
PROCEDURE ValidateLoanAccount:
    DEFINE OUTPUT PARAMETER plValid AS LOGICAL NO-UNDO.
    DEFINE VARIABLE dAmount AS DECIMAL NO-UNDO.
    DEFINE VARIABLE dROI    AS DECIMAL NO-UNDO.
    
    plValid = FALSE.
 
    IF FILL-IN-AddAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       FILL-IN-AddAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "IFSC/Branch Code is mandatory for Loan Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-AddAccIfsc IN FRAME Dialog-Frame.
        RETURN.
    END.
    
    IF COMBO-BOX-LoanDuration:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       COMBO-BOX-LoanDuration:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Loan Duration is required for Loan Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO COMBO-BOX-LoanDuration IN FRAME Dialog-Frame.
        RETURN.
    END.
   
    IF FILL-IN-LoanAmt:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       FILL-IN-LoanAmt:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Total Loan Amount is required for Loan Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-LoanAmt IN FRAME Dialog-Frame.
        RETURN.
    END.
  
    dAmount = DECIMAL(FILL-IN-LoanAmt:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "Total Loan Amount must be a valid decimal number." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-LoanAmt IN FRAME Dialog-Frame.
        RETURN.
    END.

    IF dAmount <= 0 THEN DO:
        MESSAGE "Total Loan Amount must be greater than zero." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-LoanAmt IN FRAME Dialog-Frame.
        RETURN.
    END.
 
    IF FILL-IN-ROI:SCREEN-VALUE IN FRAME Dialog-Frame = "" OR
       FILL-IN-ROI:SCREEN-VALUE IN FRAME Dialog-Frame = ? THEN DO:
        MESSAGE "Rate of Interest is required for Loan Account." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-ROI IN FRAME Dialog-Frame.
        RETURN.
    END.
   
    dROI = DECIMAL(FILL-IN-ROI:SCREEN-VALUE IN FRAME Dialog-Frame) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN DO:
        MESSAGE "Rate of Interest must be a valid decimal number." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-ROI IN FRAME Dialog-Frame.
        RETURN.
    END.

    IF dROI <= 0 THEN DO:
        MESSAGE "Rate of Interest must be greater than zero." 
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-ROI IN FRAME Dialog-Frame.
        RETURN.
    END.

    IF dROI > 50 THEN DO:
        MESSAGE "Rate of Interest seems unusually high." SKIP
                "Maximum allowed: 50%" SKIP(1)
                "Please verify the rate."
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        APPLY "ENTRY" TO FILL-IN-ROI IN FRAME Dialog-Frame.
        RETURN.
    END.
    
    plValid = TRUE.
    
END PROCEDURE.


/* ----------------------------------------------------------------------
   Procedure: BuildAccountJSON
   Purpose:   Builds JSON object from form fields
   Parameters: OUTPUT poInput - JsonObject with account data
---------------------------------------------------------------------- */
PROCEDURE BuildAccountJSON:
    DEFINE OUTPUT PARAMETER poInput AS JsonObject NO-UNDO.
    
    poInput = NEW JsonObject().
    
    /* Add common fields */
    poInput:Add("CustId", INTEGER(FILL-IN-AddAccCustId:SCREEN-VALUE IN FRAME Dialog-Frame)).
    poInput:Add("AccountType", COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame).
    poInput:Add("BranchCode", FILL-IN-AddAccIfsc:SCREEN-VALUE IN FRAME Dialog-Frame).
    
    /* Add Account SubType if available */
    IF COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame <> "" AND
       COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame <> ? THEN
        poInput:Add("AccountSubType", COMBO-BOX-AccSubType:SCREEN-VALUE IN FRAME Dialog-Frame).
    
    /* Add Loan-specific fields */
    IF COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = "LOAN" THEN DO:
        poInput:Add("LoanDuration", INTEGER(COMBO-BOX-LoanDuration:SCREEN-VALUE IN FRAME Dialog-Frame)).
        poInput:Add("LoanAmount", DECIMAL(FILL-IN-LoanAmt:SCREEN-VALUE IN FRAME Dialog-Frame)).
        poInput:Add("RateOfInterest", DECIMAL(FILL-IN-ROI:SCREEN-VALUE IN FRAME Dialog-Frame)).
    END.
    
    /* Add Savings-specific field */
    IF COMBO-BOX-AccType:SCREEN-VALUE IN FRAME Dialog-Frame = "SAVING" THEN DO:
        IF FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame <> "" AND
           FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame <> ? THEN
            poInput:Add("TransferLimit", INTEGER(FILL-IN-AddTransfer:SCREEN-VALUE IN FRAME Dialog-Frame)).
        ELSE
            poInput:Add("TransferLimit", 0).
    END.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

