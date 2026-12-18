DECLARE @PARM_StartDate datetime 
DECLARE @PARM_EndDate   datetime 

SET @PARM_StartDate = '12/30/12' 
SET @PARM_EndDate = '03/08/13' 

SELECT      chk.[Document No_] as 'Check No_' 
			, chk.[Posting Date] as 'Check Date'
            , ven.Name as 'Vendor Name'
            , CASE CONVERT(VARCHAR,veninv.[Document Type]) 
				WHEN '2' THEN 'Invoice' 
				WHEN'3' THEN 'Credit Memo' 
				ELSE CONVERT(VARCHAR,veninv.[Document Type]) END as 'Doc Type'
            , veninv.[Document No_] as 'Invoice/Credit Memo No_'
            , COALESCE(CONVERT(VARCHAR, CONVERT(Money, chkled.Amount),1),'0.00') as 'Check Total' 
            , COALESCE(CONVERT(VARCHAR, CONVERT(Money, SUM(inv.[Amount])),1),'0.00') as 'Invoice Total'
            , COALESCE(CONVERT(VARCHAR, CONVERT(Money, SUM(cr.[Amount])),1),'0.00') as 'Credit Memo Total' 
FROM  dbo.[Examinetics$Vendor Ledger Entry] chk 
	LEFT JOIN dbo.[Examinetics$Vendor] ven ON ven.[No_] = chk.[Vendor No_]
	LEFT JOIN dbo.[Examinetics$Check Ledger Entry] chkled ON chkled.[Document No_] = chk.[Document No_]
	LEFT JOIN dbo.[Examinetics$Vendor Ledger Entry] veninv	ON veninv.[Closed by Entry No_] = chk.[Entry No_]
															AND veninv.[Document Type] <> 1 
	LEFT JOIN dbo.[Examinetics$Purch_ Inv_ Line] inv ON inv.[Document No_] = veninv.[Document No_]
	LEFT JOIN dbo.[Examinetics$Purch_ Cr_ Memo Line] cr ON cr.[Document No_] = veninv.[Document No_]
WHERE (chk.[Posting Date] BETWEEN @PARM_StartDate and @PARM_EndDate) 
	AND chk.[Document Type] = 1 
GROUP BY chk.[Document No_]
        , chk.[Posting Date]
		, chkled.Amount
        , ven.Name
		, veninv.[Document Type]
		, veninv.[Document No_] 
ORDER BY [Check No_] 