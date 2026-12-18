DECLARE @PARM_STOP	INT
SET @PARM_STOP	= 2026

DECLARE @PARM_START	INT
SET @PARM_START	= YEAR(DATEADD(YEAR, -4, DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0)))

SELECT	C.[Company No_] AS ORG2_ID
		, C.[Company Name] AS ORG2_NAME
		, YEAR(S.Service_Date) AS YR
		, DATEPART(MONTH, S.Service_Date) AS MON_NO
		, DATENAME(MONTH, S.Service_Date) AS MON_NAME
		, CONVERT(INT, SUM(WOL.[No_ Completed])) AS TEST_CT
		, CONVERT(INT, SUM(WOL.Amount))			AS REVENUE
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
										AND WOL.Type = 'TEST'
										AND WOL.No_ IN ('5070', '5068', '5069')
										AND WOL.[Billing Option] = 'BILLABLE'
										AND WOL.[No_ Completed] > 0
WHERE YEAR(S.Service_Date) BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
GROUP BY C.[Company No_]
		, C.[Company Name]
		, YEAR(S.Service_Date)
		, DATEPART(MONTH, S.Service_Date)
		, DATENAME(MONTH, S.Service_Date)
ORDER BY C.[Company Name]
		, YEAR(S.Service_Date) DESC
		, DATEPART(MONTH, S.Service_Date)