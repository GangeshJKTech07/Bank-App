&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS C-Win 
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
/*          This .W file was created with the Progress AppBuilder.      */
/*----------------------------------------------------------------------*/

USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
USING AccountServices.*.

CREATE WIDGET-POOL.

/* ***************************  Definitions  ************************** */
DEFINE TEMP-TABLE ttCustDetails NO-UNDO
    FIELD CustID        AS INTEGER
    FIELD FirstName     AS CHARACTER
    FIELD LastName      AS CHARACTER
    FIELD Address1      AS CHARACTER
    FIELD Address2      AS CHARACTER
    FIELD EmailID       AS CHARACTER
    FIELD Phone         AS INTEGER
    FIELD MaritalStatus AS CHARACTER
    FIELD ZIPCode       AS CHARACTER
    FIELD City          AS CHARACTER
    FIELD State         AS CHARACTER
    FIELD Country       AS CHARACTER.
    
/* Temp-table for Browse */
DEFINE TEMP-TABLE ttAccounts NO-UNDO
    FIELD SelectRow     AS LOGICAL   INITIAL FALSE FORMAT "yes/no"  
    FIELD AccNum        AS INTEGER
    FIELD AccType       AS CHARACTER
    FIELD BranchCode    AS CHARACTER
    FIELD BalanceAmount AS DECIMAL
    FIELD AccSubType    AS CHARACTER.
    
    
/* Parameters Definitions ---                                           */

/* Local Variable Definitions ---                                       */
DEFINE VARIABLE oCust          AS CustServices      NO-UNDO.
DEFINE VARIABLE lcResp         AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oParser        AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE oResult        AS JsonObject        NO-UNDO.
DEFINE VARIABLE CustId         AS INTEGER           NO-UNDO.
DEFINE VARIABLE oCustSvc       AS CustServices      NO-UNDO.
DEFINE VARIABLE iCustID        AS INTEGER           NO-UNDO.
DEFINE VARIABLE cFirstName     AS CHARACTER         NO-UNDO.
DEFINE VARIABLE cLastName      AS CHARACTER         NO-UNDO.
DEFINE VARIABLE cMode          AS CHARACTER         NO-UNDO.
DEFINE VARIABLE lcCustomerJson AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oJson          AS JsonObject        NO-UNDO.

IF NOT VALID-OBJECT(oCustSvc) THEN
    oCustSvc = NEW CustServices().

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Window
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME DEFAULT-FRAME
&Scoped-define BROWSE-NAME AccDetails

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ttAccounts

/* Definitions for BROWSE AccDetails                                    */
&Scoped-define FIELDS-IN-QUERY-AccDetails ttAccounts.SelectRow ttAccounts.AccNum ttAccounts.AccType   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AccDetails ttAccounts.SelectRow   
&Scoped-define ENABLED-TABLES-IN-QUERY-AccDetails ttAccounts
&Scoped-define FIRST-ENABLED-TABLE-IN-QUERY-AccDetails ttAccounts
&Scoped-define SELF-NAME AccDetails
&Scoped-define QUERY-STRING-AccDetails FOR EACH ttAccounts
&Scoped-define OPEN-QUERY-AccDetails OPEN QUERY {&SELF-NAME} FOR EACH ttAccounts.
&Scoped-define TABLES-IN-QUERY-AccDetails ttAccounts
&Scoped-define FIRST-TABLE-IN-QUERY-AccDetails ttAccounts


/* Definitions for FRAME FRAME-AccountInfo                              */

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-1 FILL-IN-CustId BUTTON-Search ~
BUTTON-AdvSearch 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-CustId 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define the widget handle for the window                              */
DEFINE VARIABLE C-Win AS WIDGET-HANDLE NO-UNDO.

/* Definitions of the field level widgets                               */
DEFINE BUTTON BUTTON-AdvSearch 
     LABEL "Adv Search" 
     SIZE 15 BY 1.13
     BGCOLOR 8 .

DEFINE BUTTON BUTTON-Search 
     LABEL "Search" 
     SIZE 15 BY 1.13
     BGCOLOR 8 .

DEFINE VARIABLE FILL-IN-CustId AS CHARACTER FORMAT "X(256)":U 
     LABEL "Customer Id" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-1
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 121 BY 1.75.

DEFINE BUTTON AccDetails_Btn 
     LABEL "Details" 
     SIZE 16 BY 1.13.

DEFINE BUTTON BUTTON-AddAcc 
     LABEL "Add Account" 
     SIZE 16 BY 1.13.

DEFINE BUTTON BUTTON-DeleteAcc 
     LABEL "Delete Account" 
     SIZE 16 BY 1.13.

DEFINE BUTTON BUTTON-UpdateAcc 
     LABEL "Update Account" 
     SIZE 16 BY 1.13.

DEFINE RECTANGLE RECT-3
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 18 BY 7.25.

DEFINE VARIABLE TOGGLE-DeselectAll AS LOGICAL INITIAL no 
     LABEL "Deselect All" 
     VIEW-AS TOGGLE-BOX
     SIZE 15 BY 1 NO-UNDO.

DEFINE VARIABLE TOGGLE-SelectAll AS LOGICAL INITIAL no 
     LABEL "Select All" 
     VIEW-AS TOGGLE-BOX
     SIZE 13.88 BY 1 NO-UNDO.

DEFINE BUTTON BUTTON-AddCust 
     LABEL "Add" 
     SIZE 14 BY 1.13.

DEFINE BUTTON BUTTON-DeleteCust 
     LABEL "Delete" 
     SIZE 13.75 BY 1.13.

DEFINE BUTTON BUTTON-UpdateCust 
     LABEL "Update" 
     SIZE 13.75 BY 1.13.

DEFINE VARIABLE COMBO-BOX-MaritalStatus AS CHARACTER FORMAT "X(256)":U 
     LABEL "Marital Status" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Single","Married","Divorced","Widowed" 
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-Address1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Address Line 1" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-Address2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Address Line 2" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-City AS CHARACTER FORMAT "X(256)":U 
     LABEL "City" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-Country AS CHARACTER FORMAT "X(256)":U 
     LABEL "Country" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-FirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "First Name" 
     VIEW-AS FILL-IN 
     SIZE 18 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-LastName AS CHARACTER FORMAT "X(256)":U 
     LABEL "LastName" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-PostalCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Postal Code" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-State AS CHARACTER FORMAT "X(256)":U 
     LABEL "State" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-2
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 16 BY 4.75.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AccDetails FOR 
      ttAccounts SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE AccDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AccDetails C-Win _FREEFORM
  QUERY AccDetails DISPLAY
      ttAccounts.SelectRow COLUMN-LABEL "Select Row" FORMAT "yes/no":U 
    WIDTH 12
    VIEW-AS TOGGLE-BOX 
    
    ttAccounts.AccNum LABEL "Account #":U FORMAT ">>>>>>>>9":U
    WIDTH 12
    ttAccounts.AccType LABEL "Account Type":U 
    WIDTH 25
  ENABLE
      ttAccounts.SelectRow
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS MULTIPLE SIZE 94 BY 9 ROW-HEIGHT-CHARS .75 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME DEFAULT-FRAME
     FILL-IN-CustId AT ROW 3 COL 15 COLON-ALIGNED WIDGET-ID 8
     BUTTON-Search AT ROW 3 COL 36 WIDGET-ID 10
     BUTTON-AdvSearch AT ROW 3 COL 58 WIDGET-ID 12
     "Customer Information" VIEW-AS TEXT
          SIZE 37 BY 1.25 AT ROW 1.25 COL 49 WIDGET-ID 18
          FONT 8
     RECT-1 AT ROW 2.75 COL 4 WIDGET-ID 6
    WITH 1 DOWN NO-BOX KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 1 ROW 1
         SIZE 124.88 BY 24.72 WIDGET-ID 100.

DEFINE FRAME FRAME-AccountInfo
     TOGGLE-SelectAll AT ROW 1.25 COL 3 WIDGET-ID 2
     TOGGLE-DeselectAll AT ROW 1.25 COL 18 WIDGET-ID 4
     AccDetails AT ROW 2.5 COL 3 WIDGET-ID 400
     BUTTON-AddAcc AT ROW 3.5 COL 103 WIDGET-ID 8
     BUTTON-DeleteAcc AT ROW 5.25 COL 103 WIDGET-ID 10
     BUTTON-UpdateAcc AT ROW 7 COL 103 WIDGET-ID 12
     AccDetails_Btn AT ROW 8.75 COL 103 WIDGET-ID 14
     RECT-3 AT ROW 3.25 COL 102 WIDGET-ID 6
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 4 ROW 12.5
         SIZE 121 BY 12.25
         TITLE "Account Info" WIDGET-ID 300.

DEFINE FRAME FRAME-CustDetails
     FILL-IN-FirstName AT ROW 1.25 COL 14 COLON-ALIGNED WIDGET-ID 20
     FILL-IN-LastName AT ROW 1.25 COL 48 COLON-ALIGNED WIDGET-ID 16
     COMBO-BOX-MaritalStatus AT ROW 1.25 COL 82 COLON-ALIGNED WIDGET-ID 22
     BUTTON-AddCust AT ROW 2 COL 104 WIDGET-ID 26
     FILL-IN-Address1 AT ROW 2.75 COL 14 COLON-ALIGNED WIDGET-ID 10
     FILL-IN-Address2 AT ROW 2.75 COL 48 COLON-ALIGNED WIDGET-ID 12
     BUTTON-UpdateCust AT ROW 3.5 COL 104 WIDGET-ID 28
     FILL-IN-City AT ROW 4.25 COL 14 COLON-ALIGNED WIDGET-ID 8
     FILL-IN-State AT ROW 4.25 COL 48 COLON-ALIGNED WIDGET-ID 6
     BUTTON-DeleteCust AT ROW 5 COL 104 WIDGET-ID 30
     FILL-IN-Country AT ROW 5.75 COL 14 COLON-ALIGNED WIDGET-ID 18
     FILL-IN-PostalCode AT ROW 5.75 COL 48 COLON-ALIGNED WIDGET-ID 14
     RECT-2 AT ROW 1.75 COL 103 WIDGET-ID 24
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COLUMN 4 ROW 5
         SIZE 121 BY 6.75
         TITLE "Customer Details" WIDGET-ID 200.


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Window
   Allow: Basic,Browse,DB-Fields,Window,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
IF SESSION:DISPLAY-TYPE = "GUI":U THEN
  CREATE WINDOW C-Win ASSIGN
         HIDDEN             = YES
         TITLE              = "<insert window title>"
         HEIGHT             = 24.72
         WIDTH              = 124.88
         MAX-HEIGHT         = 24.72
         MAX-WIDTH          = 143.88
         VIRTUAL-HEIGHT     = 24.72
         VIRTUAL-WIDTH      = 143.88
         RESIZE             = yes
         SCROLL-BARS        = no
         STATUS-AREA        = no
         BGCOLOR            = ?
         FGCOLOR            = ?
         KEEP-FRAME-Z-ORDER = yes
         THREE-D            = yes
         MESSAGE-AREA       = no
         SENSITIVE          = yes.
ELSE {&WINDOW-NAME} = CURRENT-WINDOW.
/* END WINDOW DEFINITION                                                */
&ANALYZE-RESUME



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR WINDOW C-Win
  VISIBLE,,RUN-PERSISTENT                                               */
/* REPARENT FRAME */
ASSIGN FRAME FRAME-AccountInfo:FRAME = FRAME DEFAULT-FRAME:HANDLE
       FRAME FRAME-CustDetails:FRAME = FRAME DEFAULT-FRAME:HANDLE.

/* SETTINGS FOR FRAME DEFAULT-FRAME
   FRAME-NAME                                                           */
/* SETTINGS FOR FRAME FRAME-AccountInfo
                                                                        */
/* BROWSE-TAB AccDetails TOGGLE-DeselectAll FRAME-AccountInfo */
/* SETTINGS FOR FRAME FRAME-CustDetails
                                                                        */
IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
THEN C-Win:HIDDEN = no.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AccDetails
/* Query rebuild information for BROWSE AccDetails
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH ttAccounts.
     _END_FREEFORM
     _Query            is NOT OPENED
*/  /* BROWSE AccDetails */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME C-Win
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON END-ERROR OF C-Win /* <insert window title> */
OR ENDKEY OF {&WINDOW-NAME} ANYWHERE 
    DO:
        /* This case occurs when the user presses the "Esc" key.
           In a persistently run window, just ignore this.  If we did not, the
           application would exit. */
        IF THIS-PROCEDURE:PERSISTENT THEN RETURN NO-APPLY.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL C-Win C-Win
ON WINDOW-CLOSE OF C-Win /* <insert window title> */
DO:
        /* This event will close the window and terminate the procedure.  */
        
        APPLY "CLOSE":U TO THIS-PROCEDURE.
        RETURN NO-APPLY.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AccDetails
&Scoped-define FRAME-NAME FRAME-AccountInfo
&Scoped-define SELF-NAME AccDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AccDetails C-Win
ON GO OF AccDetails IN FRAME FRAME-AccountInfo
DO:
  
 
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AccDetails C-Win
ON VALUE-CHANGED OF AccDetails IN FRAME FRAME-AccountInfo
DO:
    
 
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME AccDetails_Btn
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL AccDetails_Btn C-Win
ON CHOOSE OF AccDetails_Btn IN FRAME FRAME-AccountInfo /* Details */
DO:
        DEFINE VARIABLE iAcctNum  AS INTEGER           NO-UNDO.
        DEFINE VARIABLE lcDetails AS LONGCHAR          NO-UNDO.
        DEFINE VARIABLE cAcctType AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE cStatus   AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE oAcctSvc  AS AccountServices   NO-UNDO.
        DEFINE VARIABLE oParser   AS ObjectModelParser NO-UNDO.
        DEFINE VARIABLE oData     AS JsonObject        NO-UNDO.
        DEFINE VARIABLE cMsg      AS CHARACTER         NO-UNDO.

        DO ON ERROR UNDO, THROW:
          
            IF AccDetails:NUM-SELECTED-ROWS = 0 THEN 
            DO:
                MESSAGE "Please select an account first." VIEW-AS ALERT-BOX ERROR.
                RETURN.
            END.

            AccDetails:FETCH-SELECTED-ROW(1).
            FIND CURRENT ttAccounts NO-ERROR.
        
            IF NOT AVAILABLE ttAccounts THEN 
            DO:
                MESSAGE "No valid account selected." VIEW-AS ALERT-BOX ERROR.
                RETURN.
            END.

            iAcctNum = ttAccounts.AccNum.

            oAcctSvc = NEW AccountServices().
            lcDetails = oAcctSvc:getAccountDetails(iAcctNum).
            DELETE OBJECT oAcctSvc NO-ERROR.

            oParser = NEW ObjectModelParser().
            oData = CAST(oParser:Parse(lcDetails), JsonObject) NO-ERROR.
            DELETE OBJECT oParser NO-ERROR.

            IF NOT VALID-OBJECT(oData) THEN 
            DO:
                MESSAGE "Invalid JSON response - could not parse." VIEW-AS ALERT-BOX ERROR.
                RETURN.
            END.

            /* Extract account type */
            cAcctType = IF oData:Has("AccountType") 
                THEN oData:GetCharacter("AccountType") 
                ELSE "Unknown".

            CASE cAcctType:
                WHEN "Saving" THEN 
                RUN SavingAccDetails(INPUT lcDetails).
                WHEN "Loan" THEN 
                RUN LoanAccDetails(INPUT lcDetails).
                OTHERWISE
                MESSAGE "Unknown account type: " + cAcctType VIEW-AS ALERT-BOX INFO.
            END CASE.

        END. 

        CATCH e AS Progress.Lang.Error:
            MESSAGE "Error: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
        END CATCH.

        FINALLY:
            DELETE OBJECT oData NO-ERROR.
        END FINALLY.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME BUTTON-AddAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-AddAcc C-Win
ON CHOOSE OF BUTTON-AddAcc IN FRAME FRAME-AccountInfo /* Add Account */
DO:
   
    DEFINE VARIABLE iCustID        AS INTEGER           NO-UNDO.
    DEFINE VARIABLE lcCustomerJson AS LONGCHAR          NO-UNDO.
    DEFINE VARIABLE oJson          AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oDataObj       AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oParser        AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE cFirstName     AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cLastName      AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cMode          AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cStatus        AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE oAccounts      AS JsonArray         NO-UNDO.
    DEFINE VARIABLE oAcc           AS JsonObject        NO-UNDO.
    DEFINE VARIABLE i              AS INTEGER           NO-UNDO.

DO ON ERROR UNDO, THROW:

    IF FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME = "" OR
       FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME = ? THEN DO:
        MESSAGE "Please select a customer first!" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    iCustID = INTEGER(FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME).
    IF ERROR-STATUS:ERROR OR iCustID <= 0 THEN DO:
        MESSAGE "Invalid Customer ID: " + FILL-IN-CustID:SCREEN-VALUE
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    lcCustomerJson = oCustSvc:GetCustomer(iCustID).
    IF lcCustomerJson = "" OR lcCustomerJson = ? THEN DO:
        MESSAGE "No response from server for Customer ID " + STRING(iCustID)
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    oParser = NEW ObjectModelParser().
    oJson = CAST(oParser:Parse(lcCustomerJson), JsonObject) NO-ERROR.
    IF NOT VALID-OBJECT(oJson) THEN DO:
        MESSAGE "Invalid JSON received for Customer ID " + STRING(iCustID)
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    /* Extract data object */
    oDataObj = IF oJson:Has("data") THEN oJson:GetJsonObject("data") ELSE oJson.
    cStatus = IF oDataObj:Has("status") THEN oDataObj:GetCharacter("status") ELSE "".

    IF cStatus <> "success" THEN DO:
        MESSAGE IF oDataObj:Has("message") THEN oDataObj:GetCharacter("message") 
                ELSE "Failed to retrieve customer details."
                VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

// Extract Cust Name

    cFirstName = IF oDataObj:Has("FirstName") THEN oDataObj:GetCharacter("FirstName") ELSE "".
    cLastName  = IF oDataObj:Has("LastName")  THEN oDataObj:GetCharacter("LastName")  ELSE "".
    cMode      = "ADD".

    RUN AddAccount.w(INPUT iCustID, INPUT cFirstName, INPUT cLastName, 
                     INPUT cMode, INPUT 0).

    lcCustomerJson = oCustSvc:GetCustomer(iCustID).

    FOR EACH ttAccounts:
        DELETE ttAccounts.
    END.

    DELETE OBJECT oJson NO-ERROR.
    DELETE OBJECT oParser NO-ERROR.

    oParser = NEW ObjectModelParser().
    oJson = CAST(oParser:Parse(lcCustomerJson), JsonObject) NO-ERROR.
    IF NOT VALID-OBJECT(oJson) THEN RETURN.

    oDataObj = IF oJson:Has("data") THEN oJson:GetJsonObject("data") ELSE oJson.

    /* Populate temp-table with accounts */
    IF oDataObj:Has("Accounts") THEN DO:
        oAccounts = oDataObj:GetJsonArray("Accounts").
        IF VALID-OBJECT(oAccounts) AND oAccounts:LENGTH > 0 THEN DO:
            DO i = 1 TO oAccounts:LENGTH:
                oAcc = oAccounts:GetJsonObject(i).

                CREATE ttAccounts.
                ASSIGN
                    ttAccounts.SelectRow = FALSE
                    ttAccounts.AccNum   = IF oAcc:Has("AccNum") THEN oAcc:GetInteger("AccNum") ELSE 0
                    ttAccounts.AccType  = IF oAcc:Has("AccType") THEN oAcc:GetCharacter("AccType") ELSE "Unknown".
            END.

            /* Enable toggles */
            TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = TRUE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = TRUE.
        END.
    END.

    /* Refresh browse */
    IF QUERY AccDetails:IS-OPEN THEN CLOSE QUERY AccDetails.
    OPEN QUERY AccDetails FOR EACH ttAccounts.

END.
CATCH e AS Progress.Lang.Error:
    MESSAGE "Error adding account for Customer ID " + STRING(iCustID) + ": " + e:GetMessage(1)
        VIEW-AS ALERT-BOX ERROR.
END CATCH.
FINALLY:

    DELETE OBJECT oAcc NO-ERROR.
    DELETE OBJECT oAccounts NO-ERROR.
    IF VALID-OBJECT(oDataObj) AND oDataObj <> oJson THEN DELETE OBJECT oDataObj NO-ERROR.
    DELETE OBJECT oJson NO-ERROR.
    DELETE OBJECT oParser NO-ERROR.
END FINALLY.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-CustDetails
&Scoped-define SELF-NAME BUTTON-AddCust
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-AddCust C-Win
ON CHOOSE OF BUTTON-AddCust IN FRAME FRAME-CustDetails /* Add */
DO:
    DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO.
    DEFINE VARIABLE iNewCustID AS INTEGER NO-UNDO.
    
   
    RUN AddUpdate.w("ADD", 0, OUTPUT lSuccess).
    
    IF lSuccess THEN DO:
        
        MESSAGE "Customer added successfully!" VIEW-AS ALERT-BOX INFO.
    END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DEFAULT-FRAME
&Scoped-define SELF-NAME BUTTON-AdvSearch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-AdvSearch C-Win
ON CHOOSE OF BUTTON-AdvSearch IN FRAME DEFAULT-FRAME /* Adv Search */
DO:
        DEFINE VARIABLE iCustId AS INTEGER NO-UNDO.
        RUN AdvSearch.w(OUTPUT iCustId).  
        IF iCustId <> 0 THEN 
        DO:
            FILL-IN-CustId:SCREEN-VALUE IN FRAME DEFAULT-FRAME = STRING(iCustId).
        END.
        APPLY "CHOOSE" TO BUTTON-Search IN FRAME DEFAULT-FRAME.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-AccountInfo
&Scoped-define SELF-NAME BUTTON-DeleteAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-DeleteAcc C-Win
ON CHOOSE OF BUTTON-DeleteAcc IN FRAME FRAME-AccountInfo /* Delete Account */
DO:
  
    DEFINE VARIABLE oSvc      AS AccountServices   NO-UNDO.
    DEFINE VARIABLE lcResult  AS LONGCHAR          NO-UNDO.
    DEFINE VARIABLE oJson     AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oParser   AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE cStatus   AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cMessage  AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE iCustId   AS INTEGER           NO-UNDO.
    DEFINE VARIABLE cAcctList AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE lConfirm  AS LOGICAL           NO-UNDO.
    DEFINE VARIABLE iCount    AS INTEGER           NO-UNDO.
    DEFINE VARIABLE iAcctNum  AS INTEGER           NO-UNDO.
    DEFINE VARIABLE i         AS INTEGER           NO-UNDO.
    DEFINE VARIABLE iRemaining AS INTEGER          NO-UNDO.

    IF FILL-IN-CustId:SCREEN-VALUE IN FRAME DEFAULT-FRAME = "" OR
        FILL-IN-CustId:SCREEN-VALUE IN FRAME DEFAULT-FRAME = ? THEN 
    DO:
        MESSAGE "Please select a customer first!" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    iCustId = INTEGER(FILL-IN-CustId:SCREEN-VALUE IN FRAME DEFAULT-FRAME) NO-ERROR.
    IF ERROR-STATUS:ERROR OR iCustId <= 0 THEN 
    DO:
        MESSAGE "Invalid Customer ID" VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    /* Build account list from checkboxes */
    FOR EACH ttAccounts WHERE ttAccounts.SelectRow = TRUE:
        cAcctList = cAcctList + (IF cAcctList = "" THEN "" ELSE ",") + STRING(ttAccounts.AccNum).
        iCount = iCount + 1.
    END.

    /* If no checkboxes selected, use current browse row */
    IF cAcctList = "" OR iCount = 0 THEN 
    DO:
        IF AccDetails:NUM-SELECTED-ROWS IN FRAME FRAME-AccountInfo = 0 THEN 
        DO:
            MESSAGE "Please select an account by clicking on a row or using checkboxes." VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        AccDetails:FETCH-SELECTED-ROW(1) IN FRAME FRAME-AccountInfo.
        iAcctNum = INTEGER(AccDetails:GET-BROWSE-COLUMN(2):SCREEN-VALUE IN FRAME FRAME-AccountInfo) NO-ERROR.
        IF ERROR-STATUS:ERROR OR iAcctNum = 0 THEN 
        DO:
            MESSAGE "Could not retrieve account number from selected row." VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.
        cAcctList = STRING(iAcctNum).
        iCount = 1.
    END.

    MESSAGE "Are you sure you want to delete " iCount " account(s)?" 
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE lConfirm.
    IF NOT lConfirm THEN RETURN.

    oSvc = NEW AccountServices().
    lcResult = oSvc:deleteAccounts(iCustId, cAcctList).
    DELETE OBJECT oSvc NO-ERROR.

    oParser = NEW ObjectModelParser().
    oJson = CAST(oParser:Parse(lcResult), JsonObject).

    cStatus = (IF oJson:Has("status") THEN oJson:GetCharacter("status") ELSE "error").
    cMessage = (IF oJson:Has("message") THEN oJson:GetCharacter("message") ELSE "Unknown error").

    IF cStatus = "success" THEN 
    DO:
        /* Remove deleted accounts from temp-table */
        DO i = 1 TO NUM-ENTRIES(cAcctList):
            iAcctNum = INTEGER(ENTRY(i, cAcctList)).
            FIND FIRST ttAccounts EXCLUSIVE-LOCK WHERE ttAccounts.AccNum = iAcctNum NO-ERROR.
            IF AVAILABLE ttAccounts THEN DELETE ttAccounts.
        END.

        /* Count remaining records */
        iRemaining = 0.
        FOR EACH ttAccounts:
            iRemaining = iRemaining + 1.
        END.

        /* Reset toggle states BEFORE refreshing browse */
        TOGGLE-SelectAll:CHECKED IN FRAME FRAME-AccountInfo = FALSE.
        TOGGLE-DeselectAll:CHECKED IN FRAME FRAME-AccountInfo = FALSE.

        /* Handle browse based on remaining records */
        IF iRemaining > 0 THEN DO:
            /* Still have records - reopen query */
            IF QUERY AccDetails:IS-OPEN THEN DO:
                CLOSE QUERY AccDetails .
                OPEN QUERY AccDetails FOR EACH ttAccounts .
            END.
            
            MESSAGE cMessage VIEW-AS ALERT-BOX INFO.
        END.
        ELSE DO:
            /* No records left - disable toggles and reopen empty query */
            TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            
            IF QUERY AccDetails:IS-OPEN THEN DO:
                CLOSE QUERY AccDetails .
                OPEN QUERY AccDetails FOR EACH ttAccounts.
            END.
            
            MESSAGE "All accounts deleted successfully" VIEW-AS ALERT-BOX INFO.
        END.
    END.
    ELSE 
    DO:
        MESSAGE "Failed to delete account(s): " + cMessage VIEW-AS ALERT-BOX ERROR.
    END.

    IF VALID-OBJECT(oJson) THEN DELETE OBJECT oJson NO-ERROR.
    IF VALID-OBJECT(oParser) THEN DELETE OBJECT oParser NO-ERROR.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-CustDetails
&Scoped-define SELF-NAME BUTTON-DeleteCust
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-DeleteCust C-Win
ON CHOOSE OF BUTTON-DeleteCust IN FRAME FRAME-CustDetails /* Delete */
DO:
    DEFINE VARIABLE piCustID  AS INTEGER           NO-UNDO.
    DEFINE VARIABLE lcResult  AS LONGCHAR          NO-UNDO.
    DEFINE VARIABLE oResponse AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oParser   AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oCustSvc  AS CustServices      NO-UNDO.
    DEFINE VARIABLE lChoice   AS LOGICAL           NO-UNDO.
    DEFINE VARIABLE cStatus   AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cMessage  AS CHARACTER         NO-UNDO.

    oCustSvc = NEW CustServices().
    piCustID = INTEGER(FILL-IN-CustId:SCREEN-VALUE IN FRAME DEFAULT-FRAME) NO-ERROR.
    IF ERROR-STATUS:ERROR OR piCustID <= 0 THEN 
    DO:
        MESSAGE "Please enter or select a valid Customer ID to delete."
            VIEW-AS ALERT-BOX ERROR.
        RETURN.
    END.

    MESSAGE "Are you sure you want to delete Customer ID " + STRING(piCustID) + "?"
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO UPDATE lChoice.
    IF NOT lChoice THEN RETURN.

    lcResult = oCustSvc:DeleteCustomer(piCustID).

    oParser   = NEW ObjectModelParser().
    oResponse = CAST(oParser:Parse(lcResult), JsonObject).

    /* Extract response values */
    cStatus  = oResponse:GetCharacter("status") NO-ERROR.
    cMessage = oResponse:GetCharacter("message") NO-ERROR.
    iCustID  = oResponse:GetInteger("Cust Id:") NO-ERROR.

    /* Handle response */
    IF cStatus = "success" THEN 
    DO:
       MESSAGE cMessage + " (Customer ID: " + STRING(iCustID) + ")"
        VIEW-AS ALERT-BOX INFO.
        
        /* Clear all fields after successful deletion */
        FILL-IN-CustId:SCREEN-VALUE       = "".
        FILL-IN-FirstName:SCREEN-VALUE    = "".
        FILL-IN-LastName:SCREEN-VALUE     = "".
        FILL-IN-Address1:SCREEN-VALUE     = "".
        FILL-IN-Address2:SCREEN-VALUE     = "".
        FILL-IN-PostalCode:SCREEN-VALUE   = "".
        FILL-IN-City:SCREEN-VALUE         = "".
        FILL-IN-State:SCREEN-VALUE        = "".
        FILL-IN-Country:SCREEN-VALUE      = "".

        COMBO-BOX-MaritalStatus:SCREEN-VALUE = "".
    END.
    ELSE DO:
        IF cMessage <> "" THEN
            MESSAGE "Error: " + cMessage VIEW-AS ALERT-BOX ERROR.
        ELSE
            MESSAGE "Error: Invalid response from server." VIEW-AS ALERT-BOX ERROR.
    END.

    DELETE OBJECT oResponse NO-ERROR.
    DELETE OBJECT oParser   NO-ERROR.
    DELETE OBJECT oCustSvc  NO-ERROR.

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DEFAULT-FRAME
&Scoped-define SELF-NAME BUTTON-Search
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-Search C-Win
ON CHOOSE OF BUTTON-Search IN FRAME DEFAULT-FRAME /* Search */
DO:
    DEFINE VARIABLE iCustID    AS INTEGER           NO-UNDO.
    DEFINE VARIABLE lcResp     AS LONGCHAR          NO-UNDO.
    DEFINE VARIABLE oCust      AS CustServices      NO-UNDO.
    DEFINE VARIABLE oParser    AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oData      AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oAccounts  AS JsonArray         NO-UNDO.
    DEFINE VARIABLE oAcc       AS JsonObject        NO-UNDO.
    DEFINE VARIABLE cStatus    AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE i          AS INTEGER           NO-UNDO.

    DO ON ERROR UNDO, THROW:
        
        iCustID = INTEGER(FILL-IN-CustId:SCREEN-VALUE) NO-ERROR.

        IF ERROR-STATUS:ERROR OR iCustID <= 0 THEN DO:
            MESSAGE "Please enter a valid numeric Customer ID." VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        /* Clear existing temp-table records */
        FOR EACH ttAccounts:
            DELETE ttAccounts.
        END.

        oCust  = NEW CustServices().
        lcResp = oCust:GetCustomer(iCustID).
        DELETE OBJECT oCust NO-ERROR.

        // Parse JSON response - direct object 
        
        oParser = NEW ObjectModelParser().
        oData = CAST(oParser:Parse(lcResp), JsonObject) NO-ERROR.
        DELETE OBJECT oParser NO-ERROR.

        IF NOT VALID-OBJECT(oData) THEN DO:
            MESSAGE "Invalid JSON response from server." VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        cStatus = IF oData:Has("status") 
                  THEN oData:GetCharacter("status") 
                  ELSE "unknown".

        IF cStatus = "success" THEN DO:

            /* Populate customer fields */
            ASSIGN
                FILL-IN-FirstName:SCREEN-VALUE IN FRAME FRAME-CustDetails = oData:GetCharacter("FirstName")
                FILL-IN-LastName:SCREEN-VALUE        = oData:GetCharacter("LastName")
                FILL-IN-Address1:SCREEN-VALUE        = oData:GetCharacter("Address1")
                FILL-IN-Address2:SCREEN-VALUE        = oData:GetCharacter("Address2")
                FILL-IN-PostalCode:SCREEN-VALUE      = oData:GetCharacter("ZIPCode")
                COMBO-BOX-MaritalStatus:SCREEN-VALUE = oData:GetCharacter("MaritalStatus")
                FILL-IN-City:SCREEN-VALUE            = oData:GetCharacter("City")
                FILL-IN-State:SCREEN-VALUE           = oData:GetCharacter("State")
                FILL-IN-Country:SCREEN-VALUE         = oData:GetCharacter("Country").

            ASSIGN
                FILL-IN-FirstName:READ-ONLY        = TRUE
                FILL-IN-LastName:READ-ONLY         = TRUE
                FILL-IN-Address1:READ-ONLY         = TRUE
                FILL-IN-Address2:READ-ONLY         = TRUE
                FILL-IN-PostalCode:READ-ONLY       = TRUE
                FILL-IN-City:READ-ONLY             = TRUE
                FILL-IN-State:READ-ONLY            = TRUE
                FILL-IN-Country:READ-ONLY          = TRUE
                COMBO-BOX-MaritalStatus:SENSITIVE  = FALSE.

            /* Populate accounts temp-table */
            IF oData:Has("Accounts") THEN DO:
                oAccounts = oData:GetJsonArray("Accounts") NO-ERROR.
                
            TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = TRUE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = TRUE.
            
                IF VALID-OBJECT(oAccounts) AND oAccounts:LENGTH > 0 THEN DO:
                    DO i = 1 TO oAccounts:LENGTH:
                        oAcc = oAccounts:GetJsonObject(i) NO-ERROR.
                        
                        IF VALID-OBJECT(oAcc) THEN DO:
                            CREATE ttAccounts.
                            ASSIGN
                                ttAccounts.SelectRow = FALSE
                                ttAccounts.AccNum    = (IF oAcc:Has("AccNum") THEN oAcc:GetInteger("AccNum") ELSE 0)
                                ttAccounts.AccType   = (IF oAcc:Has("AccType") THEN oAcc:GetCharacter("AccType") ELSE "Unknown")
                                NO-ERROR.
                            
                            IF ERROR-STATUS:ERROR THEN DO:
                                ttAccounts.AccNum  = 0.
                                ttAccounts.AccType = "Unknown".
                            END.
                        END.
                    END.

                    /* Refresh browse */
                    IF QUERY AccDetails:IS-OPEN THEN 
                        CLOSE QUERY AccDetails.
                    OPEN QUERY AccDetails FOR EACH ttAccounts.
                END.
                ELSE DO:
                    MESSAGE "No accounts found for Customer ID " + STRING(iCustID) 
                        VIEW-AS ALERT-BOX INFO.
             TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
                    IF QUERY AccDetails:IS-OPEN THEN 
                        CLOSE QUERY AccDetails.
                    OPEN QUERY AccDetails FOR EACH ttAccounts.
                END.
            END.
            ELSE DO:
                /* No Accounts field - show empty browse */
                IF QUERY AccDetails:IS-OPEN THEN 
                    CLOSE QUERY AccDetails.
                OPEN QUERY AccDetails FOR EACH ttAccounts.
            END.
        END.
        ELSE DO:
            /* Error response from server */
            IF oData:Has("message") THEN
                MESSAGE oData:GetCharacter("message") VIEW-AS ALERT-BOX ERROR.
            ELSE
                MESSAGE "Failed to retrieve customer data." VIEW-AS ALERT-BOX ERROR.

            /* Clear customer fields */
            ASSIGN
                FILL-IN-FirstName:SCREEN-VALUE       = ""
                FILL-IN-LastName:SCREEN-VALUE        = ""
                FILL-IN-Address1:SCREEN-VALUE        = ""
                FILL-IN-Address2:SCREEN-VALUE        = ""
                FILL-IN-PostalCode:SCREEN-VALUE      = ""
                FILL-IN-City:SCREEN-VALUE            = ""
                FILL-IN-State:SCREEN-VALUE           = ""
                FILL-IN-Country:SCREEN-VALUE         = ""
                COMBO-BOX-MaritalStatus:SCREEN-VALUE = "".

             TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            /* Clear temp-table and refresh browse */
            FOR EACH ttAccounts:
                DELETE ttAccounts.
            END.
            
            IF QUERY AccDetails:IS-OPEN THEN 
                CLOSE QUERY AccDetails.
            OPEN QUERY AccDetails FOR EACH ttAccounts.
        END.

    END. 

    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error searching for customer: " + e:GetMessage(1) 
            VIEW-AS ALERT-BOX ERROR.
    END CATCH.

    FINALLY:
        DELETE OBJECT oAcc NO-ERROR.
        DELETE OBJECT oAccounts NO-ERROR.
        DELETE OBJECT oData NO-ERROR.
    END FINALLY.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-AccountInfo
&Scoped-define SELF-NAME BUTTON-UpdateAcc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-UpdateAcc C-Win
ON CHOOSE OF BUTTON-UpdateAcc IN FRAME FRAME-AccountInfo /* Update Account */
DO:
    
        DEFINE VARIABLE iCustID        AS INTEGER           NO-UNDO.
        DEFINE VARIABLE cFirstName     AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE cLastName      AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE cMode          AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE lcCustomerJson AS LONGCHAR          NO-UNDO.
        DEFINE VARIABLE oParser        AS ObjectModelParser NO-UNDO.
        DEFINE VARIABLE oJson          AS JsonObject        NO-UNDO.
        DEFINE VARIABLE iAcctNum       AS INTEGER           NO-UNDO.
        DEFINE VARIABLE oCustSvc       AS CustServices      NO-UNDO. 

        IF FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME = "" OR
            FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME = ? THEN 
        DO:
            MESSAGE "Please select a customer first!" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        IF AccDetails:NUM-SELECTED-ROWS = 0 THEN 
        DO:
            MESSAGE "Please select an account to update."
                VIEW-AS ALERT-BOX ERROR BUTTONS OK.
            RETURN.
        END.

        AccDetails:FETCH-SELECTED-ROW(1).
        FIND CURRENT ttAccounts NO-ERROR.

        IF NOT AVAILABLE ttAccounts THEN 
        DO:
            MESSAGE "No valid account selected." VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        iAcctNum = ttAccounts.AccNum.

        iCustID = INTEGER(FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME) NO-ERROR.

        oCustSvc = NEW CustServices().
        lcCustomerJson = oCustSvc:GetCustomer(iCustID).

        oParser = NEW ObjectModelParser().
        oJson   = CAST(oParser:Parse(lcCustomerJson), JsonObject).

        IF oJson:GetCharacter("status") = "success" THEN 
        DO:
            ASSIGN
                cFirstName = oJson:GetCharacter("FirstName")
                cLastName  = oJson:GetCharacter("LastName")
                cMode      = "UPDATE".

            RUN AddAccount.w (
                INPUT iCustID,
                INPUT cFirstName,
                INPUT cLastName,
                INPUT cMode,
                INPUT iAcctNum
                ).
        END.
        ELSE 
        DO:
            MESSAGE oJson:GetCharacter("message") VIEW-AS ALERT-BOX ERROR.
        END.

        IF VALID-OBJECT(oParser) THEN DELETE OBJECT oParser.
        IF VALID-OBJECT(oJson)   THEN DELETE OBJECT oJson.
        IF VALID-OBJECT(oCustSvc) THEN DELETE OBJECT oCustSvc.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-CustDetails
&Scoped-define SELF-NAME BUTTON-UpdateCust
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-UpdateCust C-Win
ON CHOOSE OF BUTTON-UpdateCust IN FRAME FRAME-CustDetails /* Update */
DO:
    DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO.
    
    CustID = INTEGER(FILL-IN-CustID:SCREEN-VALUE IN FRAME DEFAULT-FRAME) NO-ERROR.
    
    IF CustID > 0 THEN DO:
       
     
        RUN AddUpdate.w("UPDATE", CustID, OUTPUT lSuccess).
      
        IF lSuccess THEN DO:
            
            APPLY "CHOOSE" TO BUTTON-Search IN FRAME DEFAULT-FRAME.
        END.
    END.
    ELSE 
        MESSAGE "Please select a valid customer to update." VIEW-AS ALERT-BOX ERROR.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME FRAME-AccountInfo
&Scoped-define SELF-NAME TOGGLE-DeselectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TOGGLE-DeselectAll C-Win
ON VALUE-CHANGED OF TOGGLE-DeselectAll IN FRAME FRAME-AccountInfo /* Deselect All */
DO:
        DEFINE VARIABLE lDeselected AS LOGICAL NO-UNDO.
    
        lDeselected = SELF:CHECKED.
    
        /* Update all records in temp-table */
        IF lDeselected THEN 
        DO:
            FOR EACH ttAccounts:
                ttAccounts.SelectRow = FALSE.
            END.

            IF QUERY AccDetails:IS-OPEN THEN
                AccDetails:REFRESH().
        
            TOGGLE-SelectAll:CHECKED = FALSE.
        END.  
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME TOGGLE-SelectAll
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL TOGGLE-SelectAll C-Win
ON VALUE-CHANGED OF TOGGLE-SelectAll IN FRAME FRAME-AccountInfo /* Select All */
DO:
        DEFINE VARIABLE lSelected AS LOGICAL NO-UNDO.
    
        lSelected = SELF:CHECKED.
    
        FOR EACH ttAccounts:
            ttAccounts.SelectRow = lSelected.
        END.

        IF QUERY AccDetails:IS-OPEN THEN
            AccDetails:REFRESH().
    
        IF lSelected THEN
            TOGGLE-DeselectAll:CHECKED = FALSE.  
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define FRAME-NAME DEFAULT-FRAME
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK C-Win 


/* ***************************  Main Block  *************************** */

/* Set CURRENT-WINDOW: this will parent dialog-boxes and frames.        */
ASSIGN CURRENT-WINDOW                = {&WINDOW-NAME} 
       THIS-PROCEDURE:CURRENT-WINDOW = {&WINDOW-NAME}.

/* The CLOSE event can be used from inside or outside the procedure to  */
/* terminate it.                                                        */
ON CLOSE OF THIS-PROCEDURE 
    RUN disable_UI.

/* Best default for GUI applications is...                              */
PAUSE 0 BEFORE-HIDE.

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    RUN enable_UI.
            TOGGLE-SelectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            TOGGLE-DeselectAll:SENSITIVE IN FRAME FRAME-AccountInfo = FALSE.
            CURRENT-WINDOW:TITLE = "Customer Information".
    IF NOT THIS-PROCEDURE:PERSISTENT THEN
        WAIT-FOR CLOSE OF THIS-PROCEDURE.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI C-Win  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Delete the WINDOW we created */
  IF SESSION:DISPLAY-TYPE = "GUI":U AND VALID-HANDLE(C-Win)
  THEN DELETE WIDGET C-Win.
  IF THIS-PROCEDURE:PERSISTENT THEN DELETE PROCEDURE THIS-PROCEDURE.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI C-Win  _DEFAULT-ENABLE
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
  DISPLAY FILL-IN-CustId 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  ENABLE RECT-1 FILL-IN-CustId BUTTON-Search BUTTON-AdvSearch 
      WITH FRAME DEFAULT-FRAME IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-DEFAULT-FRAME}
  DISPLAY FILL-IN-FirstName FILL-IN-LastName COMBO-BOX-MaritalStatus 
          FILL-IN-Address1 FILL-IN-Address2 FILL-IN-City FILL-IN-State 
          FILL-IN-Country FILL-IN-PostalCode 
      WITH FRAME FRAME-CustDetails IN WINDOW C-Win.
  ENABLE RECT-2 FILL-IN-FirstName FILL-IN-LastName COMBO-BOX-MaritalStatus 
         BUTTON-AddCust FILL-IN-Address1 FILL-IN-Address2 BUTTON-UpdateCust 
         FILL-IN-City FILL-IN-State BUTTON-DeleteCust FILL-IN-Country 
         FILL-IN-PostalCode 
      WITH FRAME FRAME-CustDetails IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-CustDetails}
  DISPLAY TOGGLE-SelectAll TOGGLE-DeselectAll 
      WITH FRAME FRAME-AccountInfo IN WINDOW C-Win.
  ENABLE RECT-3 TOGGLE-SelectAll TOGGLE-DeselectAll AccDetails BUTTON-AddAcc 
         BUTTON-DeleteAcc BUTTON-UpdateAcc AccDetails_Btn 
      WITH FRAME FRAME-AccountInfo IN WINDOW C-Win.
  {&OPEN-BROWSERS-IN-QUERY-FRAME-AccountInfo}
  VIEW C-Win.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

