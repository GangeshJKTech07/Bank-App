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
USING CustServices.*.
USING Progress.Json.ObjectModel.*.
USING Bank_Server.LocationServices.*.
/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER pcMode   AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER piCustID AS INTEGER   NO-UNDO.
DEFINE OUTPUT PARAMETER plSuccess AS LOGICAL   NO-UNDO.  /* ADD THIS */

DEFINE TEMP-TABLE ttLocation NO-UNDO
    FIELD CountryName AS CHARACTER
    FIELD CountryCode AS CHARACTER
    FIELD StateName   AS CHARACTER
    FIELD StateCode   AS CHARACTER
    FIELD CityName    AS CHARACTER
    FIELD CityCode    AS CHARACTER
    FIELD ZIPCode     AS CHARACTER.

    
DEFINE TEMP-TABLE ttCustDetails NO-UNDO
    FIELD CustID        AS INTEGER
    FIELD FirstName     AS CHARACTER
    FIELD LastName      AS CHARACTER
    FIELD Address1      AS CHARACTER
    FIELD Address2      AS CHARACTER
    FIELD EmailID       AS CHARACTER
    FIELD Phone         AS INTEGER
    FIELD Mobile        AS INTEGER
    FIELD DOB           AS DATE
    FIELD MaritalStatus AS CHARACTER
    FIELD ZIPCode       AS CHARACTER
    FIELD City          AS CHARACTER
    FIELD State         AS CHARACTER
    FIELD Country       AS CHARACTER.
    

/* Local Variable Definitions ---                                       */
DEFINE VARIABLE oLocationSvc   AS LocationServices  NO-UNDO.
DEFINE VARIABLE oCustomerSvc   AS CustServices      NO-UNDO.
DEFINE VARIABLE lcCountry      AS CHARACTER         NO-UNDO.
DEFINE VARIABLE lcState        AS CHARACTER         NO-UNDO.
DEFINE VARIABLE lcCity         AS CHARACTER         NO-UNDO.

DEFINE VARIABLE oCustSvc       AS CustServices      NO-UNDO.
DEFINE VARIABLE lcResult       AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oParser        AS ObjectModelParser NO-UNDO.
DEFINE VARIABLE lcCustomerJSON AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oJSON          AS JsonObject        NO-UNDO.
DEFINE VARIABLE lcResp         AS LONGCHAR          NO-UNDO.
DEFINE VARIABLE oResult        AS JsonObject        NO-UNDO.
DEFINE VARIABLE oResponse      AS JsonObject        NO-UNDO.

        DEFINE VARIABLE cStatus    AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE cErrorMsg  AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE cCustIDStr AS CHARACTER         NO-UNDO.
        DEFINE VARIABLE lcReload  AS LONGCHAR            NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS RECT-5 RECT-6 FILL-IN-AddFirstName ~
FILL-IN-AddLastName FILL-IN-AddDOB COMBO-BOX-AddMaritalStatus ~
FILL-IN-AddPhone FILL-IN-AddEmail FILL-IN-AddAddressLine1 ~
FILL-IN-AddAddressLine2 COMBO-BOX-AddCountry COMBO-BOX-AddState ~
COMBO-BOX-AddCity COMBO-BOX-AddPostalCode Btn_OK Btn_Cancel 
&Scoped-Define DISPLAYED-OBJECTS FILL-IN-AddFirstName FILL-IN-AddLastName ~
FILL-IN-AddDOB COMBO-BOX-AddMaritalStatus FILL-IN-AddPhone FILL-IN-AddEmail ~
FILL-IN-AddAddressLine1 FILL-IN-AddAddressLine2 COMBO-BOX-AddCountry ~
COMBO-BOX-AddState COMBO-BOX-AddCity COMBO-BOX-AddPostalCode 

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

DEFINE VARIABLE COMBO-BOX-AddCity AS CHARACTER FORMAT "X(256)":U 
     LABEL "City" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-AddCountry AS CHARACTER FORMAT "X(256)":U 
     LABEL "Country" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-AddMaritalStatus AS CHARACTER FORMAT "X(256)":U 
     LABEL "Marital Status" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Single","Married","Divorced","Widowed" 
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-AddPostalCode AS CHARACTER FORMAT "X(256)":U 
     LABEL "Postal Code" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE COMBO-BOX-AddState AS CHARACTER FORMAT "X(256)":U 
     LABEL "State" 
     VIEW-AS COMBO-BOX INNER-LINES 5
     DROP-DOWN-LIST
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAddressLine1 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Address Line 1" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddAddressLine2 AS CHARACTER FORMAT "X(256)":U 
     LABEL "Address Line 2" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddDOB AS DATE FORMAT "99/99/99":U 
     LABEL "D.O.B" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddEmail AS CHARACTER FORMAT "X(256)":U 
     LABEL "Email" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddFirstName AS CHARACTER FORMAT "X(256)":U 
     LABEL "First Name" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddLastName AS CHARACTER FORMAT "X(256)":U 
     LABEL "Last Name" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE VARIABLE FILL-IN-AddPhone AS INTEGER FORMAT "->>>>>>9":U INITIAL 0 
     LABEL "Phone" 
     VIEW-AS FILL-IN 
     SIZE 19 BY 1 NO-UNDO.

DEFINE RECTANGLE RECT-5
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 79 BY 4.75.

DEFINE RECTANGLE RECT-6
     EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL   
     SIZE 79 BY 6.25.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     FILL-IN-AddFirstName AT ROW 3.5 COL 15 COLON-ALIGNED WIDGET-ID 6
     FILL-IN-AddLastName AT ROW 3.5 COL 55 COLON-ALIGNED WIDGET-ID 10
     FILL-IN-AddDOB AT ROW 5 COL 15 COLON-ALIGNED WIDGET-ID 8
     COMBO-BOX-AddMaritalStatus AT ROW 5 COL 55 COLON-ALIGNED WIDGET-ID 16
     FILL-IN-AddPhone AT ROW 6.25 COL 55 COLON-ALIGNED WIDGET-ID 28
     FILL-IN-AddEmail AT ROW 6.5 COL 15 COLON-ALIGNED WIDGET-ID 26
     FILL-IN-AddAddressLine1 AT ROW 8.75 COL 15 COLON-ALIGNED WIDGET-ID 12
     FILL-IN-AddAddressLine2 AT ROW 8.75 COL 55 COLON-ALIGNED WIDGET-ID 14
     COMBO-BOX-AddCountry AT ROW 10.5 COL 15 COLON-ALIGNED WIDGET-ID 18
     COMBO-BOX-AddState AT ROW 10.5 COL 55 COLON-ALIGNED WIDGET-ID 20
     COMBO-BOX-AddCity AT ROW 12 COL 15 COLON-ALIGNED WIDGET-ID 22
     COMBO-BOX-AddPostalCode AT ROW 12 COL 55 COLON-ALIGNED WIDGET-ID 24
     Btn_OK AT ROW 16 COL 13
     Btn_Cancel AT ROW 16 COL 51
     RECT-5 AT ROW 3 COL 2 WIDGET-ID 2
     RECT-6 AT ROW 8 COL 2 WIDGET-ID 4
     SPACE(1.49) SKIP(3.87)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE ""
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
ON WINDOW-CLOSE OF FRAME Dialog-Frame
DO:
        APPLY "END-ERROR":U TO SELF.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME Btn_OK
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Btn_OK Dialog-Frame
ON CHOOSE OF Btn_OK IN FRAME Dialog-Frame /* OK */
DO:
/*        DEFINE VARIABLE lcResult   AS LONGCHAR          NO-UNDO.                                                              */
/*        DEFINE VARIABLE cFirstName AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cLastName  AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cAddress1  AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cAddress2  AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cEmail     AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cPhone     AS INTEGER           NO-UNDO.                                                              */
/*        DEFINE VARIABLE cDOB       AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cMarital   AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cCountry   AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cState     AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cCity      AS CHARACTER         NO-UNDO.                                                              */
/*        DEFINE VARIABLE cZIP       AS CHARACTER         NO-UNDO.                                                              */
/*                                                                                                                              */
/*        /* JSON objects */                                                                                                    */
/*        DEFINE VARIABLE oParser    AS ObjectModelParser NO-UNDO.                                                              */
/*        DEFINE VARIABLE oResponse  AS JsonObject        NO-UNDO.                                                              */
/*        DEFINE VARIABLE oDataObj   AS JsonObject        NO-UNDO.                                                              */
/*                                                                                                                              */
/*                                                                                                                              */
/*                                                                                                                              */
/*        DO ON ERROR UNDO, THROW:                                                                                              */
/*                                                                                                                              */
/*            cFirstName = FILL-IN-AddFirstName:SCREEN-VALUE IN FRAME Dialog-Frame.                                             */
/*            cLastName  = FILL-IN-AddLastName:SCREEN-VALUE IN FRAME Dialog-Frame.                                              */
/*            cAddress1  = FILL-IN-AddAddressLine1:SCREEN-VALUE IN FRAME Dialog-Frame.                                          */
/*            cAddress2  = FILL-IN-AddAddressLine2:SCREEN-VALUE IN FRAME Dialog-Frame.                                          */
/*            cEmail     = FILL-IN-AddEmail:SCREEN-VALUE IN FRAME Dialog-Frame.                                                 */
/*//        cPhone     = FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame.                                                   */
/*            cDOB       = FILL-IN-AddDOB:SCREEN-VALUE IN FRAME Dialog-Frame.                                                   */
/*            cMarital   = COMBO-BOX-AddMaritalStatus:SCREEN-VALUE IN FRAME Dialog-Frame.                                       */
/*            cCountry   = COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame.                                             */
/*            cState     = COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame.                                               */
/*            cCity      = COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame.                                                */
/*            cZIP       = COMBO-BOX-AddPostalCode:SCREEN-VALUE IN FRAME Dialog-Frame.                                          */
/*                                                                                                                              */
/*            IF FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame <> "" THEN                                                 */
/*            DO:                                                                                                               */
/*                cPhone = INTEGER(FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame) .                                       */
/*                IF ERROR-STATUS:ERROR THEN                                                                                    */
/*                DO:                                                                                                           */
/*                    MESSAGE "Invalid phone number format!" VIEW-AS ALERT-BOX ERROR.                                           */
/*                    RETURN NO-APPLY.                                                                                          */
/*                END.                                                                                                          */
/*            END.                                                                                                              */
/*                                                                                                                              */
/*            IF cFirstName = "" THEN                                                                                           */
/*            DO:                                                                                                               */
/*                MESSAGE "First Name is required!" VIEW-AS ALERT-BOX ERROR.                                                    */
/*                RETURN.                                                                                                       */
/*            END.                                                                                                              */
/*                                                                                                                              */
/*            IF cLastName = "" THEN                                                                                            */
/*            DO:                                                                                                               */
/*                MESSAGE "Last Name is required!" VIEW-AS ALERT-BOX ERROR.                                                     */
/*                RETURN.                                                                                                       */
/*            END.                                                                                                              */
/*                                                                                                                              */
/*            EMPTY TEMP-TABLE ttCustDetails.                                                                                   */
/*            CREATE ttCustDetails.                                                                                             */
/*                                                                                                                              */
/*            ttCustDetails.CustID = (IF pcMode = "UPDATE" THEN piCustId ELSE 0).                                               */
/*                                                                                                                              */
/*            ASSIGN                                                                                                            */
/*                ttCustDetails.FirstName     = cFirstName                                                                      */
/*                ttCustDetails.LastName      = cLastName                                                                       */
/*                ttCustDetails.Address1      = cAddress1                                                                       */
/*                ttCustDetails.Address2      = cAddress2                                                                       */
/*                ttCustDetails.EmailID       = cEmail                                                                          */
/*                ttCustDetails.MaritalStatus = cMarital                                                                        */
/*                ttCustDetails.Country       = cCountry                                                                        */
/*                ttCustDetails.Phone         = cPhone                                                                          */
/*                ttCustDetails.State         = cState                                                                          */
/*                ttCustDetails.City          = cCity                                                                           */
/*                ttCustDetails.ZIPCode       = cZIP.                                                                           */
/*                                                                                                                              */
/*                                                                                                                              */
/*            IF cDOB <> "" THEN                                                                                                */
/*                ttCustDetails.DOB = DATE(cDOB) NO-ERROR.                                                                      */
/*            ELSE                                                                                                              */
/*                ttCustDetails.DOB = ?.                                                                                        */
/*                                                                                                                              */
/*            IF pcMode = "ADD" THEN                                                                                            */
/*                lcResult = oCustomerSvc:AddCustomer(INPUT TABLE ttCustDetails).                                               */
/*            ELSE                                                                                                              */
/*                lcResult = oCustomerSvc:UpdateCustomer(INPUT TABLE ttCustDetails, INPUT piCustId).                            */
/*                                                                                                                              */
/*            IF lcResult <> "" THEN                                                                                            */
/*            DO:                                                                                                               */
/*                oParser   = NEW ObjectModelParser().                                                                          */
/*                oResponse = CAST(oParser:Parse(lcResult), JsonObject).                                                        */
/*                                                                                                                              */
/*                IF VALID-OBJECT(oResponse) THEN                                                                               */
/*                DO:                                                                                                           */
/*                                                                                                                              */
/*                    /* Check if response has the wrapper structure with "data" */                                             */
/*                    IF oResponse:Has("data") THEN                                                                             */
/*                    DO:                                                                                                       */
/*                        oDataObj = oResponse:GetJsonObject("data").                                                           */
/*                                                                                                                              */
/*                        /* Read status  */                                                                                    */
/*                        cStatus = (IF oDataObj:Has("status") THEN oDataObj:GetCharacter("status") ELSE "").                   */
/*                                                                                                                              */
/*                        IF cStatus = "success" THEN                                                                           */
/*                        DO:                                                                                                   */
/*                            IF pcMode = "ADD" THEN                                                                            */
/*                            DO:                                                                                               */
/*                                cCustIDStr = (IF oDataObj:Has("CustID") THEN STRING(oDataObj:GetInteger("CustID")) ELSE "").  */
/*                                MESSAGE "Customer added successfully! New Customer ID: " + cCustIDStr                         */
/*                                    VIEW-AS ALERT-BOX INFO.                                                                   */
/*                            END.                                                                                              */
/*                            ELSE                                                                                              */
/*                                MESSAGE "Customer updated successfully!" VIEW-AS ALERT-BOX INFO.                              */
/*                                                                                                                              */
/*                            APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.                                                           */
/*                        END.                                                                                                  */
/*                        ELSE                                                                                                  */
/*                        DO:                                                                                                   */
/*                            /* Read error message safely from data object */                                                  */
/*                            cErrorMsg = "Unknown error occurred".                                                             */
/*                            IF oDataObj:Has("message") THEN                                                                   */
/*                                cErrorMsg = oDataObj:GetCharacter("message").                                                 */
/*                            ELSE IF oDataObj:Has("warning") THEN                                                              */
/*                                    cErrorMsg = oDataObj:GetCharacter("warning").                                             */
/*                                                                                                                              */
/*                            MESSAGE "Error: " + cErrorMsg VIEW-AS ALERT-BOX ERROR.                                            */
/*                        END.                                                                                                  */
/*                    END.                                                                                                      */
/*                    ELSE                                                                                                      */
/*                    DO:                                                                                                       */
/*                        /* Fallback: Read status directly if no wrapper structure */                                          */
/*                        cStatus = (IF oResponse:Has("status") THEN oResponse:GetCharacter("status") ELSE "").                 */
/*                                                                                                                              */
/*                        IF cStatus = "success" THEN                                                                           */
/*                        DO:                                                                                                   */
/*                            IF pcMode = "ADD" THEN                                                                            */
/*                            DO:                                                                                               */
/*                                cCustIDStr = (IF oResponse:Has("CustID") THEN STRING(oResponse:GetInteger("CustID")) ELSE "").*/
/*                                MESSAGE "Customer added successfully! New Customer ID: " + cCustIDStr                         */
/*                                    VIEW-AS ALERT-BOX INFO.                                                                   */
/*                            END.                                                                                              */
/*                            ELSE                                                                                              */
/*                                MESSAGE "Customer updated successfully!" VIEW-AS ALERT-BOX INFO.                              */
/*                                                                                                                              */
/*                        //APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.                                                             */
/*                        END.                                                                                                  */
/*                        ELSE                                                                                                  */
/*                        DO:                                                                                                   */
/*                            /* Read error message safely */                                                                   */
/*                            cErrorMsg = "Unknown error occurred".                                                             */
/*                            IF oResponse:Has("message") THEN                                                                  */
/*                                cErrorMsg = oResponse:GetCharacter("message").                                                */
/*                            ELSE IF oResponse:Has("warning") THEN                                                             */
/*                                    cErrorMsg = oResponse:GetCharacter("warning").                                            */
/*                                                                                                                              */
/*                            MESSAGE "Error: " + cErrorMsg VIEW-AS ALERT-BOX ERROR.                                            */
/*                        END.                                                                                                  */
/*                    END.                                                                                                      */
/*                                                                                                                              */
/*                END.                                                                                                          */
/*                ELSE                                                                                                          */
/*                    MESSAGE "Error: Invalid response from server" VIEW-AS ALERT-BOX ERROR.                                    */
/*            END.                                                                                                              */
/*            ELSE                                                                                                              */
/*                MESSAGE "Error: No response from server" VIEW-AS ALERT-BOX ERROR.                                             */
/*                                                                                                                              */
/*        END.                                                                                                                  */
/*        CATCH e AS Progress.Lang.Error:                                                                                       */
/*            MESSAGE "Error: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.                                                      */
/*        END CATCH.                                                                                                            */
/*                                                                                                                              */
/*        FINALLY:                                                                                                              */
/*                                                                                                                              */
/*            IF VALID-OBJECT(oDataObj)  THEN DELETE OBJECT oDataObj NO-ERROR.                                                  */
/*            IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.                                                 */
/*            IF VALID-OBJECT(oParser)   THEN DELETE OBJECT oParser NO-ERROR.                                                   */
/*        END FINALLY.                                                                                                          */

RUN SaveCustomer.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-AddCity
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-AddCity Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-AddCity IN FRAME Dialog-Frame /* City */
DO:
        DEFINE VARIABLE oLocationSvc AS LocationServices NO-UNDO.
    
        lcCity = COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame.
    
        /* Clear ZIP combo box */
        COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = "".
    
        /* Load ZIP codes for selected city */
        IF lcCity <> ? AND lcCity <> "" THEN 
        DO:
            oLocationSvc = NEW LocationServices().
            COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = oLocationSvc:GetZIPCodesByCity(lcCity).
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-AddCountry
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-AddCountry Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-AddCountry IN FRAME Dialog-Frame /* Country */
DO:
        DEFINE VARIABLE oLocationSvc AS LocationServices NO-UNDO.
        lcCountry = COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame.
    
        COMBO-BOX-AddState:LIST-ITEMS IN FRAME Dialog-Frame = "".
        COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame = "".
        COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = "".
    
        IF lcCountry <> ? AND lcCountry <> "" THEN 
        DO:
            oLocationSvc = NEW LocationServices().
            COMBO-BOX-AddState:LIST-ITEMS IN FRAME Dialog-Frame = oLocationSvc:GetStatesByCountry(lcCountry).
        END.    
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME COMBO-BOX-AddState
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL COMBO-BOX-AddState Dialog-Frame
ON VALUE-CHANGED OF COMBO-BOX-AddState IN FRAME Dialog-Frame /* State */
DO:
        DEFINE VARIABLE oLocationSvc AS LocationServices NO-UNDO.
    
        lcState = COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame.
    
        /* Clear dependent combo boxes */
        COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame = "".
        COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = "".
    
        /* Load cities for selected state */
        IF lcState <> ? AND lcState <> "" THEN 
        DO:
            oLocationSvc = NEW LocationServices().
            COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame = oLocationSvc:GetCitiesByState(lcState).
        END.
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
    plSuccess = FALSE.
    oLocationSvc = NEW LocationServices().
    
    oCustomerSvc = NEW CustServices().
    /* Initialize combo boxes */
    COMBO-BOX-AddCountry:LIST-ITEMS IN FRAME Dialog-Frame = oLocationSvc:GetCountries().
    COMBO-BOX-AddState:LIST-ITEMS IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddMaritalStatus:LIST-ITEMS IN FRAME Dialog-Frame = "Single,Married,Divorced,Widowed".
    
    /* Initialize based on mode */
    IF pcMode = "UPDATE" THEN
    DO:
        RUN LoadCustData.
        FRAME Dialog-Frame:TITLE = "Update Customer".
        Btn_OK:LABEL IN FRAME Dialog-Frame = "Update Customer".
    END. 
    ELSE
    DO:
        RUN InitializeForAdd.
        FRAME Dialog-Frame:TITLE = "Add Customer".
        Btn_OK:LABEL IN FRAME Dialog-Frame = "Add Customer".
    END.
    
    
    /* Enable the frame */
    ENABLE ALL WITH FRAME Dialog-Frame.
    
    /* Wait for user action */
    WAIT-FOR GO OF FRAME Dialog-Frame OR WINDOW-CLOSE OF CURRENT-WINDOW.
    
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
  DISPLAY FILL-IN-AddFirstName FILL-IN-AddLastName FILL-IN-AddDOB 
          COMBO-BOX-AddMaritalStatus FILL-IN-AddPhone FILL-IN-AddEmail 
          FILL-IN-AddAddressLine1 FILL-IN-AddAddressLine2 COMBO-BOX-AddCountry 
          COMBO-BOX-AddState COMBO-BOX-AddCity COMBO-BOX-AddPostalCode 
      WITH FRAME Dialog-Frame.
  ENABLE RECT-5 RECT-6 FILL-IN-AddFirstName FILL-IN-AddLastName FILL-IN-AddDOB 
         COMBO-BOX-AddMaritalStatus FILL-IN-AddPhone FILL-IN-AddEmail 
         FILL-IN-AddAddressLine1 FILL-IN-AddAddressLine2 COMBO-BOX-AddCountry 
         COMBO-BOX-AddState COMBO-BOX-AddCity COMBO-BOX-AddPostalCode Btn_OK 
         Btn_Cancel 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE LoadCustData Dialog-Frame 
PROCEDURE LoadCustData :
/*------------------------------------------------------------------------------
          Purpose: Load customer data in UPDATE mode and populate all combo-boxes correctly
          Notes: Safely handles JSON parsing, numeric/date conversion, and cascading lists
        ------------------------------------------------------------------------------*/
    DO ON ERROR UNDO, LEAVE:

        /* Call your GetCustomer method */
        DEFINE VARIABLE lcResult AS LONGCHAR NO-UNDO.
        lcResult = oCustomerSvc:GetCustomer(INPUT piCustId).

        /* Parse JSON response safely */
        IF lcResult <> "" THEN 
        DO:

            DEFINE VARIABLE oParser   AS ObjectModelParser NO-UNDO.
            DEFINE VARIABLE oResponse AS JsonObject        NO-UNDO.

            oParser   = NEW ObjectModelParser().
            oResponse = CAST(oParser:Parse(lcResult), JsonObject).

            IF VALID-OBJECT(oResponse) THEN 
            DO:

                IF oResponse:GetCharacter("status") = "success" THEN 
                DO:

                    FILL-IN-AddFirstName:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("FirstName") THEN oResponse:GetCharacter("FirstName") ELSE "").
                    FILL-IN-AddLastName:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("LastName") THEN oResponse:GetCharacter("LastName") ELSE "").
                    FILL-IN-AddAddressLine1:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("Address1") THEN oResponse:GetCharacter("Address1") ELSE "").
                    FILL-IN-AddAddressLine2:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("Address2") THEN oResponse:GetCharacter("Address2") ELSE "").
                    FILL-IN-AddEmail:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("EmailID") THEN oResponse:GetCharacter("EmailID") ELSE "").

               
                    IF oResponse:Has("Phone") THEN 
                    DO:
                        DEFINE VARIABLE iPhone AS INTEGER NO-UNDO.
                        iPhone = oResponse:GetInteger("Phone") NO-ERROR.
                        IF ERROR-STATUS:ERROR THEN iPhone = 0.
                        FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame = STRING(iPhone).
                    END.
                   
                    IF oResponse:Has("DOB") THEN 
                    DO:
                        DEFINE VARIABLE dDOB AS DATE NO-UNDO.
                        dDOB = DATE(oResponse:GetCharacter("DOB")) NO-ERROR.
                        IF ERROR-STATUS:ERROR THEN dDOB = ?.
                        FILL-IN-AddDOB:SCREEN-VALUE IN FRAME Dialog-Frame = 
                            (IF dDOB <> ? THEN STRING(dDOB, "99/99/9999") ELSE "").
                    END.
                    ELSE FILL-IN-AddDOB:SCREEN-VALUE IN FRAME Dialog-Frame = "".

                    COMBO-BOX-AddMaritalStatus:SCREEN-VALUE IN FRAME Dialog-Frame =
                        (IF oResponse:Has("MaritalStatus") THEN oResponse:GetCharacter("MaritalStatus") ELSE "").

                   
                    COMBO-BOX-AddCountry:LIST-ITEMS IN FRAME Dialog-Frame = oLocationSvc:GetCountries().
                    COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame = 
                        (IF oResponse:Has("Country") THEN oResponse:GetCharacter("Country") ELSE "").

                    IF COMBO-BOX-AddCountry:SCREEN-VALUE <> "" THEN
                        COMBO-BOX-AddState:LIST-ITEMS IN FRAME Dialog-Frame =
                            oLocationSvc:GetStatesByCountry(COMBO-BOX-AddCountry:SCREEN-VALUE).
                    COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame =
                        (IF oResponse:Has("State") THEN oResponse:GetCharacter("State") ELSE "").

                    IF COMBO-BOX-AddState:SCREEN-VALUE <> "" THEN
                        COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame =
                            oLocationSvc:GetCitiesByState(COMBO-BOX-AddState:SCREEN-VALUE).
                    COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame =
                        (IF oResponse:Has("City") THEN oResponse:GetCharacter("City") ELSE "").

                    IF COMBO-BOX-AddCity:SCREEN-VALUE <> "" THEN
                        COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame =
                            oLocationSvc:GetZIPCodesByCity(COMBO-BOX-AddCity:SCREEN-VALUE).
                    COMBO-BOX-AddPostalCode:SCREEN-VALUE IN FRAME Dialog-Frame =
                        (IF oResponse:Has("ZIPCode") THEN oResponse:GetCharacter("ZIPCode") ELSE "").

                END. /* status = success */

                ELSE 
                DO:
                    MESSAGE (IF oResponse:Has("message") THEN oResponse:GetCharacter("message") 
                    ELSE "Error loading customer data") VIEW-AS ALERT-BOX ERROR.
                    APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
                END.

            END. /* valid object */
            ELSE 
            DO:
                MESSAGE "Error parsing customer data response" VIEW-AS ALERT-BOX ERROR.
                APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
            END.

        END. /* lcResult <> "" */
        ELSE 
        DO:
            MESSAGE "No response from server" VIEW-AS ALERT-BOX ERROR.
            APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
        END.

        CATCH e AS Progress.Lang.Error:
            MESSAGE "Error loading customer: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
            APPLY "WINDOW-CLOSE" TO CURRENT-WINDOW.
        END CATCH.
    END.
END PROCEDURE.


PROCEDURE InitializeForAdd:
    
    FILL-IN-AddFirstName:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddLastName:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddAddressLine1:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddAddressLine2:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddEmail:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    FILL-IN-AddDOB:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddMaritalStatus:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    
    /* Clear location combos */
    COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame = "".
    COMBO-BOX-AddPostalCode:SCREEN-VALUE IN FRAME Dialog-Frame = "".
END PROCEDURE.

PROCEDURE UpdateCascadingCombos:
    /* Update state combo based on selected country */
    IF COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame <> "" THEN
        COMBO-BOX-AddState:LIST-ITEMS IN FRAME Dialog-Frame = 
            oLocationSvc:GetStatesByCountry(COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame).
            
    /* Update city combo based on selected state */
    IF COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame <> "" THEN
        COMBO-BOX-AddCity:LIST-ITEMS IN FRAME Dialog-Frame = 
            oLocationSvc:GetCitiesByState(COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame).
            
    /* Update ZIP combo based on selected city */
    IF COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame <> "" THEN
        COMBO-BOX-AddPostalCode:LIST-ITEMS IN FRAME Dialog-Frame = 
            oLocationSvc:GetZIPCodesByCity(COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame).
END PROCEDURE.

PROCEDURE SaveCustomer :
    DEFINE VARIABLE lcResult   AS LONGCHAR          NO-UNDO.
    DEFINE VARIABLE cFirstName AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cLastName  AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cAddress1  AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cAddress2  AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cEmail     AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cPhone     AS INTEGER           NO-UNDO.
    DEFINE VARIABLE cDOB       AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cMarital   AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cCountry   AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cState     AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cCity      AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cZIP       AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE oParser    AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oResponse  AS JsonObject        NO-UNDO.
    DEFINE VARIABLE oDataObj   AS JsonObject        NO-UNDO.
    DEFINE VARIABLE cStatus    AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cErrorMsg  AS CHARACTER         NO-UNDO.
    DEFINE VARIABLE cCustIDStr AS CHARACTER         NO-UNDO.

    plSuccess = FALSE.  /* Initialize */

    DO ON ERROR UNDO, THROW:
   
        /* Get screen values */
        cFirstName = FILL-IN-AddFirstName:SCREEN-VALUE IN FRAME Dialog-Frame.
        cLastName  = FILL-IN-AddLastName:SCREEN-VALUE IN FRAME Dialog-Frame.
        cAddress1  = FILL-IN-AddAddressLine1:SCREEN-VALUE IN FRAME Dialog-Frame.
        cAddress2  = FILL-IN-AddAddressLine2:SCREEN-VALUE IN FRAME Dialog-Frame.
        cEmail     = FILL-IN-AddEmail:SCREEN-VALUE IN FRAME Dialog-Frame.
        cDOB       = FILL-IN-AddDOB:SCREEN-VALUE IN FRAME Dialog-Frame.
        cMarital   = COMBO-BOX-AddMaritalStatus:SCREEN-VALUE IN FRAME Dialog-Frame.
        cCountry   = COMBO-BOX-AddCountry:SCREEN-VALUE IN FRAME Dialog-Frame.
        cState     = COMBO-BOX-AddState:SCREEN-VALUE IN FRAME Dialog-Frame.
        cCity      = COMBO-BOX-AddCity:SCREEN-VALUE IN FRAME Dialog-Frame.
        cZIP       = COMBO-BOX-AddPostalCode:SCREEN-VALUE IN FRAME Dialog-Frame.

        IF FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame <> "" THEN 
        DO:
            cPhone = INTEGER(FILL-IN-AddPhone:SCREEN-VALUE IN FRAME Dialog-Frame).
            IF ERROR-STATUS:ERROR THEN 
            DO:
                MESSAGE "Invalid phone number format!" VIEW-AS ALERT-BOX ERROR.
                RETURN.
            END.
        END.

        IF cFirstName = "" THEN 
        DO:
            MESSAGE "First Name is required!" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        IF cLastName = "" THEN 
        DO:
            MESSAGE "Last Name is required!" VIEW-AS ALERT-BOX ERROR.
            RETURN.
        END.

        EMPTY TEMP-TABLE ttCustDetails.
        CREATE ttCustDetails.
        ttCustDetails.CustID = (IF pcMode = "UPDATE" THEN piCustId ELSE 0).

        ASSIGN
            ttCustDetails.FirstName     = cFirstName
            ttCustDetails.LastName      = cLastName
            ttCustDetails.Address1      = cAddress1
            ttCustDetails.Address2      = cAddress2
            ttCustDetails.EmailID       = cEmail
            ttCustDetails.MaritalStatus = cMarital
            ttCustDetails.Country       = cCountry
            ttCustDetails.Phone         = cPhone
            ttCustDetails.State         = cState
            ttCustDetails.City          = cCity
            ttCustDetails.ZIPCode       = cZIP.

        IF cDOB <> "" THEN
            ttCustDetails.DOB = DATE(cDOB) NO-ERROR.
        ELSE
            ttCustDetails.DOB = ?.

        IF pcMode = "ADD" THEN
            lcResult = oCustomerSvc:AddCustomer(INPUT TABLE ttCustDetails).
        ELSE
            lcResult = oCustomerSvc:UpdateCustomer(INPUT TABLE ttCustDetails, INPUT piCustId).

        IF lcResult <> "" THEN 
        DO:
            oParser   = NEW ObjectModelParser().
            oResponse = CAST(oParser:Parse(lcResult), JsonObject).

            IF VALID-OBJECT(oResponse) THEN 
            DO:
                IF oResponse:Has("data") THEN 
                DO:
                    oDataObj = oResponse:GetJsonObject("data").
                    cStatus = (IF oDataObj:Has("status") THEN oDataObj:GetCharacter("status") ELSE "").

                    IF cStatus = "success" THEN 
                    DO:
                        plSuccess = TRUE.  /* SET SUCCESS FLAG */
                        
                        IF pcMode = "ADD" THEN 
                        DO:
                            cCustIDStr = (IF oDataObj:Has("CustID") THEN STRING(oDataObj:GetInteger("CustID")) ELSE "").
                            MESSAGE "Customer added successfully! New Customer ID: " + cCustIDStr
                                VIEW-AS ALERT-BOX INFO.
                        END.
                        ELSE
                            MESSAGE "Customer updated successfully!" VIEW-AS ALERT-BOX INFO.

                        APPLY "GO" TO FRAME Dialog-Frame.
                    END.
                    ELSE 
                    DO:
                        cErrorMsg = "Unknown error occurred".
                        IF oDataObj:Has("message") THEN
                            cErrorMsg = oDataObj:GetCharacter("message").
                        ELSE IF oDataObj:Has("warning") THEN
                            cErrorMsg = oDataObj:GetCharacter("warning").

                        MESSAGE "Error: " + cErrorMsg VIEW-AS ALERT-BOX ERROR.
                    END.
                END.
                ELSE 
                DO:
                    cStatus = (IF oResponse:Has("status") THEN oResponse:GetCharacter("status") ELSE "").

                    IF cStatus = "success" THEN 
                    DO:
                        plSuccess = TRUE.  /* SET SUCCESS FLAG */
                        
                        IF pcMode = "ADD" THEN 
                        DO:
                            cCustIDStr = (IF oResponse:Has("CustID") THEN STRING(oResponse:GetInteger("CustID")) ELSE "").
                            MESSAGE "Customer added successfully! New Customer ID: " + cCustIDStr
                                VIEW-AS ALERT-BOX INFO.
                        END.
                        ELSE
                            MESSAGE "Customer updated successfully!" VIEW-AS ALERT-BOX INFO.

                        APPLY "GO" TO FRAME Dialog-Frame.
                    END.
                    ELSE 
                    DO:
                        cErrorMsg = "Unknown error occurred".
                        IF oResponse:Has("message") THEN
                            cErrorMsg = oResponse:GetCharacter("message").
                        ELSE IF oResponse:Has("warning") THEN
                            cErrorMsg = oResponse:GetCharacter("warning").

                        MESSAGE "Error: " + cErrorMsg VIEW-AS ALERT-BOX ERROR.
                    END.
                END.
            END.
            ELSE
                MESSAGE "Error: Invalid response from server" VIEW-AS ALERT-BOX ERROR.
        END.
        ELSE
            MESSAGE "Error: No response from server" VIEW-AS ALERT-BOX ERROR.

    END. 
    
    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error: " + e:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
    END CATCH.

    FINALLY:
        IF VALID-OBJECT(oDataObj)  THEN DELETE OBJECT oDataObj NO-ERROR.
        IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        IF VALID-OBJECT(oParser)   THEN DELETE OBJECT oParser NO-ERROR.
    END FINALLY.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

