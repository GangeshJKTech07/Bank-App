
/*------------------------------------------------------------------------
    File        : LoadCSVRunner.p
    Purpose     : 

    Syntax      :

    Description : 

    Author(s)   : Gangesh.chaurasiya
    Created     : Sun Sep 21 16:39:31 IST 2025
    Notes       :
  ----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
USING LoadCSV.*.

USING Progress.Lang.*.

USING Progress.Json.ObjectModel.*.
BLOCK-LEVEL ON ERROR UNDO, THROW.

/* ********************  Preprocessor Definitions  ******************** */


/* ***************************  Main Block  *************************** */
/* RunLoadCSV.p */


DEFINE VARIABLE oCSV AS LoadCSV NO-UNDO.
DEFINE VARIABLE oResp AS JsonObject NO-UNDO.

oCSV = NEW LoadCSV().
oResp = oCSV:LoadCSVToDB().

MESSAGE oResp:GetCharacter("message") SKIP
        "Rows Read:" oResp:GetInteger("rowsRead") SKIP
        "Inserted:" oResp:GetInteger("inserted") SKIP
        "Skipped:" oResp:GetInteger("skipped")
    VIEW-AS ALERT-BOX INFO BUTTONS OK.
