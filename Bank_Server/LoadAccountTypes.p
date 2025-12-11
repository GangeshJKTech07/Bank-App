/*------------------------------------------------------------------------
    File        : LoadAccountTypes.p
    Purpose     : Load Account Types from CSV file into AccountType table
    Notes       : Trigger-safe version. Skips duplicates automatically.
------------------------------------------------------------------------*/

BLOCK-LEVEL ON ERROR UNDO, THROW.

/* Variables */
DEFINE VARIABLE lcFileContent   AS LONGCHAR   NO-UNDO.
DEFINE VARIABLE cLine           AS CHARACTER  NO-UNDO.
DEFINE VARIABLE iLineNum        AS INTEGER    NO-UNDO.
DEFINE VARIABLE iAccountTypeId  AS INTEGER    NO-UNDO.
DEFINE VARIABLE cAccountType    AS CHARACTER  NO-UNDO.
DEFINE VARIABLE cAccSubType     AS CHARACTER  NO-UNDO.
DEFINE VARIABLE iRecordsCreated AS INTEGER    NO-UNDO INITIAL 0.
DEFINE VARIABLE iTotalLines     AS INTEGER    NO-UNDO.
DEFINE VARIABLE lShowData       AS LOGICAL    NO-UNDO.

/* Hardcoded file path */
DEFINE VARIABLE cFilePath AS CHARACTER NO-UNDO 
    INITIAL "C:\Users\Gangesh.chaurasiya\Downloads\AccountTypes.csv".

/* Check if file exists */
FILE-INFO:FILE-NAME = cFilePath.
IF FILE-INFO:FULL-PATHNAME = ? THEN DO:
    MESSAGE "File not found: " + cFilePath VIEW-AS ALERT-BOX ERROR.
    RETURN.
END.

/* Load file into LONGCHAR */
COPY-LOB FROM FILE cFilePath TO lcFileContent.

/* Count lines */
iTotalLines = NUM-ENTRIES(lcFileContent, "~n").

IF iTotalLines <= 1 THEN DO:
    MESSAGE "CSV file is empty or has no data rows." VIEW-AS ALERT-BOX WARNING.
    RETURN.
END.

/* Loop through each line starting from line 2 (skip header) */
DO iLineNum = 2 TO iTotalLines:
    cLine = TRIM(ENTRY(iLineNum, lcFileContent, "~n")).

    IF cLine = "" OR cLine = ? THEN NEXT.

    /* Parse fields */
    iAccountTypeId = INTEGER(TRIM(ENTRY(1, cLine, ","), '"')).
    cAccountType   = TRIM(ENTRY(2, cLine, ","), '"').
    cAccSubType    = TRIM(ENTRY(3, cLine, ","), '"').

    /* Skip invalid rows */
    IF iAccountTypeId = 0 OR cAccountType = "" OR cAccSubType = "" THEN NEXT.

    /* Attempt to CREATE record inside its own transaction */
    DO TRANSACTION ON ERROR UNDO:
        CREATE AccountType.
        ASSIGN
            AccountType.AccountTypeId = iAccountTypeId
            AccountType.AccountType   = cAccountType
            AccountType.AccSubType    = cAccSubType.
        iRecordsCreated = iRecordsCreated + 1.
    END. /* If duplicate exists, CREATE fails silently and transaction undoes */
END.

/* Confirmation */
MESSAGE STRING(iRecordsCreated) + " records inserted into AccountType table from " + cFilePath
    VIEW-AS ALERT-BOX INFO.

/* Optional: Show data */
MESSAGE "Would you like to see the loaded account types?" VIEW-AS ALERT-BOX QUESTION 
    BUTTONS YES-NO UPDATE lShowData.


IF lShowData THEN DO:
    FOR EACH AccountType:
        MESSAGE "ID: " + STRING(AccountType.AccountTypeId) + 
                ", Type: " + AccountType.AccountType + 
                ", SubType: " + AccountType.AccSubType
            VIEW-AS ALERT-BOX INFO.
END.
END.
