USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS AccountTypeServices:

    CONSTRUCTOR PUBLIC AccountTypeServices():
    END CONSTRUCTOR.

    /* Fetch all distinct Account Types as JSON */
    METHOD PUBLIC JsonObject getAccountTypes():
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcTypeList AS LONGCHAR NO-UNDO.
        DEFINE VARIABLE oArr AS JsonArray NO-UNDO.
        DEFINE VARIABLE oObj AS JsonObject NO-UNDO.
        DEFINE VARIABLE cLastType AS CHARACTER NO-UNDO.

        oResponse = NEW JsonObject().
        oArr = NEW JsonArray().

        FOR EACH AccountType NO-LOCK:
            IF cLastType <> AccountType.AccountType THEN DO:
                oObj = NEW JsonObject().
                oObj:Add("Type", AccountType.AccountType).
                oArr:Add(oObj).
                cLastType = AccountType.AccountType.
            END.
        END.

        oResponse:Add("status", "success").
        oResponse:Add("AccountTypes", oArr).

        RETURN oResponse.
    END METHOD.

    /* Fetch SubTypes for a given AccountType as JSON */
    METHOD PUBLIC JsonObject getSubTypes (INPUT pcAccType AS CHARACTER):
    DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
    DEFINE VARIABLE oArray    AS JsonArray  NO-UNDO.
    DEFINE VARIABLE oItem     AS JsonObject NO-UNDO.

    oResponse = NEW JsonObject().
    oArray    = NEW JsonArray().

    /* Fetch subtypes for the selected main type */
    FOR EACH AccountType NO-LOCK
        WHERE AccountType.AccountType = pcAccType:

        oItem = NEW JsonObject().
        oItem:Add("SubTypeId", AccountType.AccountTypeId).
        oItem:Add("SubType",   AccountType.AccSubType).

        oArray:Add(oItem).
    END.

    IF oArray:Length > 0 THEN DO:
        oResponse:Add("status", "success").
        oResponse:Add("SubTypes", oArray).
    END.
    ELSE DO:
        oResponse:Add("status", "error").
        oResponse:Add("message", "No subtypes found for " + pcAccType).
    END.

    RETURN oResponse.
END METHOD.


END CLASS.
