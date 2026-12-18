DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_CollectorId	VARCHAR(65)

SET @PARM_START			= '1/1/2020'
SET @PARM_STOP			= '10/1/2020'
SET @PARM_CollectorId	= 'KRISTINA.KISNER'

--SELECT	 CI.CollectorId
--	, CUST.[Company No_]	AS CompanyNo
--	, CUST.[Company Name]	AS CompanyName
--	, CI.BillingContactNo		AS CustomerNo
--	, CUST.Name		AS CustomerName
--	, CI.BillingContactNo
--	, C.Name			AS BillToCustomerName
--	, C.[Phone No_]		AS BillToCustomerPhone
--	, C.[E-Mail]		AS BillToCustomerEmail
--	, CI.PaymentTermsCode
--	, CASE WHEN CI.Aging121plus > 0 THEN '> 120'
--		WHEN CI.Aging91to120 > 0 THEN '91 To 120'
--		WHEN CI.Aging61to90 > 0 THEN '61 To 90'
--		WHEN CI.Aging31to60 > 0 THEN  '31 To 60' END AS AgingText
--	, CASE WHEN CI.Aging121plus > 0 THEN CI.Aging121plus
--		WHEN CI.Aging91to120 > 0 THEN CI.Aging91to120
--		WHEN CI.Aging61to90 > 0 THEN CI.Aging61to90
--		WHEN CI.Aging31to60 > 0 THEN CI.Aging31to60 END AS Aging
--	, CI.BalanceOverdueStatic AS BalanceOverdue
--	, CA.ActionType
--	, CA.ActionDate
--	, CASE WHEN CA.NoteLine1 <> '' THEN CA.NoteLine1 ELSE '' END
--		+ CASE WHEN CA.NoteLine2 <> '' THEN CHAR(10) + CA.NoteLine2 ELSE '' END
--		+ CASE WHEN CA.NoteLine3 <> '' THEN CHAR(10) + CA.NoteLine3 ELSE '' END AS NoteLine
--	, COALESCE(NULLIF(CONVERT(VARCHAR(10), CA.FollowupOrPromiseDate, 101), '01/01/1753'), 'N/A') AS FollowupDate
--	, LEFT(CA.CollectorID, 1) + SUBSTRING(CA.CollectorID, CHARINDEX('.', CA.CollectorID) + 1, 1) AS FollowupBy

SELECT	CUST.[Company No_]	AS CompanyNo
		, CUST.[Company Name]	AS CompanyName
		, CI.BillingContactNo		AS CustomerNo
		, CUST.Name		AS CustomerName
		, CI.PaymentTermsCode
		, C.Name			AS BillToCustomerName
		, C.[Phone No_]		AS BillToCustomerPhone
		, C.[E-Mail]		AS BillToCustomerEmail
		, CASE WHEN CI.Aging121plus > 0 THEN '> 120'
			WHEN CI.Aging91to120 > 0 THEN '91 To 120'
			WHEN CI.Aging61to90 > 0 THEN '61 To 90'
			WHEN CI.Aging31to60 > 0 THEN  '31 To 60' END AS AgingText
		, CASE WHEN CI.Aging121plus > 0 THEN CI.Aging121plus
			WHEN CI.Aging91to120 > 0 THEN CI.Aging91to120
			WHEN CI.Aging61to90 > 0 THEN CI.Aging61to90
			WHEN CI.Aging31to60 > 0 THEN CI.Aging31to60 END AS Aging

FROM dbo.[Examinetics$Collect Issues] CI
	INNER JOIN dbo.[Examinetics$Collect Action] CA ON CA.CustomerID = CI.BillToCustomerNo
	INNER JOIN dbo.Examinetics$Contact CUST ON CUST.No_ = CI.BillToCustomerNo
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CI.BillingContactNo
WHERE CI.IsPaymentOverdue = 1
	AND CA.ActionDate BETWEEN @PARM_START AND @PARM_STOP
	--AND CI.CollectorId = @PARM_CollectorId
ORDER BY CUST.[Company Name]
		, CUST.Name
		, CA.ActionDate DESC

--SELECT	DISTINCT CA.CollectorID
--FROM dbo.[Examinetics$Collect Issues] CI
--	INNER JOIN dbo.[Examinetics$Collect Action] CA ON CA.CustomerID = CI.BillToCustomerNo
--WHERE CI.IsPaymentOverdue = 1
--	AND CA.ActionDate BETWEEN @PARM_START AND @PARM_STOP
--ORDER BY CA.CollectorID