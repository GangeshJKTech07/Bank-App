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
USING Progress.Json.ObjectModel.JsonArray.
USING Bank_Server.AdvSrch.*.

/* Parameters Definitions ---                                           */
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
    
DEFINE OUTPUT PARAMETER ccustid AS INTEGER NO-UNDO.
/* Local Variable Definitions ---                                       */
DEFINE VARIABLE fiFirstName AS CHARACTER         NO-UNDO.
DEFINE VARIABLE fiLastName  AS CHARACTER         NO-UNDO.
DEFINE VARIABLE fiPhone     AS CHARACTER         NO-UNDO.
DEFINE VARIABLE fiEmail     AS CHARACTER         NO-UNDO.
/* JSON helper variables */
DEFINE VARIABLE lcJson      AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oJsonArr    AS JsonArray         NO-UNDO.
DEFINE VARIABLE oObj        AS JsonObject        NO-UNDO.
DEFINE VARIABLE i           AS INTEGER           NO-UNDO.
DEFINE VARIABLE oParser     AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE iCount      AS INTEGER           NO-UNDO.
iCount = 0.

DEFINE VARIABLE oAdvSearch AS AdvSrch NO-UNDO.
oAdvSearch = NEW AdvSrch().

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME AdvCustDetails

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES ttCustDetails

/* Definitions for BROWSE AdvCustDetails                                */
&Scoped-define FIELDS-IN-QUERY-AdvCustDetails ttCustDetails   
&Scoped-define ENABLED-FIELDS-IN-QUERY-AdvCustDetails   
&Scoped-define SELF-NAME AdvCustDetails
&Scoped-define QUERY-STRING-AdvCustDetails FOR EACH ttCustDetails
&Scoped-define OPEN-QUERY-AdvCustDetails OPEN QUERY {&SELF-NAME} FOR EACH ttCustDetails.
&Scoped-define TABLES-IN-QUERY-AdvCustDetails ttCustDetails
&Scoped-define FIRST-TABLE-IN-QUERY-AdvCustDetails ttCustDetails


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-AdvCustDetails}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-4 FILL-IN-AdvFirstName ~
FILL-IN-AdvLastName BUTTON-AdvDialogSearch FILL-IN-AdvPhone ~
FILL-IN-AdvEmail AdvCustDetails Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-AdvFirstName FILL-IN-AdvLastName ~
FILL-IN-AdvPhone FILL-IN-AdvEmail 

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

DEFINE BUTTON BUTTON-AdvDialogSearch 
    LABEL "Search" 
    SIZE 15 BY 1.13.

DEFINE VARIABLE FILL-IN-AdvEmail     AS CHARACTER FORMAT "X(256)":U 
    LABEL "Email" 
    VIEW-AS FILL-IN 
    SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AdvFirstName AS CHARACTER FORMAT "X(256)":U 
    LABEL "First Name" 
    VIEW-AS FILL-IN 
    SIZE 17 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AdvLastName  AS CHARACTER FORMAT "X(256)":U 
    LABEL "Last Name" 
    VIEW-AS FILL-IN 
    SIZE 16 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AdvPhone     AS CHARACTER FORMAT "X(256)":U 
    LABEL "Phone#" 
    VIEW-AS FILL-IN 
    SIZE 17 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-4
    EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
    SIZE 76 BY 3.

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY AdvCustDetails FOR 
    ttCustDetails SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE AdvCustDetails
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS AdvCustDetails Dialog-Frame _FREEFORM
    QUERY AdvCustDetails DISPLAY
    ttCustDetails
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 75 BY 5.25 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
    FILL-IN-AdvFirstName AT ROW 2.75 COL 12 COLON-ALIGNED WIDGET-ID 8
    FILL-IN-AdvLastName AT ROW 2.75 COL 42 COLON-ALIGNED WIDGET-ID 12
    BUTTON-AdvDialogSearch AT ROW 3.5 COL 63 WIDGET-ID 16
    FILL-IN-AdvPhone AT ROW 4.25 COL 12 COLON-ALIGNED WIDGET-ID 10
    FILL-IN-AdvEmail AT ROW 4.25 COL 42 COLON-ALIGNED WIDGET-ID 14
    AdvCustDetails AT ROW 7.5 COL 3 WIDGET-ID 200
    Btn_OK AT ROW 13.5 COL 19
    Btn_Cancel AT ROW 13.5 COL 46
    "Customer Filter" VIEW-AS TEXT
    SIZE 29 BY 1 AT ROW 1.25 COL 31 WIDGET-ID 18
    FONT 8
    "Customer Details" VIEW-AS TEXT
    SIZE 25 BY 1 AT ROW 5.75 COL 30 WIDGET-ID 20
    FONT 8
    RECT-4 AT ROW 2.5 COL 3 WIDGET-ID 2
    SPACE(2.12) SKIP(9.40)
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
/* BROWSE-TAB AdvCustDetails FILL-IN-AdvEmail Dialog-Frame */
ASSIGN 
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE AdvCustDetails
/* Query rebuild information for BROWSE AdvCustDetails
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH ttCustDetails.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE AdvCustDetails */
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


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
    DO:
        IF AVAILABLE ttCustDetails THEN
        DO:
            ccustid = ttCustDetails.CustID.
            APPLY "GO" TO FRAME {&FRAME-NAME}. /* Close dialog and return */  
        END.
        ELSE 
        DO:
            MESSAGE "Please select a customer from the list first." 
                VIEW-AS ALERT-BOX WARNING.
            ccustid = 0. /* No selection made */
            RETURN NO-APPLY. /* Stay on the window */
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME



&Scoped-define SELF-NAME BUTTON-AdvDialogSearch
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL BUTTON-AdvDialogSearch Dialog-Frame
ON CHOOSE OF BUTTON-AdvDialogSearch IN FRAME Dialog-Frame /* Search */
    DO:
        RUN DoSearch.  
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME AdvCustDetails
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
     FRAME Dialog-Frame:TITLE = "Advanced Search".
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE DoSearch Dialog-Frame 
PROCEDURE DoSearch:
    DEFINE VARIABLE cFirstName      AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cLastName       AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cMobile         AS CHARACTER NO-UNDO.
    DEFINE VARIABLE cEmail          AS CHARACTER NO-UNDO.
    DEFINE VARIABLE oJsonResponse   AS JsonObject NO-UNDO.
    DEFINE VARIABLE oJsonArray      AS JsonArray NO-UNDO.
    DEFINE VARIABLE oCustomerObject AS JsonObject NO-UNDO.
    DEFINE VARIABLE iLoop           AS INTEGER NO-UNDO.
    DEFINE VARIABLE lcSearchResult  AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE cResponseType   AS CHARACTER NO-UNDO.

    /* Get search criteria */
    ASSIGN
        cFirstName = TRIM(FILL-IN-AdvFirstName:SCREEN-VALUE IN FRAME Dialog-Frame)
        cLastName  = TRIM(FILL-IN-AdvLastName:SCREEN-VALUE IN FRAME Dialog-Frame)
        cMobile    = TRIM(FILL-IN-AdvPhone:SCREEN-VALUE IN FRAME Dialog-Frame)
        cEmail     = TRIM(FILL-IN-AdvEmail:SCREEN-VALUE IN FRAME Dialog-Frame).

    IF cFirstName = "" AND cLastName = "" AND cMobile = "" AND cEmail = "" THEN DO:
        MESSAGE "Please enter at least one search criteria." VIEW-AS ALERT-BOX WARNING.
        RETURN.
    END.

    EMPTY TEMP-TABLE ttCustDetails.

    DO ON ERROR UNDO, LEAVE :
        
        IF NOT VALID-OBJECT(oAdvSearch) THEN oAdvSearch = NEW AdvSrch().
        lcSearchResult = oAdvSearch:searchCustomers(cFirstName, cLastName, cMobile, cEmail).

        IF lcSearchResult = "" OR lcSearchResult = ? THEN DO:
            MESSAGE "No response from search operation." VIEW-AS ALERT-BOX ERROR.
            LEAVE.
        END.

        oParser = NEW ObjectModelParser().
        oJsonResponse = CAST(oParser:Parse(lcSearchResult), JsonObject).
        cResponseType = oJsonResponse:GetCharacter("response_type").

        IF cResponseType = "error" THEN DO:
            MESSAGE "Search failed. Please check your search criteria and try again." VIEW-AS ALERT-BOX ERROR.
            LEAVE.
        END.

        IF cResponseType = "success" THEN DO:
            oJsonArray = oJsonResponse:GetJsonArray("data").
            IF oJsonArray:Length = 0 THEN DO:
                MESSAGE "No customers found matching your search criteria." VIEW-AS ALERT-BOX INFORMATION.
                LEAVE.
            END.

            DO iLoop = 1 TO oJsonArray:Length:
                oCustomerObject = oJsonArray:GetJsonObject(iLoop).
                CREATE ttCustDetails.
                ASSIGN
                    ttCustDetails.CustID        = oCustomerObject:GetInteger("CustID")
                    ttCustDetails.FirstName     = oCustomerObject:GetCharacter("FirstName")
                    ttCustDetails.LastName      = oCustomerObject:GetCharacter("LastName")
                    ttCustDetails.EmailId       = oCustomerObject:GetCharacter("EmailId")
                    ttCustDetails.City          = oCustomerObject:GetCharacter("City")
                    ttCustDetails.State         = oCustomerObject:GetCharacter("State")
                    ttCustDetails.MaritalStatus = oCustomerObject:GetCharacter("MaritalStatus")
                    NO-ERROR.
            END.

            OPEN QUERY AdvCustDetails FOR EACH ttCustDetails.
            MESSAGE STRING(oJsonArray:Length) + " customer(s) found." VIEW-AS ALERT-BOX INFORMATION.
        END.
    END.

    IF VALID-OBJECT(oParser) THEN DELETE OBJECT oParser.
    IF VALID-OBJECT(oJsonResponse) THEN DELETE OBJECT oJsonResponse.
    IF VALID-OBJECT(oJsonArray) THEN DELETE OBJECT oJsonArray.
    IF VALID-OBJECT(oCustomerObject) THEN DELETE OBJECT oCustomerObject.
    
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
    DISPLAY FILL-IN-AdvFirstName FILL-IN-AdvLastName FILL-IN-AdvPhone 
        FILL-IN-AdvEmail 
        WITH FRAME Dialog-Frame.
    ENABLE RECT-4 FILL-IN-AdvFirstName FILL-IN-AdvLastName BUTTON-AdvDialogSearch 
        FILL-IN-AdvPhone FILL-IN-AdvEmail AdvCustDetails Btn_OK Btn_Cancel 
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

