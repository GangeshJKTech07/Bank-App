 
 /*------------------------------------------------------------------------
    File        : ReportServices
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Gangesh.chaurasiya
    Created     : Sat Oct 04 11:09:18 IST 2025
    Notes       : 
  ----------------------------------------------------------------------*/

USING Progress.Lang.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ReportServices: 

    
    /* Temp-Table for Report Data */
    DEFINE TEMP-TABLE ttReportData NO-UNDO
        FIELD TxnID             AS INT64
        FIELD AcctNum           AS INTEGER
        FIELD TxnDate           AS DATE
        FIELD TxnType           AS CHARACTER
        FIELD TxnMode AS CHARACTER
        FIELD TxnDetail AS CHARACTER
        FIELD Amount            AS DECIMAL
        FIELD Balance           AS DECIMAL
        INDEX idx1 TxnDate DESCENDING
        INDEX idx2 TxnID.
    
  METHOD PUBLIC LOGICAL GenerateReport(
    INPUT piAcctNum AS INTEGER,
    INPUT pdStartDate AS DATE,
    INPUT pdEndDate AS DATE,
    INPUT pcTxnType AS CHARACTER,
    OUTPUT TABLE ttReportData,
    OUTPUT pcMessage AS CHARACTER):
        
    DEFINE VARIABLE lSuccess AS LOGICAL NO-UNDO INITIAL FALSE.
    DEFINE VARIABLE iRecordCount AS INTEGER NO-UNDO INITIAL 0.
    
    /* Clear existing data */
    EMPTY TEMP-TABLE ttReportData.
    
    /* Validate inputs */
    IF piAcctNum <= 0 THEN DO:
        pcMessage = "Invalid account number.".
        RETURN FALSE.
    END.
    
    IF pdStartDate = ? OR pdEndDate = ? THEN DO:
        pcMessage = "Please provide both start and end dates.".
        RETURN FALSE.
    END.
    
    IF pdStartDate > pdEndDate THEN DO:
        pcMessage = "Start date cannot be after end date.".
        RETURN FALSE.
    END.
    
    /* Check if account exists */
    FIND FIRST SavingAccountDetail WHERE 
        SavingAccountDetail.AcctNum = piAcctNum 
        NO-LOCK NO-ERROR.
    
    IF NOT AVAILABLE SavingAccountDetail THEN DO:
        pcMessage = "Account not found.".
        RETURN FALSE.
    END.
    
    /* Generate report based on transaction type filter */
    CASE pcTxnType:
        WHEN "All" THEN DO:
            FOR EACH Bank_DB.SavingAccountTxnHistory NO-LOCK
                WHERE SavingAccountTxnHistory.AcctNum = piAcctNum
                AND SavingAccountTxnHistory.TxnDate >= pdStartDate
                AND SavingAccountTxnHistory.TxnDate <= pdEndDate
                BY SavingAccountTxnHistory.TxnDate DESCENDING:
                
                CREATE ttReportData.
                ASSIGN
                    ttReportData.TxnID = SavingAccountTxnHistory.TxnID
                    ttReportData.AcctNum = SavingAccountTxnHistory.AcctNum
                    ttReportData.TxnDate = SavingAccountTxnHistory.TxnDate
                    ttReportData.TxnType = SavingAccountTxnHistory.TxnType      
                    ttReportData.TxnDetail = SavingAccountTxnHistory.TxnDetail  /* Mode field */
                    ttReportData.Amount = IF (SavingAccountTxnHistory.TxnType = "WITHDRAW")
                        THEN SavingAccountTxnHistory.WithdrawAmount
                        ELSE SavingAccountTxnHistory.DepositAmount
                    ttReportData.Balance = SavingAccountTxnHistory.Balance.
                
                iRecordCount = iRecordCount + 1.
            END.
        END.
        
        WHEN "Deposit" THEN DO:
            FOR EACH Bank_DB.SavingAccountTxnHistory NO-LOCK
                WHERE SavingAccountTxnHistory.AcctNum = piAcctNum
                AND SavingAccountTxnHistory.TxnDate >= pdStartDate
                AND SavingAccountTxnHistory.TxnDate <= pdEndDate
                AND SavingAccountTxnHistory.TxnType = "DEPOSIT"
                BY SavingAccountTxnHistory.TxnDate DESCENDING:
                
                CREATE ttReportData.
                ASSIGN
                    ttReportData.TxnID = SavingAccountTxnHistory.TxnID
                    ttReportData.AcctNum = SavingAccountTxnHistory.AcctNum
                    ttReportData.TxnDate = SavingAccountTxnHistory.TxnDate
                    ttReportData.TxnType = SavingAccountTxnHistory.TxnType     
                    ttReportData.TxnDetail = SavingAccountTxnHistory.TxnDetail  /* Mode field */
                    ttReportData.Amount = SavingAccountTxnHistory.DepositAmount
                    ttReportData.Balance = SavingAccountTxnHistory.Balance.
                
                iRecordCount = iRecordCount + 1.
            END.
        END.
        
        WHEN "Withdraw" THEN DO:
            FOR EACH Bank_DB.SavingAccountTxnHistory NO-LOCK
                WHERE SavingAccountTxnHistory.AcctNum = piAcctNum
                AND SavingAccountTxnHistory.TxnDate >= pdStartDate
                AND SavingAccountTxnHistory.TxnDate <= pdEndDate
                AND SavingAccountTxnHistory.TxnType = "WITHDRAW"
                BY SavingAccountTxnHistory.TxnDate DESCENDING:
                
                CREATE ttReportData.
                ASSIGN
                    ttReportData.TxnID = SavingAccountTxnHistory.TxnID
                    ttReportData.AcctNum = SavingAccountTxnHistory.AcctNum
                    ttReportData.TxnDate = SavingAccountTxnHistory.TxnDate
                    ttReportData.TxnType = SavingAccountTxnHistory.TxnType      
                    ttReportData.TxnDetail = SavingAccountTxnHistory.TxnDetail  /* Mode field */
                    ttReportData.Amount = SavingAccountTxnHistory.WithdrawAmount
                    ttReportData.Balance = SavingAccountTxnHistory.Balance.
                
                iRecordCount = iRecordCount + 1.
            END.
        END.
        
        OTHERWISE DO:
            pcMessage = "Invalid transaction type. Use 'All', 'Deposit', or 'Withdraw'.".
            RETURN FALSE.
        END.
    END CASE.
    
    IF iRecordCount = 0 THEN DO:
        pcMessage = "No transactions found for the specified criteria.".
        RETURN TRUE. /* Success but no data */
    END.
    ELSE DO:
        lSuccess = TRUE.
        pcMessage = STRING(iRecordCount) + " transaction(s) found.".
    END.
    
    RETURN lSuccess.
    
END METHOD.

METHOD PUBLIC LONGCHAR GenerateHTMLReport(
    INPUT piAcctNum   AS INTEGER,
    INPUT pdStartDate AS DATE,
    INPUT pdEndDate   AS DATE,
    INPUT pcTxnType   AS CHARACTER,
    INPUT cTxnMode AS CHARACTER,
    INPUT TABLE ttReportData):

    DEFINE VARIABLE cHTML           AS LONGCHAR NO-UNDO.
    DEFINE VARIABLE iTotalRecords   AS INTEGER  NO-UNDO INITIAL 0.
    DEFINE VARIABLE deDepositTotal  AS DECIMAL  NO-UNDO INITIAL 0.
    DEFINE VARIABLE deWithdrawTotal AS DECIMAL  NO-UNDO INITIAL 0.
    DEFINE VARIABLE deNetChange     AS DECIMAL  NO-UNDO INITIAL 0.
    DEFINE VARIABLE cFilterLabel    AS CHARACTER NO-UNDO.

    DEFINE BUFFER bttReport FOR ttReportData.

    pcTxnType = TRIM(pcTxnType).
    IF pcTxnType = ? OR pcTxnType = "" THEN
        cFilterLabel = "All Transactions".
    ELSE
        cFilterLabel = pcTxnType + " Transactions".

    /* ---------- HTML HEADER ---------- */
    cHTML = 
        '<!DOCTYPE html>' + CHR(10) +
        '<html>' + CHR(10) +
        '<head>' + CHR(10) +
        '<meta charset="UTF-8">' + CHR(10) +
        '<title>Transaction Report - Account ' + STRING(piAcctNum) + '</title>' + CHR(10) +
        '<style>' + CHR(10) +
        'body ~{ font-family: Arial, sans-serif; margin: 20px; ~}' + CHR(10) +
        '.header ~{ text-align: center; margin-bottom: 30px; border-bottom: 3px solid #333; padding-bottom: 20px; ~}' + CHR(10) +
        '.info-section ~{ margin: 20px 0; padding: 15px; background-color: #f5f5f5; border-radius: 5px; ~}' + CHR(10) +
        '.info-label ~{ font-weight: bold; display: inline-block; width: 150px; ~}' + CHR(10) +
        'table ~{ width: 100%; border-collapse: collapse; margin: 20px 0; font-size: 14px; ~}' + CHR(10) +
        'th ~{ background-color: #4CAF50; color: white; padding: 10px; border: 1px solid #ddd; text-align: left; ~}' + CHR(10) +
        'td ~{ padding: 8px; border: 1px solid #ddd; text-align: left; ~}' + CHR(10) +
        'tr:nth-child(even) ~{ background-color: #f9f9f9; ~}' + CHR(10) +
        '.amount-positive ~{ color: green; font-weight: bold; ~}' + CHR(10) +
        '.amount-negative ~{ color: red; font-weight: bold; ~}' + CHR(10) +
        '.summary ~{ margin-top: 30px; padding: 20px; background-color: #e8f5e9; border-radius: 5px; border: 2px solid #4CAF50; ~}' + CHR(10) +
        '.footer ~{ text-align: center; margin-top: 30px; padding-top: 20px; border-top: 2px solid #333; color: #666; ~}' + CHR(10) +
        '</style>' + CHR(10) +
        '</head>' + CHR(10) +
        '<body>' + CHR(10).

    /* ---------- HEADER SECTION ---------- */
    cHTML = cHTML +
        '<div class="header">' + CHR(10) +
        '<h1>TRANSACTION REPORT</h1>' + CHR(10) +
        '<p>Banking Services</p>' + CHR(10) +
        '</div>' + CHR(10).

    /* ---------- ACCOUNT INFO ---------- */
    cHTML = cHTML +
        '<div class="info-section">' + CHR(10) +
        '<div class="info-row"><span class="info-label">Account Number:</span>' + STRING(piAcctNum) + '</div>' + CHR(10) +
        '<div class="info-row"><span class="info-label">Report Generated:</span>' + STRING(TODAY,"99/99/9999") + ' at ' + STRING(TIME,"HH:MM:SS") + '</div>' + CHR(10) +
        '<div class="info-row"><span class="info-label">Period:</span>' + STRING(pdStartDate,"99/99/9999") + ' to ' + STRING(pdEndDate,"99/99/9999") + '</div>' + CHR(10) +
        '<div class="info-row"><span class="info-label">Filter:</span>' + cFilterLabel + '</div>' + CHR(10) +
        '</div>' + CHR(10).

    /* ---------- TABLE HEADER ---------- */
    cHTML = cHTML +
        '<table>' + CHR(10) +
        '<thead><tr>' +
        '<th>Txn ID</th>' +
        '<th>Date</th>' +
        '<th>Type</th>' +
        '<th>Mode</th>' +
        '<th style="text-align:right;">Amount</th>' +
        '<th style="text-align:right;">Balance</th>' +
        '</tr></thead><tbody>' + CHR(10).

    /* ---------- TABLE ROWS ---------- */
    FOR EACH bttReport NO-LOCK
        WHERE bttReport.TxnDate >= pdStartDate
          AND bttReport.TxnDate <= pdEndDate
        BY bttReport.TxnDate DESCENDING:

        DEFINE VARIABLE cAmountClass AS CHARACTER NO-UNDO.
        DEFINE VARIABLE cDisplayType AS CHARACTER NO-UNDO.
        DEFINE VARIABLE cDisplayMode AS CHARACTER NO-UNDO.
        
        /* Handle empty/null values and display properly */
        cDisplayType = IF (bttReport.TxnType = ? OR bttReport.TxnType = "") 
                       THEN "N/A" 
                       ELSE bttReport.TxnType.
        
        cDisplayMode = IF (bttReport.TxnDetail = ? OR bttReport.TxnDetail = "") 
                       THEN "N/A" 
                       ELSE bttReport.TxnDetail.
        
        /* Determine color based on transaction type (case-insensitive) */
        cAmountClass = IF (CAPS(bttReport.TxnType) = "DEPOSIT") 
                       THEN "amount-positive" 
                       ELSE "amount-negative".

        cHTML = cHTML +
            '<tr>' +
            '<td>' + STRING(bttReport.TxnID) + '</td>' +
            '<td>' + STRING(bttReport.TxnDate,"99/99/9999") + '</td>' +
            '<td>' + cDisplayType + '</td>' +
            '<td>' + cDisplayMode + '</td>' +
            '<td style="text-align:right;" class="' + cAmountClass + '">' +
                STRING(bttReport.Amount,"->,>>>,>>9.99") + '</td>' +
            '<td style="text-align:right;">' +
                STRING(bttReport.Balance,"->,>>>,>>9.99") + '</td>' +
            '</tr>' + CHR(10).

        iTotalRecords = iTotalRecords + 1.

        /* FIX: Use uppercase comparison for totals calculation */
        IF (bttReport.TxnType = "DEPOSIT" OR bttReport.TxnType = "Deposit") THEN
            ASSIGN
                deDepositTotal = deDepositTotal + bttReport.Amount
                deNetChange = deNetChange + bttReport.Amount.
        ELSE
            ASSIGN
                deWithdrawTotal = deWithdrawTotal + bttReport.Amount
                deNetChange = deNetChange - bttReport.Amount.
    END.

    /* ---------- CLOSE TABLE ---------- */
    cHTML = cHTML + '</tbody></table>' + CHR(10).

    /* ---------- SUMMARY ---------- */
    cHTML = cHTML +
        '<div class="summary">' +
        '<h3>Report Summary</h3>' +
        '<div class="info-row"><span class="info-label">Total Transactions:</span>' + STRING(iTotalRecords) + '</div>' +
        '<div class="info-row"><span class="info-label">Total Deposits:</span><span class="amount-positive">' + STRING(deDepositTotal,"->,>>>,>>9.99") + '</span></div>' +
        '<div class="info-row"><span class="info-label">Total Withdrawals:</span><span class="amount-negative">' + STRING(deWithdrawTotal,"->,>>>,>>9.99") + '</span></div>' +
        '<div class="info-row"><span class="info-label">Net Change:</span><strong>' + STRING(deNetChange,"->,>>>,>>9.99") + '</strong></div>' +
        '</div>' + CHR(10).

    /* ---------- FOOTER ---------- */
    cHTML = cHTML +
        '<div class="footer">' +
        '<p>*** END OF REPORT ***</p>' +
        '<p>This is a computer-generated report. No signature required.</p>' +
        '</div>' +
        '</body></html>'.

    RETURN cHTML.

END METHOD.
END CLASS.