/*------------------------------------------------------------------------
    File        : AccountServices
    Purpose     : JSON-driven account management with transactions & logging via LogWriter
    Author(s)   : Gangesh Chaurasiya
-------------------------------------------------------------------------*/

USING Progress.Lang.*.
USING Progress.Json.ObjectModel.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS AccountServices:

    DEFINE VARIABLE oLogger AS LogWriter NO-UNDO.

    CONSTRUCTOR PUBLIC AccountServices():
        oLogger = NEW LogWriter().
        oLogger:WriteLog("AccountServices class initialized").
    END CONSTRUCTOR.

    /* Check if a customer exists */
    METHOD PUBLIC LOGICAL customerExists(INPUT piCustId AS INTEGER):
        DEFINE VARIABLE lExists AS LOGICAL NO-UNDO INITIAL FALSE.
        DO ON ERROR UNDO, THROW:
            FIND FIRST CustomerDetail NO-LOCK
                WHERE CustomerDetail.CustId = piCustId NO-ERROR.
            lExists = AVAILABLE CustomerDetail.
            
            IF lExists THEN
                oLogger:WriteLog("Customer exists - CustID: " + STRING(piCustId)).
            ELSE
                oLogger:WriteLog("Customer not found - CustID: " + STRING(piCustId)).
                
            RETURN lExists.
        END.
        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in customerExists for CustID " + STRING(piCustId), "", "customerExists").
            UNDO, THROW e.
        END CATCH.
    END METHOD.

    /* =============== CREATE ACCOUNT =============== */
    METHOD PUBLIC INTEGER createAccount(INPUT oInput AS JsonObject):
        DEFINE VARIABLE iAccNum  AS INTEGER   NO-UNDO INITIAL -1.
        DEFINE VARIABLE cAccType AS CHARACTER NO-UNDO.
        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("createAccount - Start").
            IF NOT oInput:Has("AccountType") THEN
                UNDO, THROW NEW Progress.Lang.AppError("createAccount - Missing AccountType field").
            cAccType = oInput:GetCharacter("AccountType").
            oLogger:WriteLog("createAccount - Type: " + cAccType).
            CASE cAccType:
                WHEN "SAVING" THEN 
                    iAccNum = createSavingAccount(oInput).
                WHEN "LOAN"   THEN 
                    iAccNum = createLoanAccount(oInput).
                OTHERWISE 
                UNDO,THROW NEW Progress.Lang.AppError("createAccount - Invalid AccountType: " + cAccType).
            END CASE.
            oLogger:WriteLog("createAccount - Success, AcctNum=" + STRING(iAccNum)).
            RETURN iAccNum.
        END.
        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("createAccount - " + e:GetMessage(1), "", "createAccount").
            UNDO, THROW e.
        END CATCH.
    END METHOD.


    /* =============== CREATE LOAN ACCOUNT =============== */
    METHOD PUBLIC INTEGER createLoanAccount(INPUT oInput AS JsonObject):
        DEFINE VARIABLE iAccNum      AS INTEGER    NO-UNDO INITIAL -1.
        DEFINE VARIABLE iCustId      AS INTEGER    NO-UNDO.
        DEFINE VARIABLE iAccTypeId   AS INTEGER    NO-UNDO.
        DEFINE VARIABLE cBranchCode  AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE loanDur      AS INTEGER    NO-UNDO.
        DEFINE VARIABLE totLoanAmt   AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE roi          AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE emiid        AS INTEGER    NO-UNDO.
        DEFINE VARIABLE principalAmt AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE lcResult     AS LONGCHAR   NO-UNDO.
        DEFINE VARIABLE oResponse    AS JsonObject NO-UNDO.

        oResponse = NEW JsonObject().

        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("createLoanAccount - Start").

            /* Validate required fields */
            IF NOT oInput:Has("CustId") OR
                NOT oInput:Has("AccountType") OR
                NOT oInput:Has("BranchCode") OR
                NOT oInput:Has("LoanDuration") OR 
                NOT oInput:Has("LoanAmount") OR
                NOT oInput:Has("RateOfInterest") THEN
                UNDO, THROW NEW Progress.Lang.AppError("Missing required fields for loan account").

            iCustId      = oInput:GetInteger("CustId").
            cBranchCode  = oInput:GetCharacter("BranchCode").
            loanDur      = oInput:GetInteger("LoanDuration").
            principalAmt = oInput:GetDecimal("LoanAmount").
            roi          = oInput:GetDecimal("RateOfInterest").

            /* Calculate total loan amount with interest */
            totLoanAmt = principalAmt + (principalAmt * roi * loanDur / 100).

            /* Check if customer exists */
            IF NOT customerExists(iCustId) THEN
                UNDO, THROW NEW Progress.Lang.AppError("Customer not found - CustID: " + STRING(iCustId)).

            /* Get AccountTypeID */
            FIND FIRST AccountType NO-LOCK 
                WHERE AccountType.AccountType = oInput:GetCharacter("AccountType") NO-ERROR.
            IF NOT AVAILABLE AccountType THEN
                UNDO, THROW NEW Progress.Lang.AppError("Invalid AccountType").

            iAccTypeId = AccountType.AccountTypeID.

            /* Create account records */
            DO TRANSACTION ON ERROR UNDO, THROW:
                iAccNum = NEXT-VALUE(AccNumSeq).
                emiid   = NEXT-VALUE(Seq_EMIID).

                CREATE CustomerAccounts.
                ASSIGN
                    CustomerAccounts.CustID        = iCustId
                    CustomerAccounts.AccountTypeId = iAccTypeId
                    CustomerAccounts.AcctNum       = iAccNum.

                CREATE LoanAccountDetail.
                ASSIGN
                    LoanAccountDetail.AcctNum         = iAccNum
                    LoanAccountDetail.BranchCode      = cBranchCode
                    LoanAccountDetail.LoanDuration    = loanDur
                    LoanAccountDetail.PrincipalAmnt   = principalAmt
                    LoanAccountDetail.RateOfInterest  = roi
                    LoanAccountDetail.BalanceAmount   = totLoanAmt
                    LoanAccountDetail.EMIID           = emiid
                    LoanAccountDetail.TotalLoanAmount = totLoanAmt.

                /* Build JSON response for success */
                oResponse:Add("status", "success").
                oResponse:Add("AcctNum", iAccNum).
                oResponse:Add("CustId", iCustId).
                oResponse:Add("AccountType", "LOAN").
                oResponse:Add("PrincipalAmt", principalAmt).
                oResponse:Add("TotalLoanAmount", totLoanAmt).
                oResponse:Add("LoanDuration", loanDur).
                oResponse:Add("RateOfInterest", roi).

                oResponse:Write(lcResult, TRUE, "UTF-8").
                oLogger:CreateSuccessResponse(lcResult).
                oLogger:WriteLog("Loan account created - AcctNum: " + STRING(iAccNum)).

            END.

            RETURN iAccNum.

        END.
        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in createLoanAccount: " + e:GetMessage(1), "", "createLoanAccount").
            UNDO, THROW e.
        END CATCH.
    END METHOD.


    /* =============== CREATE SAVING ACCOUNT =============== */
    METHOD PUBLIC INTEGER createSavingAccount(INPUT oInput AS JsonObject):
        DEFINE VARIABLE iAccNum         AS INTEGER    NO-UNDO INITIAL -1.
        DEFINE VARIABLE iCustId         AS INTEGER    NO-UNDO.
        DEFINE VARIABLE iAccTypeId      AS INTEGER    NO-UNDO.
        DEFINE VARIABLE cBranchCode     AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE dTransferLimit  AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE cAccountSubType AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE lcResult        AS LONGCHAR   NO-UNDO.
        DEFINE VARIABLE oResponse       AS JsonObject NO-UNDO.

        oResponse = NEW JsonObject().

        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("createSavingAccount - Start").

            /* Validate required fields */
            IF NOT oInput:Has("CustId") OR
                NOT oInput:Has("AccountType") OR
                NOT oInput:Has("BranchCode") THEN
                UNDO, THROW NEW Progress.Lang.AppError("Missing required fields for saving account").

            iCustId         = oInput:GetInteger("CustId").
            cBranchCode     = oInput:GetCharacter("BranchCode").
            cAccountSubType = oInput:GetCharacter("AccountSubType").

            /* Check if customer exists */
            IF NOT customerExists(iCustId) THEN
                UNDO, THROW NEW Progress.Lang.AppError("Customer not found - CustID: " + STRING(iCustId)).

            /* Get AccountTypeID */
            FIND FIRST AccountType NO-LOCK 
                WHERE AccountType.AccSubType = cAccountSubType NO-ERROR.
            IF NOT AVAILABLE AccountType THEN
                UNDO, THROW NEW Progress.Lang.AppError("Invalid AccountSubType: " + cAccountSubType).

            iAccTypeId = AccountType.AccountTypeID.
            dTransferLimit = IF oInput:Has("TransferLimit") THEN oInput:GetDecimal("TransferLimit") ELSE 0.

            /* Create account records */
            DO TRANSACTION ON ERROR UNDO, THROW:
                iAccNum = NEXT-VALUE(AccNumSeq).

                CREATE CustomerAccounts.
                ASSIGN
                    CustomerAccounts.CustID        = iCustId
                    CustomerAccounts.AccountTypeId = iAccTypeId
                    CustomerAccounts.AcctNum       = iAccNum.

                CREATE SavingAccountDetail.
                ASSIGN
                    SavingAccountDetail.AcctNum         = iAccNum
                    SavingAccountDetail.BranchCode      = cBranchCode
                    SavingAccountDetail.TransferLimit   = dTransferLimit
                    SavingAccountDetail.SavingAccTypeId = iAccTypeId
                    SavingAccountDetail.Balance         = 0.

                /* Build JSON response for success */
                oResponse:Add("status", "success").
                oResponse:Add("AcctNum", iAccNum).
                oResponse:Add("CustId", iCustId).
                oResponse:Add("AccountType", "SAVING").
                oResponse:Add("AccountSubType", cAccountSubType).
                oResponse:Add("TransferLimit", dTransferLimit).

                oResponse:Write(lcResult, TRUE, "UTF-8").
                oLogger:CreateSuccessResponse(lcResult).
                oLogger:WriteLog("Saving account created - AcctNum: " + STRING(iAccNum)).

            END.

            RETURN iAccNum.

        END.
        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in createSavingAccount: " + e:GetMessage(1), "", "createSavingAccount").
            UNDO, THROW e.
        END CATCH.
    END METHOD.


    METHOD PUBLIC LOGICAL updateAccount(INPUT oInput AS JsonObject):
     
        DEFINE VARIABLE cAccType AS CHARACTER NO-UNDO.
        DEFINE VARIABLE iAccNum  AS INTEGER   NO-UNDO.
        DEFINE VARIABLE lUpdated AS LOGICAL   NO-UNDO INITIAL FALSE.
        
        DO ON ERROR UNDO, THROW:
            
            oLogger:WriteLog("updateAccount - Start").
            IF NOT oInput:Has("AccountType") OR NOT oInput:Has("AcctNum") THEN
                UNDO,  THROW NEW Progress.Lang.AppError("updateAccount - Missing AccountType or AcctNum").
         
            cAccType = oInput:GetCharacter("AccountType").
            iAccNum  = oInput:GetInteger("AcctNum").
            
            CASE cAccType:
                WHEN "SAVING" OR 
                WHEN  "SAVINGS" THEN 
                    lUpdated = updateSavingAccount(oInput, iAccNum).
                WHEN "LOAN" THEN 
                    lUpdated = updateLoanAccount(oInput, iAccNum).
                OTHERWISE 
                UNDO,THROW NEW Progress.Lang.AppError("updateAccount - Unknown AccountType: " + cAccType).
            END CASE.
            
            IF lUpdated THEN
                oLogger:WriteLog("updateAccount - Success").
            ELSE
                oLogger:WriteLog("updateAccount - No changes made").
            
        END.
        RETURN lUpdated.
        
        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in updateLoanAccount: " + e:GetMessage(1), "", "updateLoanAccount").
            UNDO,  THROW e.
        END CATCH.
        
    END METHOD.
    
    
    METHOD PUBLIC LOGICAL updateLoanAccount(INPUT oInput AS JsonObject, INPUT iAccNum AS INTEGER):
        DEFINE VARIABLE cBranchCode  AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE totLoanAmt   AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE principalAmt AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE roi          AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE loanDur      AS INTEGER    NO-UNDO.
        DEFINE VARIABLE oldTotalLoan AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE paidAmount   AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE lHasChanges  AS LOGICAL    NO-UNDO INITIAL FALSE.
        DEFINE VARIABLE oResponse    AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult     AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().

        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("updateLoanAccount - AcctNum: " + STRING(iAccNum)).

            DO TRANSACTION ON ERROR UNDO, THROW:
                FIND LoanAccountDetail EXCLUSIVE-LOCK
                    WHERE LoanAccountDetail.AcctNum = iAccNum NO-ERROR.

                IF NOT AVAILABLE LoanAccountDetail THEN
                    UNDO, THROW NEW Progress.Lang.AppError("Loan account not found - AcctNum: " + STRING(iAccNum)).

                oldTotalLoan = LoanAccountDetail.TotalLoanAmount.
                paidAmount = oldTotalLoan - LoanAccountDetail.BalanceAmount.

                principalAmt = LoanAccountDetail.PrincipalAmnt.
                roi = LoanAccountDetail.RateOfInterest.
                loanDur = LoanAccountDetail.LoanDuration.

                IF oInput:Has("BranchCode") AND oInput:GetCharacter("BranchCode") <> "" THEN 
                DO:
                    cBranchCode = oInput:GetCharacter("BranchCode").
                    IF LoanAccountDetail.BranchCode <> cBranchCode THEN 
                    DO:
                        LoanAccountDetail.BranchCode = cBranchCode.
                        lHasChanges = TRUE.
                    END.
                END.

                IF oInput:Has("RateOfInterest") THEN 
                DO:
                    roi = oInput:GetDecimal("RateOfInterest").
                    IF roi > 0 AND LoanAccountDetail.RateOfInterest <> roi THEN 
                    DO:
                        LoanAccountDetail.RateOfInterest = roi.
                        lHasChanges = TRUE.
                    END.
                END.

                IF oInput:Has("LoanAmount") THEN 
                DO:
                    principalAmt = oInput:GetDecimal("LoanAmount").
                    IF principalAmt > 0 AND LoanAccountDetail.PrincipalAmnt <> principalAmt THEN 
                    DO:
                        LoanAccountDetail.PrincipalAmnt = principalAmt.
                        lHasChanges = TRUE.
                    END.
                END.

                IF oInput:Has("LoanDuration") THEN 
                DO:
                    loanDur = oInput:GetInteger("LoanDuration").
                    IF loanDur > 0 AND LoanAccountDetail.LoanDuration <> loanDur THEN 
                    DO:
                        LoanAccountDetail.LoanDuration = loanDur.
                        lHasChanges = TRUE.
                    END.
                END.

                IF lHasChanges THEN 
                DO:
                    totLoanAmt = principalAmt + (principalAmt * roi * loanDur / 100).
                    LoanAccountDetail.TotalLoanAmount = totLoanAmt.
                    LoanAccountDetail.BalanceAmount = totLoanAmt - paidAmount.

                    oLogger:WriteLog("Loan account updated - AcctNum: " + STRING(iAccNum)).
                END.

            END.

            /* Success response */
            oResponse:Add("status", "success").
            oResponse:Add("AcctNum", iAccNum).
            oResponse:Add("Updated", lHasChanges).
            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogger:CreateSuccessResponse(lcResult).

            RETURN lHasChanges.

        END.

        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in updateLoanAccount: " + e:GetMessage(1), "", "updateLoanAccount").
            UNDO, THROW e.
        END CATCH.
    END METHOD.


    METHOD PUBLIC LOGICAL updateSavingAccount(INPUT oInput AS JsonObject, INPUT iAccNum AS INTEGER):
        DEFINE VARIABLE cBranchCode    AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE dTransferLimit AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE lHasChanges    AS LOGICAL    NO-UNDO INITIAL FALSE.
        DEFINE VARIABLE oResponse      AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult       AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().

        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("updateSavingAccount - AcctNum: " + STRING(iAccNum)).

            DO TRANSACTION ON ERROR UNDO, THROW:
                FIND SavingAccountDetail EXCLUSIVE-LOCK
                    WHERE SavingAccountDetail.AcctNum = iAccNum NO-ERROR.

                IF NOT AVAILABLE SavingAccountDetail THEN
                    UNDO, THROW NEW Progress.Lang.AppError("Saving account not found - AcctNum: " + STRING(iAccNum)).

                IF oInput:Has("BranchCode") AND oInput:GetCharacter("BranchCode") <> "" THEN 
                DO:
                    cBranchCode = oInput:GetCharacter("BranchCode").
                    IF SavingAccountDetail.BranchCode <> cBranchCode THEN 
                    DO:
                        SavingAccountDetail.BranchCode = cBranchCode.
                        lHasChanges = TRUE.
                    END.
                END.

                IF oInput:Has("TransferLimit") THEN 
                DO:
                    dTransferLimit = oInput:GetDecimal("TransferLimit").
                    IF dTransferLimit > 0 AND SavingAccountDetail.TransferLimit <> dTransferLimit THEN 
                    DO:
                        SavingAccountDetail.TransferLimit = dTransferLimit.
                        lHasChanges = TRUE.
                    END.
                END.

                IF lHasChanges THEN
                    oLogger:WriteLog("Saving account updated - AcctNum: " + STRING(iAccNum)).

            END.

            /* Success response */
            oResponse:Add("status", "success").
            oResponse:Add("AcctNum", iAccNum).
            oResponse:Add("Updated", lHasChanges).
            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogger:CreateSuccessResponse(lcResult).

            RETURN lHasChanges.

        END.

        CATCH e AS Progress.Lang.Error:
            oLogger:CreateErrorResponse("Error in updateSavingAccount: " + e:GetMessage(1), "", "updateSavingAccount").
            UNDO, THROW e.
        END CATCH.
    END METHOD.

    METHOD PUBLIC LONGCHAR getAccountDetails(INPUT iAcctNum AS INTEGER):
        DEFINE VARIABLE oResponse    AS JsonObject NO-UNDO.
        DEFINE VARIABLE cAccountType AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE lcResult     AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("getAccountDetails - AcctNum: " + STRING(iAcctNum)).

            IF iAcctNum <= 0 THEN
                UNDO, THROW NEW Progress.Lang.AppError("Invalid Account Number").

            FIND FIRST CustomerAccounts NO-LOCK
                WHERE CustomerAccounts.AcctNum = iAcctNum NO-ERROR.

            IF NOT AVAILABLE CustomerAccounts THEN
                UNDO, THROW NEW Progress.Lang.AppError("Account not found - AcctNum: " + STRING(iAcctNum)).

            FIND FIRST AccountType NO-LOCK
                WHERE AccountType.AccountTypeID = CustomerAccounts.AccountTypeId NO-ERROR.

            IF NOT AVAILABLE AccountType THEN
                UNDO, THROW NEW Progress.Lang.AppError("AccountType not found").

            cAccountType = AccountType.AccountType.

            /* Build JSON response */
            oResponse:Add("status", "success").
            oResponse:Add("AcctNum", iAcctNum).
            oResponse:Add("CustId", CustomerAccounts.CustID).
            oResponse:Add("AccountType", cAccountType).
            oResponse:Add("AccountSubType", AccountType.AccSubType).

            CASE cAccountType:
                WHEN "Saving" THEN 
                    DO:
                        FIND FIRST SavingAccountDetail NO-LOCK
                            WHERE SavingAccountDetail.AcctNum = iAcctNum NO-ERROR.
                        IF AVAILABLE SavingAccountDetail THEN 
                        DO:
                       // oResponse:Add("status", "success").   
                            oResponse:Add("BranchCode", SavingAccountDetail.BranchCode).
                            oResponse:Add("TransferLimit", SavingAccountDetail.TransferLimit).
                            oResponse:Add("Balance", SavingAccountDetail.Balance).
                        END.
                    END.
                WHEN "Loan" THEN 
                    DO:
                        FIND FIRST LoanAccountDetail NO-LOCK
                            WHERE LoanAccountDetail.AcctNum = iAcctNum NO-ERROR.
                        IF AVAILABLE LoanAccountDetail THEN 
                        DO:
                            oResponse:Add("BranchCode", LoanAccountDetail.BranchCode).
                            oResponse:Add("RateOfInterest", LoanAccountDetail.RateOfInterest).
                            oResponse:Add("TotalLoanAmount", LoanAccountDetail.TotalLoanAmount).
                            oResponse:Add("LoanDuration", LoanAccountDetail.LoanDuration).
                            oResponse:Add("BalanceAmount", LoanAccountDetail.BalanceAmount).
                            oResponse:Add("PrincipalAmt", LoanAccountDetail.PrincipalAmnt).
                        END.
                    END.
            END CASE.

            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogger:CreateSuccessResponse(lcResult).

            RETURN lcResult.

        END.

        CATCH e AS Progress.Lang.Error:
            lcResult = oLogger:CreateErrorResponse(e:GetMessage(1), "", "getAccountDetails").
            RETURN lcResult.
        END CATCH.
    END METHOD.


    METHOD PUBLIC LONGCHAR deleteAccounts(INPUT iCustId AS INTEGER, INPUT cAcctList AS CHARACTER):
        DEFINE VARIABLE cAcctNum  AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE iAcctNum  AS INTEGER    NO-UNDO.
        DEFINE VARIABLE cAccType  AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE i         AS INTEGER    NO-UNDO.
        DEFINE VARIABLE iNumAccts AS INTEGER    NO-UNDO.
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oResponse = NEW JsonObject().
        DO ON ERROR UNDO, THROW:
            oLogger:WriteLog("deleteAccounts - CustID: " + STRING(iCustId) + ", Accounts: " + cAcctList).

            iNumAccts = NUM-ENTRIES(cAcctList).
            IF iNumAccts = 0 THEN
                UNDO, THROW NEW Progress.Lang.AppError("No accounts specified for deletion").

            DO TRANSACTION ON ERROR UNDO, THROW:
                DO i = 1 TO iNumAccts:
                    cAcctNum = ENTRY(i, cAcctList).
                    iAcctNum = INTEGER(cAcctNum) NO-ERROR.

                    IF ERROR-STATUS:ERROR OR iAcctNum <= 0 THEN
                        UNDO, THROW NEW Progress.Lang.AppError("Invalid account number: " + cAcctNum).

                    FIND FIRST CustomerAccounts EXCLUSIVE-LOCK
                        WHERE CustomerAccounts.AcctNum = iAcctNum
                        AND CustomerAccounts.CustID  = iCustId NO-ERROR.

                    IF NOT AVAILABLE CustomerAccounts THEN
                        UNDO, THROW NEW Progress.Lang.AppError("Account not found or does not belong to customer - AcctNum: " + STRING(iAcctNum)).

                    FIND FIRST AccountType NO-LOCK
                        WHERE AccountType.AccountTypeID = CustomerAccounts.AccountTypeId NO-ERROR.

                    IF AVAILABLE AccountType THEN 
                        cAccType = AccountType.AccountType.

                    CASE cAccType:
                        WHEN "Saving" THEN 
                            DO:
                                FIND FIRST SavingAccountDetail EXCLUSIVE-LOCK
                                    WHERE SavingAccountDetail.AcctNum = iAcctNum NO-ERROR.
                                IF AVAILABLE SavingAccountDetail THEN DELETE SavingAccountDetail.
                            END.
                        WHEN "Loan" THEN 
                            DO:
                                FIND FIRST LoanAccountDetail EXCLUSIVE-LOCK
                                    WHERE LoanAccountDetail.AcctNum = iAcctNum NO-ERROR.
                                IF AVAILABLE LoanAccountDetail THEN DELETE LoanAccountDetail.
                            END.
                    END CASE.

                    DELETE CustomerAccounts.
                    oLogger:WriteLog("Account deleted - AcctNum: " + STRING(iAcctNum) + ", Type: " + cAccType).
                END.
            END.

            oResponse:Add("status", "success").
            oResponse:Add("message", STRING(iNumAccts) + " account(s) deleted successfully").
            oResponse:Add("deletedCount", iNumAccts).
            oResponse:Write(lcResult, TRUE, "UTF-8").

            oLogger:CreateSuccessResponse(lcResult).

            RETURN lcResult.

        END.

        CATCH e AS Progress.Lang.Error:
            lcResult = oLogger:CreateErrorResponse(e:GetMessage(1), "", "deleteAccounts").
            RETURN lcResult.
        END CATCH.
    END METHOD.


    /* Destructor */
    DESTRUCTOR PUBLIC AccountServices():
        oLogger:WriteLog("AccountServices class destroyed").
        DELETE OBJECT oLogger NO-ERROR.
    END DESTRUCTOR.

END CLASS.
