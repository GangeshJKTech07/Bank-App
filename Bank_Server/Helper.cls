 
 /*------------------------------------------------------------------------
    File        : Helper
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Gangesh.chaurasiya
    Created     : Thu Sep 25 18:53:53 IST 2025
    Notes       : 
  ----------------------------------------------------------------------*/

USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS Helper:

    CONSTRUCTOR PUBLIC Helper():
        SUPER().
    END CONSTRUCTOR.

    /*------------------------------------------------------------------------
        Purpose : Extract a required JSON field.
                  Throws AppError if missing or empty.
        Returns : CHARACTER (caller can cast to INT/DECIMAL/DATE as needed).
    ------------------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER requireJsonField(
        INPUT oJson    AS JsonObject,
        INPUT cField   AS CHARACTER):

        DEFINE VARIABLE cValue AS CHARACTER NO-UNDO.

        IF NOT VALID-OBJECT(oJson) THEN
            UNDO, THROW NEW AppError("Input JSON object is invalid", 400).

        IF NOT oJson:Has(cField) THEN
            UNDO, THROW NEW AppError(
                SUBSTITUTE("Missing required field: &1", cField), 400).

        cValue = oJson:GetCharacter(cField).

        IF cValue = "" THEN
            UNDO, THROW NEW AppError(
                SUBSTITUTE("Field &1 cannot be empty", cField), 400).

        RETURN cValue.
    END METHOD.


END CLASS.