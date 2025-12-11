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

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER piAcctNum AS INTEGER NO-UNDO.
DEFINE INPUT PARAMETER poReportService AS ReportServices NO-UNDO.
DEFINE OUTPUT PARAMETER plSuccess AS LOGICAL NO-UNDO.


/* Local Variable Definitions ---                                       */
DEFINE VARIABLE cMessage AS CHARACTER NO-UNDO.

/* Temp-Table for Report Data */
DEFINE TEMP-TABLE ttReportData NO-UNDO
        FIELD TxnID             AS INT64
        FIELD AcctNum           AS INTEGER
        FIELD TxnDate           AS DATE
        FIELD TxnType           AS CHARACTER
        FIELD TxnMode AS CHARACTER
        FIELD TxnDetail AS CHARACTER
        FIELD Amount            AS DECIMAL
        FIELD Balance           AS DECIMAL
        INDEX idx1 TxnDate DESCENDING
        INDEX idx2 TxnID.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-2 FILL-IN-StartDate FILL-IN-EndDate ~
COMBO-BOX-TxnType RADIO-SET-1 Btn_Generate Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-StartDate FILL-IN-EndDate ~
COMBO-BOX-TxnType RADIO-SET-1 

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

DEFINE BUTTON Btn_Generate AUTO-GO 
     LABEL "Generate" 
     SIZE 16 BY 1.13
     BGCOLOR 8 .

DEFINE VARIABLE COMBO-BOX-TxnType AS CHARACTER FORMAT "X(256)":U 
     LABEL "Txn Type" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEM-PAIRS "All Transactions","All",
                     "Deposits Only","Deposit",
                     "Withdrawals Only","Withdraw"
     DROP-DOWN-LIST
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-EndDate AS DATE FORMAT "99/99/99":U 
     LABEL "End Date" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-StartDate AS DATE FORMAT "99/99/99":U 
     LABEL "Start Date" 
     VIEW-AS FILL-IN 
     SIZE 21 BY 1 NO-UNDO.

DEFINE VARIABLE RADIO-SET-1 AS INTEGER 
     VIEW-AS RADIO-SET HORIZONTAL
     RADIO-BUTTONS 
          "Text Report", 1,
"HTML Report", 2
     SIZE 37 BY 1.25 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 48 BY 8.25.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-StartDate AT ROW 2.75 COL 16 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-EndDate AT ROW 4.5 COL 16 COLON-ALIGNED WIDGET-ID 8
     COMBO-BOX-TxnType AT ROW 6.5 COL 16 COLON-ALIGNED WIDGET-ID 12
     RADIO-SET-1 AT ROW 8.75 COL 8 NO-LABEL WIDGET-ID 18
     Btn_Generate AT ROW 11.25 COL 5
     Btn_Cancel AT ROW 11.25 COL 31
     "Report Format:" VIEW-AS TEXT
          SIZE 14 BY 1 AT ROW 7.75 COL 8 WIDGET-ID 22
     "Generate Report" VIEW-AS TEXT
          SIZE 28 BY 1 AT ROW 1 COL 15 WIDGET-ID 4
          FONT 8
     RECT-2 AT ROW 2 COL 3 WIDGET-ID 2
     SPACE(2.62) SKIP(3.12)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "<insert dialog title>"
         DEFAULT-BUTTON Btn_Generate CANCEL-BUTTON Btn_Cancel WIDGET-ID 100.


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


&Scoped-define SELF-NAME Btn_Generate
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_Generate Dialog-Frame
ON CHOOSE OF Btn_Generate IN FRAME Dialog-Frame /* Generate */
DO:
  RUN GenerateReport.  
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
   RUN InitializeDialog.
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
  DISPLAY FILL-IN-StartDate FILL-IN-EndDate COMBO-BOX-TxnType RADIO-SET-1 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-2 FILL-IN-StartDate FILL-IN-EndDate COMBO-BOX-TxnType RADIO-SET-1 
         Btn_Generate Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GenerateReport Dialog-Frame 
PROCEDURE GenerateReport :
/*------------------------------------------------------------------------------
 Purpose: Generate report based on radio button selection (Text or HTML)
 Notes: Radio-Set-1: 1=Text Report, 2=HTML Report
------------------------------------------------------------------------------*/
    DEFINE VARIABLE dStartDate AS DATE NO-UNDO.
    DEFINE VARIABLE dEndDate AS DATE NO-UNDO.
    DEFINE VARIABLE cTxnType AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cTxnMode AS CHARACTER NO-UNDO.
    DEFINE VARIABLE lResult AS LOGICAL NO-UNDO.
    DEFINE VARIABLE cFileName AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cFilePath AS CHARACTER NO-UNDO.
    DEFINE VARIABLE iTotalRecords AS INTEGER NO-UNDO INITIAL 0.
    DEFINE VARIABLE deTotalAmount AS DECIMAL NO-UNDO INITIAL 0.
    DEFINE VARIABLE iReportFormat AS INTEGER NO-UNDO.
    DEFINE VARIABLE lcHTMLContent AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE cMessage AS CHARACTER NO-UNDO.
    DEFINE BUFFER bttReport FOR ttReportData.
    
   DO ON ERROR UNDO, LEAVE:
    
    ASSIGN
        dStartDate = DATE(FILL-IN-StartDate:SCREEN-VALUE IN FRAME Dialog-FRAME) 
        dEndDate = DATE(FILL-IN-EndDate:SCREEN-VALUE IN FRAME Dialog-FRAME) 
        cTxnType = COMBO-BOX-TxnType:SCREEN-VALUE IN FRAME Dialog-FRAME
        iReportFormat = INTEGER(RADIO-SET-1:SCREEN-VALUE IN FRAME Dialog-FRAME).
    
    /* Validate dates */
    IF ERROR-STATUS:ERROR OR dStartDate = ? THEN DO:
        MESSAGE "Please enter a valid start date." 
            VIEW-AS ALERT-BOX WARNING.
        APPLY "ENTRY" TO FILL-IN-StartDate IN FRAME Dialog-FRAME.
        RETURN.
    END.
    
    IF ERROR-STATUS:ERROR OR dEndDate = ? THEN DO:
        MESSAGE "Please enter a valid end date." 
            VIEW-AS ALERT-BOX WARNING.
        APPLY "ENTRY" TO FILL-IN-EndDate IN FRAME Dialog-FRAME.
        RETURN.
    END.
    
    IF dStartDate > dEndDate THEN DO:
        MESSAGE "Start date cannot be after end date." 
            VIEW-AS ALERT-BOX WARNING.
        APPLY "ENTRY" TO FILL-IN-StartDate IN FRAME Dialog-FRAME.
        RETURN.
    END.
    
    EMPTY TEMP-TABLE ttReportData.
    
    /* Call backend service to generate report data */
    lResult = poReportService:GenerateReport(
        INPUT piAcctNum,
        INPUT dStartDate,
        INPUT dEndDate,
        INPUT cTxnType,
        OUTPUT TABLE ttReportData,
        OUTPUT cMessage
    ).
    
    IF NOT lResult THEN DO:
        MESSAGE cMessage VIEW-AS ALERT-BOX ERROR.
        plSuccess = FALSE.
        RETURN.
    END.
    
    FIND FIRST ttReportData NO-LOCK NO-ERROR.
    IF NOT AVAILABLE ttReportData THEN DO:
        MESSAGE "No transactions found for the specified criteria." 
            VIEW-AS ALERT-BOX INFORMATION.
        plSuccess = FALSE.
        RETURN.
    END.
    
    CASE iReportFormat:
        
        WHEN 1 THEN DO: 
            
            cFileName = "TransactionReport_Acct" + STRING(piAcctNum) + "_" + 
                        STRING(YEAR(TODAY),"9999") + 
                        STRING(MONTH(TODAY),"99") + 
                        STRING(DAY(TODAY),"99") + "_" +
                        REPLACE(STRING(TIME,"HH:MM:SS"),":","") + ".txt".
           
            SYSTEM-DIALOG GET-FILE cFilePath
                TITLE "Save Transaction Report As"
                FILTERS "Text Files (*.txt)" "*.txt"
                INITIAL-FILTER 1
                DEFAULT-EXTENSION ".txt"
                SAVE-AS
                USE-FILENAME
                UPDATE lResult.
            
            IF NOT lResult THEN DO:
                MESSAGE "Report generation cancelled." VIEW-AS ALERT-BOX INFORMATION.
                RETURN.
            END.
            
            /* Export to text file */
            OUTPUT TO VALUE(cFilePath).
            
            PUT UNFORMATTED 
                "========================================" SKIP
                "     TRANSACTION REPORT" SKIP
                "========================================" SKIP
                SKIP
                "Account Number: " STRING(piAcctNum) SKIP
                "Report Date: " STRING(TODAY,"99/99/9999") SKIP
                "Period: " STRING(dStartDate,"99/99/9999") " to " STRING(dEndDate,"99/99/9999") SKIP
                "Transaction Type: " cTxnType SKIP
                SKIP
                "========================================" SKIP
                SKIP.
            
            /* Column Headers */
            PUT UNFORMATTED
                STRING("Transaction ID","X(15)") " " 
                STRING("Date","X(12)") " " 
                STRING("Type","X(12)") " " 
                STRING("Amount","X(18)") " " 
                STRING("Balance","X(18)") SKIP
                FILL("-",75) SKIP.

            /* Transaction Details */
            FOR EACH bttReport NO-LOCK BY bttReport.TxnDate DESCENDING:
                PUT UNFORMATTED
                    STRING(bttReport.TxnID,">>>>>>>>>>>>999") " "
                    STRING(bttReport.TxnDate,"99/99/9999") " "
                    STRING(bttReport.TxnType,"X(12)") " "
                    STRING(bttReport.Amount,">,>>>,>>9.99") " "
                    STRING(bttReport.Balance,">,>>>,>>9.99") SKIP.
                
                iTotalRecords = iTotalRecords + 1.
                deTotalAmount = deTotalAmount + bttReport.Amount.
            END.
            
            /* Summary */
            PUT UNFORMATTED
                SKIP
                FILL("-",75) SKIP
                "Total Transactions: " STRING(iTotalRecords) SKIP
                "Total Amount: " STRING(deTotalAmount,">,>>>,>>9.99") SKIP
                SKIP
                "========================================" SKIP
                "End of Report" SKIP
                "========================================" SKIP.
            
            OUTPUT CLOSE.
            
            /* Success message */
            MESSAGE "Text report generated successfully!" SKIP
                    "File saved to:" SKIP
                    cFilePath SKIP(1)
                    "Total Records: " STRING(iTotalRecords)
                VIEW-AS ALERT-BOX INFORMATION.
            
            plSuccess = TRUE.
            
            /* Close dialog after success */
            APPLY "END-ERROR" TO FRAME Dialog-Frame.
            
        END. /* Text Report */
        
        WHEN 2 THEN DO: /* HTML Report */
            
            /* Generate filename with timestamp */
            cFileName = "TransactionReport_Acct" + STRING(piAcctNum) + "_" + 
                        STRING(YEAR(TODAY),"9999") + 
                        STRING(MONTH(TODAY),"99") + 
                        STRING(DAY(TODAY),"99") + "_" +
                        REPLACE(STRING(TIME,"HH:MM:SS"),":","") + ".html".
            
            /* Use system dialog to save file */
            SYSTEM-DIALOG GET-FILE cFilePath
                TITLE "Save HTML Report As"
                FILTERS "HTML Files (*.html)" "*.html"
                INITIAL-FILTER 1
                DEFAULT-EXTENSION ".html"
                SAVE-AS
                USE-FILENAME
                UPDATE lResult.
            
            IF NOT lResult THEN DO:
                MESSAGE "Report generation cancelled." VIEW-AS ALERT-BOX INFORMATION.
                RETURN.
            END.
            
            /* Call backend to generate HTML content */
            lcHTMLContent = poReportService:GenerateHTMLReport(
                INPUT piAcctNum,
                INPUT dStartDate,
                INPUT dEndDate,
                INPUT cTxnType,
                INPUT cTxnMode,
                INPUT TABLE ttReportData
            ).
            
            /* Save HTML content to file */
            COPY-LOB FROM lcHTMLContent TO FILE cFilePath NO-ERROR.
            
            IF ERROR-STATUS:ERROR THEN DO:
                MESSAGE "Error saving HTML file: " ERROR-STATUS:GET-MESSAGE(1)
                    VIEW-AS ALERT-BOX ERROR.
                plSuccess = FALSE.
                RETURN.
            END.
            
            /* Count records for message */
            FOR EACH bttReport NO-LOCK:
                iTotalRecords = iTotalRecords + 1.
            END.
            
            /* Success message */
            MESSAGE "HTML report generated successfully!" SKIP
                    "File saved to:" SKIP
                    cFilePath SKIP(1)
                    "Total Records: " STRING(iTotalRecords)
                VIEW-AS ALERT-BOX INFORMATION.
            
            plSuccess = TRUE.
            
            /* Close dialog after success */
            APPLY "END-ERROR" TO FRAME Dialog-Frame.
            
        END. /* HTML Report */
        
        OTHERWISE DO:
            MESSAGE "Invalid report format selected." 
                VIEW-AS ALERT-BOX WARNING.
            plSuccess = FALSE.
        END.
        
    END CASE.
    
END. /* DO ON ERROR */

CATCH eError AS Progress.Lang.Error:
    MESSAGE "Error generating report:" SKIP
            eError:GetMessage(1)
        VIEW-AS ALERT-BOX ERROR.
    plSuccess = FALSE.
    OUTPUT CLOSE.
END CATCH.

    
/*    CATCH eError AS Progress.Lang.Error:       */
/*        MESSAGE "Error generating report:" SKIP*/
/*                eError:GetMessage(1)           */
/*            VIEW-AS ALERT-BOX ERROR.           */
/*        plSuccess = FALSE.                     */
/*        OUTPUT CLOSE.                          */
/*    END CATCH.                                 */
    
END PROCEDURE.
PROCEDURE InitializeDialog :
/*------------------------------------------------------------------------------
  Purpose: Initialize dialog with default values
------------------------------------------------------------------------------*/
    
    /* Set default date range to current month */
    ASSIGN
        FILL-IN-StartDate:SCREEN-VALUE IN FRAME Dialog-FRAME = 
            STRING(DATE(MONTH(TODAY), 1, YEAR(TODAY)), "99/99/9999")
        FILL-IN-EndDate:SCREEN-VALUE IN FRAME Dialog-FRAME = 
            STRING(TODAY, "99/99/9999")
        COMBO-BOX-TxnType:SCREEN-VALUE IN FRAME Dialog-FRAME = "All".
    
    plSuccess = FALSE.
    
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

