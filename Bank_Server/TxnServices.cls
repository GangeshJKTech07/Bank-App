/*------------------------------------------------------------------------
    File        : TxnServices
    Purpose     : Transaction services with LogWriter integration
    Author(s)   : Gangesh.chaurasiya
    Created     : Wed Oct 01 11:30:41 IST 2025
  ----------------------------------------------------------------------*/

USING Progress.Lang.*.
USING Progress.Json.ObjectModel.ObjectModelParser.
USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS TxnServices: 

    DEFINE VARIABLE oLogg AS LogWriter NO-UNDO.

    DEFINE TEMP-TABLE ttTransaction NO-UNDO
        FIELD TxnId          AS INTEGER
        FIELD AcctNum        AS INTEGER
        FIELD TxnType        AS CHARACTER  /* "DEPOSIT" or "WITHDRAW" */
        FIELD DepositAmount  AS DECIMAL
        FIELD WithdrawAmount AS DECIMAL
        FIELD TxnDate        AS DATE
        FIELD TxnDetail      AS CHARACTER
        FIELD Balance        AS DECIMAL.

    CONSTRUCTOR PUBLIC TxnServices():
        SUPER().
        oLogg = NEW LogWriter().
        oLogg:WriteLog("TxnServices class initialized").
    END CONSTRUCTOR.
 
                                                                                                                    
    METHOD LONGCHAR saveTransaction(INPUT TABLE ttTransaction):
        DEFINE VARIABLE oDataObj        AS JsonObject NO-UNDO.
        DEFINE VARIABLE cErrorMsg       AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE dCurrentBalance AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE dNewBalance     AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE cTxnType        AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE lcResult        AS LONGCHAR   NO-UNDO.

        oDataObj = NEW JsonObject().
        oLogg:WriteLog("saveTransaction called").

        DO ON ERROR UNDO, THROW:
         
            FIND FIRST ttTransaction NO-ERROR.
            IF NOT AVAILABLE ttTransaction THEN 
            DO:
                cErrorMsg = "No transaction data provided".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveTransaction").
            END.

            cTxnType = ttTransaction.TxnType.
            oLogg:WriteLog("Processing " + cTxnType + " transaction for AccNum: " + STRING(ttTransaction.AcctNum)).

            DO TRANSACTION ON ERROR UNDO, THROW:
            
                FIND FIRST Bank_DB.SavingAccountDetail WHERE
                    Bank_DB.SavingAccountDetail.AcctNum = ttTransaction.AcctNum 
                    EXCLUSIVE-LOCK NO-ERROR.

                IF NOT AVAILABLE Bank_DB.SavingAccountDetail THEN 
                DO:
                    cErrorMsg = "Account " + STRING(ttTransaction.AcctNum) + " not found".
                    oLogg:WriteLog("ERROR: " + cErrorMsg).
                    RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveTransaction").
                END.

                /* Get current balance */
                dCurrentBalance = Bank_DB.SavingAccountDetail.Balance.

                /* Calculate new balance based on transaction type */
                IF cTxnType = "DEPOSIT" THEN 
                DO:
                    dNewBalance = dCurrentBalance + ttTransaction.DepositAmount.
                END.
                ELSE IF cTxnType = "WITHDRAW" THEN 
                    DO:
                        /* Check if sufficient balance for withdrawal */
                        IF dCurrentBalance < ttTransaction.WithdrawAmount THEN 
                        DO:
                            cErrorMsg = "Insufficient balance. Current balance: " + 
                                STRING(dCurrentBalance) + 
                                ", Withdrawal amount: " + 
                                STRING(ttTransaction.WithdrawAmount).
                            oLogg:WriteLog("ERROR: " + cErrorMsg).
                            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveTransaction").
                        END.
                        dNewBalance = dCurrentBalance - ttTransaction.WithdrawAmount.
                    END.
                    ELSE 
                    DO:
                        cErrorMsg = "Invalid transaction type: " + cTxnType.
                        oLogg:WriteLog("ERROR: " + cErrorMsg).
                        RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveTransaction").
                    END.

                /* Update account balance */
                ASSIGN 
                    Bank_DB.SavingAccountDetail.Balance = dNewBalance.

                CREATE Bank_DB.SavingAccountTxnHistory.
                ASSIGN
                    Bank_DB.SavingAccountTxnHistory.TxnId          = ttTransaction.TxnId
                    Bank_DB.SavingAccountTxnHistory.AcctNum        = ttTransaction.AcctNum
                    Bank_DB.SavingAccountTxnHistory.DepositAmount  = ttTransaction.DepositAmount
                    Bank_DB.SavingAccountTxnHistory.WithdrawAmount = ttTransaction.WithdrawAmount
                    Bank_DB.SavingAccountTxnHistory.TxnDate        = ttTransaction.TxnDate
                    Bank_DB.SavingAccountTxnHistory.TxnDetail      = ttTransaction.TxnDetail
                    Bank_DB.SavingAccountTxnHistory.Balance        = dNewBalance
                    Bank_DB.SavingAccountTxnHistory.TxnType        = cTxnType.

                /* Build success response */
                oDataObj:Add("status", "success").
                oDataObj:Add("message", cTxnType + " transaction completed successfully!").
                oDataObj:Add("transaction_id", ttTransaction.TxnId).
                oDataObj:Add("transaction_type", cTxnType).
                oDataObj:Add("account_number", STRING(ttTransaction.AcctNum)).
                
                IF cTxnType = "DEPOSIT" THEN
                    oDataObj:Add("amount", STRING(ttTransaction.DepositAmount)).
                ELSE
                    oDataObj:Add("amount", STRING(ttTransaction.WithdrawAmount)).
                
                oDataObj:Add("previous_balance", STRING(dCurrentBalance)).
                oDataObj:Add("new_balance", STRING(dNewBalance)).
                oDataObj:Add("transaction_date", STRING(ttTransaction.TxnDate)).
                oDataObj:Add("source", ttTransaction.TxnDetail).

                oDataObj:Write(lcResult, TRUE, "UTF-8").
                oLogg:CreateSuccessResponse(lcResult).
                oLogg:WriteLog("SUCCESS: Transaction saved - TxnID: " + STRING(ttTransaction.TxnId) + 
                    ", Type: " + cTxnType + ", Amount: " + 
                    (IF cTxnType = "DEPOSIT" THEN STRING(ttTransaction.DepositAmount) ELSE STRING(ttTransaction.WithdrawAmount))).
                
                RETURN lcResult.
            END. 
        END.

        CATCH e AS Progress.Lang.Error:
            cErrorMsg = "Error saving transaction: " + e:GetMessage(1).
            oLogg:WriteLog("ERROR in saveTransaction: " + cErrorMsg).
            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveTransaction").
        END CATCH.
        
        FINALLY:
            IF VALID-OBJECT(oDataObj) THEN DELETE OBJECT oDataObj NO-ERROR.
        END FINALLY.
    END METHOD.
  
  
  
    METHOD LONGCHAR getTransactionHistoryFiltered(INPUT iAccNum AS INTEGER, 
        INPUT cFilterType AS CHARACTER):
        DEFINE VARIABLE oDataObj  AS JsonObject NO-UNDO.
        DEFINE VARIABLE oTxnArray AS JsonArray  NO-UNDO.
        DEFINE VARIABLE oTxnObj   AS JsonObject NO-UNDO.
        DEFINE VARIABLE cErrorMsg AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE iTxnCount AS INTEGER    NO-UNDO INITIAL 0.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oDataObj = NEW JsonObject().
        oTxnArray = NEW JsonArray().
        oLogg:WriteLog("getTransactionHistoryFiltered called - AccNum: " + STRING(iAccNum) + ", Filter: " + cFilterType).

        DO ON ERROR UNDO, THROW:
            /* Verify account exists */
            FIND FIRST Bank_DB.SavingAccountDetail WHERE
                Bank_DB.SavingAccountDetail.AcctNum = iAccNum NO-LOCK NO-ERROR.
            
            IF NOT AVAILABLE Bank_DB.SavingAccountDetail THEN 
            DO:
                cErrorMsg = "Account Number " + STRING(iAccNum) + " not found".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "getTransactionHistoryFiltered").
            END.

            /* Get transaction history based on filter type */
            FOR EACH Bank_DB.SavingAccountTxnHistory WHERE
                Bank_DB.SavingAccountTxnHistory.AcctNum = iAccNum 
                NO-LOCK BY Bank_DB.SavingAccountTxnHistory.TxnDate:
                
                /* Apply filter logic */
                IF cFilterType = "DEPOSIT" AND Bank_DB.SavingAccountTxnHistory.DepositAmount <= 0 THEN
                    NEXT.
                
                IF cFilterType = "WITHDRAW" AND Bank_DB.SavingAccountTxnHistory.WithdrawAmount <= 0 THEN
                    NEXT.
                
                /* If filter is "ALL" or empty, show all records */
                
                oTxnObj = NEW JsonObject().
                
                /* Add transaction details */
                oTxnObj:Add("txn_id", STRING(Bank_DB.SavingAccountTxnHistory.TxnId)).
                oTxnObj:Add("txn_date", STRING(Bank_DB.SavingAccountTxnHistory.TxnDate)).
                oTxnObj:Add("account_number", STRING(Bank_DB.SavingAccountTxnHistory.AcctNum)).
                oTxnObj:Add("txn_detail", Bank_DB.SavingAccountTxnHistory.TxnDetail).
                
                /* Only show relevant amount based on filter */
                IF cFilterType = "DEPOSIT" THEN 
                DO:
                    oTxnObj:Add("withdraw_amount", "0.00").
                    oTxnObj:Add("deposit_amount", STRING(Bank_DB.SavingAccountTxnHistory.DepositAmount)).
                END.
                ELSE IF cFilterType = "WITHDRAW" THEN 
                    DO:
                        oTxnObj:Add("withdraw_amount", STRING(Bank_DB.SavingAccountTxnHistory.WithdrawAmount)).
                        oTxnObj:Add("deposit_amount", "0.00").
                    END.
                    ELSE 
                    DO:
                        /* Show both for "ALL" filter */
                        oTxnObj:Add("withdraw_amount", STRING(Bank_DB.SavingAccountTxnHistory.WithdrawAmount)).
                        oTxnObj:Add("deposit_amount", STRING(Bank_DB.SavingAccountTxnHistory.DepositAmount)).
                    END.
                
                oTxnObj:Add("balance", STRING(Bank_DB.SavingAccountTxnHistory.Balance)).
                
                /* Determine transaction type */
                IF Bank_DB.SavingAccountTxnHistory.DepositAmount > 0 THEN
                    oTxnObj:Add("txn_type", "DEPOSIT").
                ELSE IF Bank_DB.SavingAccountTxnHistory.WithdrawAmount > 0 THEN
                        oTxnObj:Add("txn_type", "WITHDRAW").
                    ELSE
                        oTxnObj:Add("txn_type", "OTHER").
                
                oTxnArray:Add(oTxnObj).
                iTxnCount = iTxnCount + 1.
            END.

            oDataObj:Add("transaction_history", oTxnArray).
            oDataObj:Add("total_transactions", iTxnCount).
            oDataObj:Add("account_number", STRING(iAccNum)).
            oDataObj:Add("filter_type", cFilterType).
            
            oDataObj:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).
            oLogg:WriteLog("SUCCESS: Retrieved " + STRING(iTxnCount) + " transactions for AccNum: " + STRING(iAccNum) + ", Filter: " + cFilterType).
            
            RETURN lcResult.
        END.

        CATCH e AS Progress.Lang.Error:
            cErrorMsg = "Error retrieving transaction history: " + e:GetMessage(1).
            oLogg:WriteLog("ERROR in getTransactionHistoryFiltered: " + cErrorMsg).
            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "getTransactionHistoryFiltered").
        END CATCH.
        
        FINALLY:
            IF VALID-OBJECT(oDataObj) THEN DELETE OBJECT oDataObj NO-ERROR.
            IF VALID-OBJECT(oTxnArray) THEN DELETE OBJECT oTxnArray NO-ERROR.
        END FINALLY.
    END METHOD.    



    METHOD LONGCHAR saveLoanEMIPayment(INPUT iAccNum AS INTEGER,
        INPUT dtEMIDate AS DATE,
        INPUT dEMIAmount AS DECIMAL,
        INPUT iToAccount AS INTEGER):
        DEFINE VARIABLE oDataObj        AS JsonObject NO-UNDO.
        DEFINE VARIABLE cErrorMsg       AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE dCurrentBalance AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE dNewBalance     AS DECIMAL    NO-UNDO.
        DEFINE VARIABLE iNewEMINum      AS INTEGER    NO-UNDO.
        DEFINE VARIABLE lcResult        AS LONGCHAR   NO-UNDO.

        oDataObj = NEW JsonObject().
        oLogg:WriteLog("saveLoanEMIPayment called - AccNum: " + STRING(iAccNum) + ", Amount: " + STRING(dEMIAmount)).

        DO TRANSACTION ON ERROR UNDO, THROW:
            
            /* Verify loan account exists and get current balance */
            FIND FIRST Bank_DB.LoanAccountDetail WHERE
                Bank_DB.LoanAccountDetail.AcctNum = iAccNum 
                EXCLUSIVE-LOCK NO-ERROR.

            IF NOT AVAILABLE Bank_DB.LoanAccountDetail THEN 
            DO:
                cErrorMsg = "Loan Account " + STRING(iAccNum) + " not found".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveLoanEMIPayment").
            END.

            /* Get current remaining balance */
            dCurrentBalance = Bank_DB.LoanAccountDetail.BalanceAmount.


            IF dEMIAmount <= 0 THEN 
            DO:
                cErrorMsg = "EMI Amount must be greater than zero".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveLoanEMIPayment").
            END.

            IF dEMIAmount > dCurrentBalance THEN 
            DO:
                cErrorMsg = "EMI Amount (" + STRING(dEMIAmount) + 
                    ") cannot exceed remaining balance (" + 
                    STRING(dCurrentBalance) + ")".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveLoanEMIPayment").
            END.


            dNewBalance = dCurrentBalance - dEMIAmount.

            /* Update loan account balance */
            ASSIGN 
                Bank_DB.LoanAccountDetail.BalanceAmount = dNewBalance.

            /* Get next EMI number for THIS loan account */
            FIND LAST Bank_DB.LoanEMIDetail WHERE
                Bank_DB.LoanEMIDetail.EMIID = Bank_DB.LoanAccountDetail.EMIID
                NO-LOCK NO-ERROR.
            
            IF AVAILABLE Bank_DB.LoanEMIDetail THEN
                iNewEMINum = Bank_DB.LoanEMIDetail.EMINum + 1.
            ELSE
                iNewEMINum = 1.  /* First EMI for this account */

            /* Create EMI detail record */
            CREATE Bank_DB.LoanEMIDetail.
            ASSIGN
                Bank_DB.LoanEMIDetail.EMINum           = iNewEMINum
                Bank_DB.LoanEMIDetail.EMIID            = Bank_DB.LoanAccountDetail.EMIID
                Bank_DB.LoanEMIDetail.EMIDate          = dtEMIDate
                Bank_DB.LoanEMIDetail.EMIAmount        = INTEGER(dEMIAmount)
                Bank_DB.LoanEMIDetail.EMIStatus        = "PAID"
                Bank_DB.LoanEMIDetail.EMIReminder      = "No"
                Bank_DB.LoanEMIDetail.RemainingBalance = dNewBalance.


            oDataObj:Add("message", "EMI payment processed successfully!").
            oDataObj:Add("emi_number", STRING(iNewEMINum)).
            oDataObj:Add("loan_account", STRING(iAccNum)).
         
            oDataObj:Add("to_account", STRING(iToAccount)).
            oDataObj:Add("emi_amount", STRING(dEMIAmount)).
            oDataObj:Add("emi_date", STRING(dtEMIDate)).
            oDataObj:Add("previous_balance", STRING(dCurrentBalance)).
            oDataObj:Add("remaining_balance", STRING(dNewBalance)).
            oDataObj:Add("emi_status", "PAID").

            oDataObj:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).
            oLogg:WriteLog("SUCCESS: EMI payment processed - EMI#: " + STRING(iNewEMINum) + 
                ", Amount: " + STRING(dEMIAmount) + ", New Balance: " + STRING(dNewBalance)).
            
            RETURN lcResult.
        END. 

        CATCH e AS Progress.Lang.Error:
            cErrorMsg = "Error processing EMI payment: " + e:GetMessage(1).
            oLogg:WriteLog("ERROR in saveLoanEMIPayment: " + cErrorMsg).
            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "saveLoanEMIPayment").
        END CATCH.
        
        FINALLY:
            IF VALID-OBJECT(oDataObj) THEN DELETE OBJECT oDataObj NO-ERROR.
        END FINALLY.
    END METHOD.


    METHOD PUBLIC LONGCHAR getLoanEMIHistory(INPUT iAccNum AS INTEGER):
        DEFINE VARIABLE oResponse AS JsonObject NO-UNDO.
        DEFINE VARIABLE oDataObj  AS JsonObject NO-UNDO.
        DEFINE VARIABLE oEmiArray AS JsonArray  NO-UNDO.
        DEFINE VARIABLE oEmiObj   AS JsonObject NO-UNDO.
        DEFINE VARIABLE cErrorMsg AS CHARACTER  NO-UNDO.
        DEFINE VARIABLE iCount    AS INTEGER    NO-UNDO INITIAL 0.
        DEFINE VARIABLE lcResult  AS LONGCHAR   NO-UNDO.

        oResponse  = NEW JsonObject().
        oDataObj   = NEW JsonObject().
        oEmiArray  = NEW JsonArray().

        oLogg:WriteLog("getLoanEMIHistory called - AccNum: " + STRING(iAccNum)).

        DO ON ERROR UNDO, THROW:

            /* Verify loan account exists */
            FIND Bank_DB.LoanAccountDetail WHERE Bank_DB.LoanAccountDetail.AcctNum = iAccNum NO-LOCK NO-ERROR.

            IF NOT AVAILABLE Bank_DB.LoanAccountDetail THEN 
            DO:
                cErrorMsg = "Loan Account " + STRING(iAccNum) + " not found".
                oLogg:WriteLog("ERROR: " + cErrorMsg).
                RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "getLoanEMIHistory").
            END.

            /* Collect EMI payment history */
            FOR EACH Bank_DB.LoanEMIDetail WHERE Bank_DB.LoanEMIDetail.EMIID = Bank_DB.LoanAccountDetail.EMIID
                NO-LOCK BY Bank_DB.LoanEMIDetail.EMIDate:

                oEmiObj = NEW JsonObject().
                oEmiObj:Add("emi_number", STRING(Bank_DB.LoanEMIDetail.EMINum)).
                oEmiObj:Add("emi_date", STRING(Bank_DB.LoanEMIDetail.EMIDate)).
                oEmiObj:Add("emi_amount", STRING(Bank_DB.LoanEMIDetail.EMIAmount)).
                oEmiObj:Add("emi_status", Bank_DB.LoanEMIDetail.EMIStatus).
                oEmiObj:Add("remaining_balance", STRING(Bank_DB.LoanEMIDetail.RemainingBalance)).

                oEmiArray:Add(oEmiObj).
                iCount = iCount + 1.
            END.


            oDataObj:Add("loan_account", STRING(iAccNum)).
            oDataObj:Add("total_emis", iCount).
            oDataObj:Add("emis", oEmiArray).


            oResponse:Add("response_type", "success").
            oResponse:Add("data", oDataObj).

            oResponse:Write(lcResult, TRUE, "UTF-8").
            oLogg:CreateSuccessResponse(lcResult).
            oLogg:WriteLog("SUCCESS: Retrieved " + STRING(iCount) + " EMI records for AccNum: " + STRING(iAccNum)).

            RETURN lcResult.

        END.

        CATCH e AS Progress.Lang.Error:
            cErrorMsg = "Error retrieving EMI history: " + e:GetMessage(1).
            oLogg:WriteLog("ERROR in getLoanEMIHistory: " + cErrorMsg).
            RETURN oLogg:CreateErrorResponse(cErrorMsg, "", "getLoanEMIHistory").
        END CATCH.

        FINALLY:
            IF VALID-OBJECT(oResponse)   THEN DELETE OBJECT oResponse NO-ERROR.
            IF VALID-OBJECT(oDataObj)    THEN DELETE OBJECT oDataObj NO-ERROR.
            IF VALID-OBJECT(oEmiArray)   THEN DELETE OBJECT oEmiArray NO-ERROR.
            IF VALID-OBJECT(oEmiObj)     THEN DELETE OBJECT oEmiObj NO-ERROR.
        END FINALLY.

    END METHOD.


    DESTRUCTOR PUBLIC TxnServices():
        oLogg:WriteLog("TxnServices class destroyed").
        DELETE OBJECT oLogg NO-ERROR.
    END DESTRUCTOR.

END CLASS.