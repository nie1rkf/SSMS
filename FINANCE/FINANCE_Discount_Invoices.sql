DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '5/29/2016'
SET @PARM_STOP	= '7/2/2016'

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, C.No_				AS Customer_No
		, C.Name			AS Customer_Name
		, WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, WOH.service_type	AS Service_Type
		, WOL.[Invoice No_] AS Invoice_No
		, WOL.Description
		, CONVERT(DEC(20, 2), WOL.Amount) AS Discount_Amt
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND (WOL.Price < 0 OR WOL.Amount < 0)
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
ORDER BY S.Service_Date