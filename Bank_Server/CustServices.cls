USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS CustServices:

    DEFINE VARIABLE oLogg  AS LogWriter NO-UNDO.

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

    CONSTRUCTOR PUBLIC CustServices():
        oLogg = NEW LogWriter().
        oLogg:WriteLog("CustServices class initialized").
    END CONSTRUCTOR.

 
    //ADD CUSTOMER
    
    
   METHOD PUBLIC LONGCHAR AddCustomer(INPUT TABLE ttCustDetails):
        DEFINE VARIABLE iNewCustID AS INTEGER    NO-UNDO.
        DEFINE VARIABLE oResponse  AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult   AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        oLogg:WriteLog("AddCustomer called").

        DO ON ERROR UNDO, THROW:
            FIND FIRST ttCustDetails NO-ERROR.
            IF NOT AVAILABLE ttCustDetails THEN
                UNDO, THROW NEW Progress.Lang.AppError("No customer data provided", 1).

            DO TRANSACTION ON ERROR UNDO, THROW:
                iNewCustID = NEXT-VALUE(CustID_Seq).

                CREATE CustomerDetail.
                ASSIGN
                    CustomerDetail.CustID        = iNewCustID
                    CustomerDetail.FirstName     = ttCustDetails.FirstName
                    CustomerDetail.LastName      = ttCustDetails.LastName
                    CustomerDetail.Address1      = ttCustDetails.Address1
                    CustomerDetail.Address2      = ttCustDetails.Address2
                    CustomerDetail.EmailID       = ttCustDetails.EmailID
                    CustomerDetail.Phone         = ttCustDetails.Phone
                    CustomerDetail.Mobile        = ttCustDetails.Mobile
                    CustomerDetail.DOB           = ttCustDetails.DOB
                    CustomerDetail.MaritalStatus = ttCustDetails.MaritalStatus
                    CustomerDetail.ZIPCode       = ttCustDetails.ZIPCode
                    CustomerDetail.City          = ttCustDetails.City
                    CustomerDetail.State         = ttCustDetails.State
                    CustomerDetail.Country       = ttCustDetails.Country.

                oLogg:WriteLog("Customer added successfully - CustID: " + STRING(iNewCustID)).
            END.

            // Success JSON 
            
            oResponse:Add("status", "success").
            oResponse:Add("CustID", iNewCustID).
            oResponse:Add("message", "Customer added successfully").
            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).

            RETURN lcResult.

        END.

        CATCH e AS Progress.Lang.Error:
            lcResult = oLogg:CreateErrorResponse(e:GetMessage(1), "", "AddCustomer").
            RETURN lcResult.
        END CATCH.

        FINALLY:
            IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        END FINALLY.
    END METHOD.



    // UPDATE CUSTOMER 
    
    METHOD PUBLIC LONGCHAR UpdateCustomer(INPUT TABLE ttCustDetails, INPUT iCustID AS INTEGER):
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        oLogg:WriteLog("UpdateCustomer called - CustID: " + STRING(iCustID)).

        DO ON ERROR UNDO, THROW:
            FIND CustomerDetail EXCLUSIVE-LOCK 
                WHERE CustomerDetail.CustID = iCustID NO-ERROR.
            IF NOT AVAILABLE CustomerDetail THEN
                UNDO, THROW NEW Progress.Lang.AppError("Customer not found", 1).

            FIND FIRST ttCustDetails NO-ERROR.
            IF NOT AVAILABLE ttCustDetails THEN
                UNDO, THROW NEW Progress.Lang.AppError("No data in ttCustDetails", 1).

            DO TRANSACTION ON ERROR UNDO, THROW:
                ASSIGN
                    CustomerDetail.FirstName     = ttCustDetails.FirstName
                    CustomerDetail.LastName      = ttCustDetails.LastName
                    CustomerDetail.Address1      = ttCustDetails.Address1
                    CustomerDetail.Address2      = ttCustDetails.Address2
                    CustomerDetail.EmailID       = ttCustDetails.EmailID
                    CustomerDetail.Phone         = ttCustDetails.Phone
                    CustomerDetail.Mobile        = ttCustDetails.Mobile
                    CustomerDetail.DOB           = ttCustDetails.DOB
                    CustomerDetail.MaritalStatus = ttCustDetails.MaritalStatus
                    CustomerDetail.ZIPCode       = ttCustDetails.ZIPCode
                    CustomerDetail.City          = ttCustDetails.City
                    CustomerDetail.State         = ttCustDetails.State
                    CustomerDetail.Country       = ttCustDetails.Country.

                oLogg:WriteLog("Customer updated successfully - CustID: " + STRING(iCustID)).
            END.

            oResponse:Add("status", "success").
            oResponse:Add("message", "Customer updated successfully").
            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).

            RETURN lcResult.

        END.

        CATCH e AS Progress.Lang.Error:
            lcResult = oLogg:CreateErrorResponse(e:GetMessage(1), "", "UpdateCustomer").
            RETURN lcResult.
        END CATCH.

        FINALLY:
            IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        END FINALLY.
    END METHOD.


    // DELETE CUSTOMER 
    
    
    METHOD PUBLIC LONGCHAR DeleteCustomer(INPUT iCustID AS INTEGER):
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        oLogg:WriteLog("DeleteCustomer called - CustID: " + STRING(iCustID)).

        IF iCustID <= 0 THEN
            RETURN oLogg:CreateErrorResponse("Invalid CustID provided", "", "DeleteCustomer").

        DO ON ERROR UNDO, THROW:
            DO TRANSACTION ON ERROR UNDO, THROW:
                FIND CustomerDetail EXCLUSIVE-LOCK 
                    WHERE CustomerDetail.CustID = iCustID NO-ERROR.
                IF NOT AVAILABLE CustomerDetail THEN
                    UNDO, THROW NEW Progress.Lang.AppError("Customer not found", 1).

                FOR EACH CustomerAccounts EXCLUSIVE-LOCK WHERE CustomerAccounts.CustID = iCustID:
                    DELETE CustomerAccounts.
                END.

                DELETE CustomerDetail.
                oLogg:WriteLog("Customer deleted successfully - CustID: " + STRING(iCustID)).
            END.

            oResponse:Add("status", "success").
            oResponse:Add("Cust Id:",iCustID).
            oResponse:Add("message", "Customer deleted successfully").
            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).

            RETURN lcResult.
        END.

        CATCH e AS Progress.Lang.Error:
            lcResult = oLogg:CreateErrorResponse(e:GetMessage(1), "", "DeleteCustomer").
            RETURN lcResult.
        END CATCH.

        FINALLY:
            IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        END FINALLY.
    END METHOD.


    // GET CUSTOMER 
    
    
    METHOD PUBLIC LONGCHAR GetCustomer(INPUT piCustID AS INTEGER):
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE oAccArray AS JsonArray  NO-UNDO.
        DEFINE VARIABLE oAccJson  AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        oLogg:WriteLog("GetCustomer method called for CustID: " + STRING(piCustID)).

        DO ON ERROR UNDO, THROW:
            IF piCustID <= 0 THEN DO:
            oLogg:WriteLog("Invalid CustID: " + STRING(piCustID)).
            UNDO, THROW NEW Progress.Lang.AppError("Invalid Customer ID", 1001).
        END.
            
            FIND CustomerDetail NO-LOCK WHERE CustomerDetail.CustID = piCustID NO-ERROR.
            IF NOT AVAILABLE CustomerDetail THEN 
            DO:
                oLogg:WriteLog("Customer not found - CustID: " + STRING(piCustID)).
                UNDO, THROW NEW Progress.Lang.AppError("Customer not found", 1).
            END.

            oResponse:Add("status", "success").
            oResponse:Add("CustID", CustomerDetail.CustID).
            oResponse:Add("FirstName", CustomerDetail.FirstName).
            oResponse:Add("LastName", CustomerDetail.LastName).
            oResponse:Add("Address1", CustomerDetail.Address1).
            oResponse:Add("Address2", CustomerDetail.Address2).
            oResponse:Add("EmailID", CustomerDetail.EmailID).
            oResponse:Add("Phone", CustomerDetail.Phone).
            oResponse:Add("Mobile", CustomerDetail.Mobile).
            oResponse:Add("DOB", STRING(CustomerDetail.DOB)).
            oResponse:Add("MaritalStatus", CustomerDetail.MaritalStatus).
            oResponse:Add("ZIPCode", CustomerDetail.ZIPCode).
            oResponse:Add("City", CustomerDetail.City).
            oResponse:Add("State", CustomerDetail.State).
            oResponse:Add("Country", CustomerDetail.Country).

            oAccArray = NEW JsonArray().
            FOR EACH CustomerAccounts NO-LOCK WHERE CustomerAccounts.CustID = piCustID:
                FIND AccountType NO-LOCK WHERE AccountType.AccountTypeID = CustomerAccounts.AccountTypeID NO-ERROR.
                oAccJson = NEW JsonObject().
                oAccJson:Add("AccNum", CustomerAccounts.AcctNum).
                IF AVAILABLE AccountType THEN
                    oAccJson:Add("AccType", AccountType.AccountType).
                ELSE
                    oAccJson:Add("AccType", "Unknown").
                oAccArray:Add(oAccJson).
            END.

            oResponse:Add("Accounts", oAccArray).
            oLogg:WriteLog("Customer data retrieved successfully - CustID: " + STRING(piCustID)).

            oResponse:Write(lcResult).
              oLogg:CreateSuccessResponse(lcResult).
            
            RETURN lcResult.

        END.
   
        CATCH e AS Progress.Lang.Error:
            lcResult = oLogg:CreateErrorResponse(e:GetMessage(1), "", "GetCustomer").
            RETURN lcResult.
        END CATCH.
         FINALLY:
            IF VALID-OBJECT(oAccArray) THEN DELETE OBJECT oAccArray NO-ERROR.
            IF VALID-OBJECT(oResponse) THEN DELETE OBJECT oResponse NO-ERROR.
        END FINALLY.
    END METHOD.


    DESTRUCTOR PUBLIC CustServices():
        oLogg:WriteLog("CustServices class destroyed").
        DELETE OBJECT oLogg NO-ERROR.
    END DESTRUCTOR.

END CLASS.
