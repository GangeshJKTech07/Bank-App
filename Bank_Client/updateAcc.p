
/*------------------------------------------------------------------------
    File        : updateAcc.p
    Purpose     : 

    Syntax      :

    Description : 

    Author(s)   : Gangesh.chaurasiya
    Created     : Sun Sep 28 18:02:33 IST 2025
    Notes       :
  ----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.
USING Progress.Json.ObjectModel.JsonElement.*.
BLOCK-LEVEL ON ERROR UNDO, THROW.

/* ********************  Preprocessor Definitions  ******************** */


/* ***************************  Main Block  *************************** */
DEFINE INPUT  PARAMETER oInput   AS JsonObject NO-UNDO.
    DEFINE OUTPUT PARAMETER lUpdated AS LOGICAL    NO-UNDO.

    DEFINE VARIABLE oServer AS AccountServices NO-UNDO.

    DO ON ERROR UNDO, THROW:
        /* Create server object */
        oServer = NEW AccountServices().

        /* Call updateAccount */
        lUpdated = oServer:updateAccount(oInput).

        /* Cleanup */
        DELETE OBJECT oServer NO-ERROR.
        
    CATCH e AS Progress.Lang.Error:
        MESSAGE "Error while updating account: " e:GetMessage(1)
            VIEW-AS ALERT-BOX ERROR BUTTONS OK.
        lUpdated = FALSE.
    END CATCH.
    END.