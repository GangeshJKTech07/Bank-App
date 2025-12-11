 
 /*------------------------------------------------------------------------
    File        : LogWriter
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Gangesh.chaurasiya
    Created     : Thu Oct 09 22:37:25 IST 2025
    Notes       : 
  ----------------------------------------------------------------------*/

 
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
 
BLOCK-LEVEL ON ERROR UNDO, THROW.
 
CLASS LogWriter:
    /* Private variables */
    DEFINE PRIVATE VARIABLE cLogFilePath AS CHARACTER NO-UNDO INITIAL "C:\Users\Gangesh.chaurasiya\Progress\Developer Studio 12.8\workspace\Bank_Server\logs\application.log".
    /* Constructor */
    CONSTRUCTOR PUBLIC LogWriter():
        /* Create Logs directory if it doesn't exist */
        OS-CREATE-DIR VALUE("Logs") NO-ERROR.
    END CONSTRUCTOR.
   
   
     METHOD PUBLIC LONGCHAR CreateSuccessResponse(INPUT pcData AS LONGCHAR):
    DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
    DEFINE VARIABLE oError AS JsonObject NO-UNDO.
    DEFINE VARIABLE oDataParser AS ObjectModelParser NO-UNDO.
    DEFINE VARIABLE oDataJson AS JsonObject NO-UNDO.
    DEFINE VARIABLE lcResponse AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE cTimestamp AS CHARACTER NO-UNDO.
    /* Create response structure */
    oResponse = NEW JsonObject().
    oResponse:Add("response_type", "success").
    /* Create empty error object */
    oError = NEW JsonObject().
    oError:Add("error_msg", "").
    oError:Add("error_line", "").
    oError:Add("error_program", "").
    oResponse:Add("error", oError).
    /* Parse and add data */
    IF pcData <> "" AND pcData <> ? THEN DO:
        oDataParser = NEW ObjectModelParser().
        oDataJson = CAST(oDataParser:Parse(pcData), JsonObject).
        oResponse:Add("data", oDataJson).
        DELETE OBJECT oDataParser NO-ERROR.
    END.
    ELSE DO:
        /* Add empty data object if no data provided */
        oDataJson = NEW JsonObject().
        oResponse:Add("data", oDataJson).
    END.
    /* Convert to LONGCHAR with FORMATTED output (pretty print) */
    oResponse:Write(lcResponse, TRUE).  /* TRUE = formatted/pretty print */
    /* Write to log file with formatted JSON */
    cTimestamp = STRING(NOW, "99/99/9999 HH:MM:SS").
    OUTPUT TO VALUE(cLogFilePath) APPEND.
    PUT UNFORMATTED "[" + cTimestamp + "] [INFO]: " SKIP.
    OUTPUT CLOSE.
    /* Append LONGCHAR content using COPY-LOB */
    COPY-LOB FROM lcResponse TO FILE cLogFilePath APPEND.
    OUTPUT TO VALUE(cLogFilePath) APPEND.
    PUT UNFORMATTED SKIP "----------------------------------------" SKIP.
    OUTPUT CLOSE.
    /* Cleanup */
    DELETE OBJECT oResponse NO-ERROR.
    DELETE OBJECT oError NO-ERROR.
    DELETE OBJECT oDataJson NO-ERROR.
    RETURN lcResponse.
END METHOD.
 

METHOD PUBLIC LONGCHAR CreateErrorResponse(
    INPUT pcErrorMsg AS CHARACTER,
    INPUT pcErrorLine AS CHARACTER,
    INPUT pcErrorProgram AS CHARACTER):
    DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
    DEFINE VARIABLE oError AS JsonObject NO-UNDO.
    DEFINE VARIABLE oData AS JsonObject NO-UNDO.
    DEFINE VARIABLE lcResponse AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE cTimestamp AS CHARACTER NO-UNDO.
    /* Create response structure */
    oResponse = NEW JsonObject().
    oResponse:Add("response_type", "error").
    /* Create error object with details */
    oError = NEW JsonObject().
    oError:Add("error_msg", IF pcErrorMsg = ? THEN "" ELSE pcErrorMsg).
    oError:Add("error_line", IF pcErrorLine = ? THEN "" ELSE pcErrorLine).
    oError:Add("error_program", IF pcErrorProgram = ? THEN "" ELSE pcErrorProgram).
    oResponse:Add("error", oError).
    /* Create empty data object */
    oData = NEW JsonObject().
    oResponse:Add("data", oData).
    /* Convert to LONGCHAR with FORMATTED output (pretty print) */
    oResponse:Write(lcResponse, TRUE).  /* TRUE = formatted/pretty print */
    /* Write to log file with formatted JSON */
    cTimestamp = STRING(NOW, "99/99/9999 HH:MM:SS").
    OUTPUT TO VALUE(cLogFilePath) APPEND.
    PUT UNFORMATTED "[" + cTimestamp + "] [ERROR]: " SKIP.
    OUTPUT CLOSE.
    /* Append LONGCHAR content using COPY-LOB */
    COPY-LOB FROM lcResponse TO FILE cLogFilePath APPEND.
    OUTPUT TO VALUE(cLogFilePath) APPEND.
    PUT UNFORMATTED SKIP "----------------------------------------" SKIP.
    OUTPUT CLOSE.
    /* Cleanup */
    DELETE OBJECT oResponse NO-ERROR.
    DELETE OBJECT oError NO-ERROR.
    DELETE OBJECT oData NO-ERROR.
    RETURN lcResponse.
END METHOD.
  
  
    METHOD PUBLIC VOID WriteLog(INPUT pcMessage AS CHARACTER):
        DEFINE VARIABLE cTimestamp AS CHARACTER NO-UNDO.
        cTimestamp = STRING(NOW, "99/99/9999 HH:MM:SS").
        OUTPUT TO VALUE(cLogFilePath) APPEND.
        PUT UNFORMATTED "[" + cTimestamp + "] [INFO]: " + pcMessage SKIP.
        OUTPUT CLOSE.
    END METHOD.
 

END CLASS.