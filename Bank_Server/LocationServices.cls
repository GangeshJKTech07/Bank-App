
/*/*------------------------------------------------------------------------                */
/*    File        : LocationServices                                                        */
/*    Purpose     :                                                                         */
/*    Syntax      :                                                                         */
/*    Description :                                                                         */
/*    Author(s)   : Gangesh.chaurasiya                                                      */
/*    Created     : Sun Sep 21 17:28:55 IST 2025                                            */
/*    Notes       :                                                                         */
/*  ----------------------------------------------------------------------*/                */
/*USING Progress.Lang.*.                                                                    */
/*USING Progress.Json.ObjectModel.*.                                                        */
/*                                                                                          */
/*BLOCK-LEVEL ON ERROR UNDO, THROW.                                                         */
/*                                                                                          */
/*CLASS LocationServices:                                                                   */
/*                                                                                          */
/*    DEFINE TEMP-TABLE ttLocation NO-UNDO                                                  */
/*        FIELD CountryName AS CHARACTER                                                    */
/*        FIELD StateName   AS CHARACTER                                                    */
/*        FIELD CityName    AS CHARACTER                                                    */
/*        FIELD ZIPCode     AS CHARACTER.                                                   */
/*                                                                                          */
/*    /*---------------------------------------------------------------                     */
/*     Method: FetchLocations                                                               */
/*     Returns all locations as JSON for the client                                         */
/*    ---------------------------------------------------------------*/                     */
/*    METHOD PUBLIC JsonObject FetchLocations():                                            */
/*                                                                                          */
/*        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.                                  */
/*        DEFINE VARIABLE oLocations AS JsonArray NO-UNDO.                                  */
/*        DEFINE VARIABLE oRow      AS JsonObject NO-UNDO.                                  */
/*                                                                                          */
/*        oResponse = NEW JsonObject().                                                     */
/*        oLocations = NEW JsonArray().                                                     */
/*                                                                                          */
/*        /* Clear temp-table - correct way */                                              */
/*        EMPTY TEMP-TABLE ttLocation.                                                      */
/*                                                                                          */
/*        /* Populate temp-table from DB */                                                 */
/*        FOR EACH Country NO-LOCK:                                                         */
/*            FOR EACH State WHERE State.CountryCode = Country.CountryCode NO-LOCK:         */
/*                FOR EACH City WHERE City.StateCode = State.StateCode NO-LOCK:             */
/*                    FOR EACH PostalCode WHERE PostalCode.CityCode = City.CityCode NO-LOCK:*/
/*                        CREATE ttLocation.                                                */
/*                        ASSIGN                                                            */
/*                            ttLocation.CountryName = Country.CountryName                  */
/*                            ttLocation.StateName   = State.StateName                      */
/*                            ttLocation.CityName    = City.CityName                        */
/*                            ttLocation.ZIPCode     = PostalCode.ZIPCode.                  */
/*                    END.                                                                  */
/*                END.                                                                      */
/*            END.                                                                          */
/*        END.                                                                              */
/*                                                                                          */
/*        /* Build JSON array for client */                                                 */
/*        FOR EACH ttLocation NO-LOCK:                                                      */
/*            oRow = NEW JsonObject().                                                      */
/*            oRow:Add("CountryName", ttLocation.CountryName).                              */
/*            oRow:Add("StateName", ttLocation.StateName).                                  */
/*            oRow:Add("CityName", ttLocation.CityName).                                    */
/*            oRow:Add("ZIPCode", ttLocation.ZIPCode).                                      */
/*            oLocations:Add(oRow).                                                         */
/*        END.                                                                              */
/*                                                                                          */
/*        /* Add the array to response with proper structure */                             */
/*        oResponse:Add("status", "success").                                               */
/*        oResponse:Add("data", oLocations).                                                */
/*        oResponse:Add("count", oLocations:Length).                                        */
/*                                                                                          */
/*        RETURN oResponse.                                                                 */
/*                                                                                          */
/*    END METHOD.                                                                           */
/*                                                                                          */
/*END CLASS.                                                                                */

   
USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS LocationServices: 

    /*---------------------------------------------------------------
     Method: GetCountries
     Returns: CHARACTER - Comma separated list of countries
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetCountries():
        
        DEFINE VARIABLE cCountryList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH Country NO-LOCK BY Country.CountryName:
            IF cCountryList = "" THEN
                cCountryList = Country.CountryName.
            ELSE
                cCountryList = cCountryList + "," + Country.CountryName.
        END.
        
        RETURN cCountryList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetStates
     Returns: CHARACTER - Comma separated list of states
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetStates():
        
        DEFINE VARIABLE cStateList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH State NO-LOCK BY State.StateName:
            IF cStateList = "" THEN
                cStateList = State.StateName.
            ELSE
                cStateList = cStateList + "," + State.StateName.
        END.
        
        RETURN cStateList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetStatesByCountry
     Input: pcCountryName - Country name to filter states
     Returns: CHARACTER - Comma separated list of states for country
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetStatesByCountry(INPUT pcCountryName AS CHARACTER):
        
        DEFINE VARIABLE cStateList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH Country WHERE Country.CountryName = pcCountryName NO-LOCK:
            FOR EACH State WHERE State.CountryCode = Country.CountryCode NO-LOCK BY State.StateName:
                IF cStateList = "" THEN
                    cStateList = State.StateName.
                ELSE
                    cStateList = cStateList + "," + State.StateName.
            END.
        END.
        
        RETURN cStateList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetCities
     Returns: CHARACTER - Comma separated list of all cities
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetCities():
        
        DEFINE VARIABLE cCityList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH City NO-LOCK BY City.CityName:
            IF cCityList = "" THEN
                cCityList = City.CityName.
            ELSE
                cCityList = cCityList + "," + City.CityName.
        END.
        
        RETURN cCityList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetCitiesByState
     Input: pcStateName - State name to filter cities
     Returns: CHARACTER - Comma separated list of cities for state
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetCitiesByState(INPUT pcStateName AS CHARACTER):
        
        DEFINE VARIABLE cCityList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH State WHERE State.StateName = pcStateName NO-LOCK:
            FOR EACH City WHERE City.StateCode = State.StateCode NO-LOCK BY City.CityName:
                IF cCityList = "" THEN
                    cCityList = City.CityName.
                ELSE
                    cCityList = cCityList + "," + City.CityName.
            END.
        END.
        
        RETURN cCityList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetZIPCodes
     Returns: CHARACTER - Comma separated list of all ZIP codes
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetZIPCodes():
        
        DEFINE VARIABLE cZIPList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH PostalCode NO-LOCK BY PostalCode.ZIPCode:
            IF cZIPList = "" THEN
                cZIPList = PostalCode.ZIPCode.
            ELSE
                cZIPList = cZIPList + "," + PostalCode.ZIPCode.
        END.
        
        RETURN cZIPList.
        
    END METHOD.

    /*---------------------------------------------------------------
     Method: GetZIPCodesByCity
     Input: pcCityName - City name to filter ZIP codes
     Returns: CHARACTER - Comma separated list of ZIP codes for city
    ---------------------------------------------------------------*/
    METHOD PUBLIC CHARACTER GetZIPCodesByCity(INPUT pcCityName AS CHARACTER):
        
        DEFINE VARIABLE cZIPList AS CHARACTER NO-UNDO INITIAL "".
        
        FOR EACH City WHERE City.CityName = pcCityName NO-LOCK:
            FOR EACH PostalCode WHERE PostalCode.CityCode = City.CityCode NO-LOCK BY PostalCode.ZIPCode:
                IF cZIPList = "" THEN
                    cZIPList = PostalCode.ZIPCode.
                ELSE
                    cZIPList = cZIPList + "," + PostalCode.ZIPCode.
            END.
        END.
        
        RETURN cZIPList.
        
    END METHOD.

END CLASS.