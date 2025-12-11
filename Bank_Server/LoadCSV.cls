 
 /*------------------------------------------------------------------------
    File        : LoadCSV
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Gangesh.chaurasiya
    Created     : Sun Sep 21 16:06:44 IST 2025
    Notes       : 
  ----------------------------------------------------------------------*/

USING Progress.Lang.*.

USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS LoadCSV: 



    METHOD PUBLIC JsonObject LoadCSVToDB():
        DEFINE VARIABLE lcLine     AS CHARACTER   NO-UNDO.
        DEFINE VARIABLE aFields    AS CHARACTER   EXTENT 7 NO-UNDO.
        DEFINE VARIABLE i          AS INTEGER     NO-UNDO.
        DEFINE VARIABLE liRow      AS INTEGER     NO-UNDO.
        DEFINE VARIABLE liSuccess  AS INTEGER     NO-UNDO.
        DEFINE VARIABLE liSkipped  AS INTEGER     NO-UNDO.
        DEFINE VARIABLE oResponse  AS JsonObject  NO-UNDO.
        DEFINE VARIABLE lInserted AS LOGICAL NO-UNDO.
        
        /* Hardcoded CSV path */
        DEFINE VARIABLE cFilePath AS CHARACTER NO-UNDO.
        cFilePath = "C:\Users\Gangesh.chaurasiya\Downloads\DummyLocationData.csv".

        oResponse = NEW JsonObject().

        /* Try opening CSV */
        INPUT FROM VALUE(cFilePath) .
        IF ERROR-STATUS:ERROR THEN DO:
            oResponse:Add("status", "error").
            oResponse:Add("message", "CSV file not found at " + cFilePath).
            RETURN oResponse.
        END.

        liRow = 0.
        liSuccess = 0.
        liSkipped = 0.

        REPEAT:
            IMPORT UNFORMATTED lcLine.
            IF lcLine = "" THEN NEXT.

            liRow = liRow + 1.
            IF liRow = 1 THEN NEXT.  /* Skip header row */

            /* Split line */
            DO i = 1 TO EXTENT(aFields):
                aFields[i] = TRIM(ENTRY(i, lcLine, ",")). 
            END.

            /* Protect each row */
            DO TRANSACTION ON ERROR UNDO, THROW:
//                DEFINE VARIABLE lInserted AS LOGICAL NO-UNDO.
                lInserted = FALSE.

                /* Insert Country */
                FIND FIRST Country WHERE Country.CountryCode = aFields[2] NO-LOCK NO-ERROR.
                IF NOT AVAILABLE Country THEN DO:
                    CREATE Country.
                    ASSIGN
                        Country.CountryName = aFields[1]
                        Country.CountryCode = aFields[2].
                   lInserted = TRUE.
                END.

                /* Insert State */
                FIND FIRST State WHERE State.StateCode = aFields[4] NO-LOCK NO-ERROR.
                IF NOT AVAILABLE State THEN DO:
                    CREATE State.
                    ASSIGN
                        State.StateName   = aFields[3]
                        State.StateCode   = aFields[4]
                        State.CountryCode = aFields[2].
                    lInserted = TRUE.
                END.

                /* Insert City */
                FIND FIRST City WHERE City.CityCode = aFields[6] NO-LOCK NO-ERROR.
                IF NOT AVAILABLE City THEN DO:
                    CREATE City.
                    ASSIGN
                        City.CityName  = aFields[5]
                        City.CityCode  = aFields[6]
                        City.StateCode = aFields[4].
                    lInserted = TRUE.
                END.

                /* Insert PostalCode */
                FIND FIRST PostalCode WHERE PostalCode.ZIPCode = aFields[7] NO-LOCK NO-ERROR.
                IF NOT AVAILABLE PostalCode THEN DO:
                    CREATE PostalCode.
                    ASSIGN
                        PostalCode.ZIPCode  = aFields[7]
                        PostalCode.CityCode = aFields[6].
                    lInserted = TRUE.
                END.

                IF lInserted THEN 
                    liSuccess = liSuccess + 1.
                ELSE 
                    liSkipped = liSkipped + 1.
            END. /* transaction */

        END. /* repeat */

        INPUT CLOSE.

        /* Build JSON response */
        oResponse:Add("status", "success").
        oResponse:Add("message", "CSV processed successfully").
        oResponse:Add("rowsRead", liRow - 1).    /* minus header */
        oResponse:Add("inserted", liSuccess).
        oResponse:Add("skipped", liSkipped).

        RETURN oResponse.

    END METHOD.



END CLASS.