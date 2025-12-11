USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS AdvSrch:
    
    DEFINE VARIABLE oLogg AS LogWriter NO-UNDO.    
    /* Constructor */
    CONSTRUCTOR PUBLIC AdvSrch ().
        oLogg = NEW LogWriter().
        oLogg:WriteLog("TxnServices class initialized").
    END CONSTRUCTOR.
    
    METHOD PUBLIC LONGCHAR searchCustomers(
        INPUT pcFirstName AS CHARACTER,
        INPUT pcLastName AS CHARACTER,
        INPUT pcMobile AS CHARACTER,
        INPUT pcEmail AS CHARACTER):
            
        DEFINE VARIABLE oResponse       AS JsonObject NO-UNDO.
        DEFINE VARIABLE oDataArray      AS JsonArray  NO-UNDO.
        DEFINE VARIABLE oCustomerObject AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult        AS LONGCHAR   NO-UNDO.
        DEFINE VARIABLE iCount          AS INTEGER    NO-UNDO INITIAL 0.
        DEFINE VARIABLE lMatch          AS LOGICAL    NO-UNDO.
        DEFINE VARIABLE CResult         AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE cErrorMsg       AS CHARACTER  NO-UNDO.
        
        DO ON ERROR UNDO, THROW:
            /* Check if at least one search criteria is provided */
            IF (pcFirstName = "" OR pcFirstName = ?) AND 
                (pcLastName = "" OR pcLastName = ?) AND 
                (pcMobile = "" OR pcMobile = ?) AND 
                (pcEmail = "" OR pcEmail = ?) THEN 
            DO:
                cErrorMsg = "Please provide at least one search criteria".
                RETURN oLogg:createErrorResponse("Please provide at least one search criteria", "", "searchCustomers").
            END.
            /* Check database connection */
            IF NOT CONNECTED("Bank_DB") THEN 
            DO:
                cErrorMsg = "Database not connected".
                RETURN oLogg:createErrorResponse("Database not connected", "", "searchCustomers").
            END.
            
            /* Create response objects */
            oResponse = NEW JsonObject().
            oDataArray = NEW JsonArray().
            
            /* Search customers */
            FOR EACH Bank_DB.CustomerDetail NO-LOCK:
                lMatch = FALSE.
                /* Simple text matching - no CAPS needed */
                IF pcFirstName <> "" AND pcFirstName <> ? THEN 
                DO:
                    IF CustomerDetail.FirstName <> ? AND 
               INDEX(CustomerDetail.FirstName, pcFirstName) > 0 THEN
                        lMatch = TRUE.
                END.
                IF pcLastName <> "" AND pcLastName <> ? THEN 
                DO:
                    IF CustomerDetail.LastName <> ? AND 
               INDEX(CustomerDetail.LastName, pcLastName) > 0 THEN
                        lMatch = TRUE.
                END.
                IF pcMobile <> "" AND pcMobile <> ? THEN 
                DO:
                    IF CustomerDetail.Mobile <> ? AND 
               INDEX(STRING(CustomerDetail.Mobile), pcMobile) > 0 THEN
                        lMatch = TRUE.
                END.
                IF pcEmail <> "" AND pcEmail <> ? THEN 
                DO:
                    IF CustomerDetail.EmailId <> ? AND 
               INDEX(CustomerDetail.EmailId, pcEmail) > 0 THEN
                        lMatch = TRUE.
                END.
                /* If customer matches, add to results */
                IF lMatch THEN 
                DO:
                    oCustomerObject = NEW JsonObject().
                    oCustomerObject:Add("CustID", CustomerDetail.CustId).
                    oCustomerObject:Add("FirstName", IF CustomerDetail.FirstName = ? THEN "" ELSE CustomerDetail.FirstName).
                    oCustomerObject:Add("LastName", IF CustomerDetail.LastName = ? THEN "" ELSE CustomerDetail.LastName).
                    oCustomerObject:Add("EmailId", IF CustomerDetail.EmailId = ? THEN "" ELSE CustomerDetail.EmailId).
                    oCustomerObject:Add("Mobile", IF CustomerDetail.Mobile = ? THEN "" ELSE STRING(CustomerDetail.Mobile)).
                    oCustomerObject:Add("City", IF CustomerDetail.City = ? THEN "" ELSE CustomerDetail.City).
                    oCustomerObject:Add("State", IF CustomerDetail.State = ? THEN "" ELSE CustomerDetail.State).
                    oCustomerObject:Add("Country", IF CustomerDetail.Country = ? THEN "" ELSE CustomerDetail.Country).
                    oCustomerObject:Add("DOB", IF CustomerDetail.DOB = ? THEN "" ELSE STRING(CustomerDetail.DOB, "99/99/9999")).
                    oCustomerObject:Add("MaritalStatus", IF CustomerDetail.MaritalStatus = ? THEN "" ELSE CustomerDetail.MaritalStatus).
                    oCustomerObject:Add("Address1", IF CustomerDetail.Address1 = ? THEN "" ELSE CustomerDetail.Address1).
                    oCustomerObject:Add("Address2", IF CustomerDetail.Address2 = ? THEN "" ELSE CustomerDetail.Address2).
                    oCustomerObject:Add("ZIPCode", IF CustomerDetail.ZIPCode = ? THEN "" ELSE CustomerDetail.ZIPCode).
                    oDataArray:Add(oCustomerObject).
                    iCount = iCount + 1.
                
                END.
            END.
            /* Build response */
            oResponse:Add("response_type", "success").
            oResponse:Add("total_records", iCount).
            oResponse:Add("data", oDataArray).
            IF iCount = 0 THEN 
            DO:
                oResponse:Add("message", "No customers found").
            END.
            ELSE 
            DO:
                oResponse:Add("message", STRING(iCount) + " customers found").
            END.
   
            oResponse:Write(lcResult, TRUE).
            oLogg:CreateSuccessResponse(lcResult).
  
            RETURN lcResult.
        END.
        CATCH e AS Progress.Lang.Error:
            cErrorMsg = "Error searching customers: " + e:GetMessage(1).
            oLogg:WriteLog("ERROR in searchCustomers: " + cErrorMsg).
            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "searchCustomers").
        END CATCH.
        FINALLY:
        IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        IF VALID-OBJECT(oDataArray) THEN DELETE OBJECT oDataArray NO-ERROR.
        END FINALLY.
    END METHOD.
    
  
    
END CLASS.