DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME
DECLARE @PARM_Status VARCHAR(25)
DECLARE @PARM_SERVICE_TYPE VARCHAR(25)
DECLARE @PARM_Revenue INT
DECLARE @PARM_CLIENTID VARCHAR(12)

SET @PARM_START = '12/28/2014'
SET @PARM_STOP = '12/27/2015'
SET @PARM_Status = 'ACTUAL'
SET @PARM_SERVICE_TYPE = 'AUDIO'
SET @PARM_Revenue = 20000
--SET @PARM_CLIENTID = '102457'

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, C.No_				AS Custumer_No
		, C.Name			AS Customer_Name
		, C.[Salesperson Code]	AS Salesperson
		, COMP.[Name]		AS Company_SiteContact
		, COMP.[Phone No_]	AS Company_SitePhoneNo
		, CON.[Name]		AS Custumer_SiteContact
		, CON.[Phone No_]	AS Custumer_SitePhoneNo
		, dbo.uf_NAV_AccountingPeriodNo(COALESCE(WOH.[Service End Date], WOH.[Service Start Date])) AS 'Period'
		, S.Service_Start_Date AS Service_Start_Date
		, S.Service_End_Date AS Service_End_Date
		, S.Service_Date AS Service_Date
		, WOH.No_ AS WO_no
		, WOH.[Service City] AS City
		, WOH.[Service State] AS [State]
		, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL') AS RPR_revenue
		, WOMax.Total_Revenue
		, S.WO_Status
		, WOH.Service_Type
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]

	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Customer] CUST 
		LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = C.No_

	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Customer] CUSTCOMP
		LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact COMP ON COMP.No_ = CUSTCOMP.[Site Contact No_]
			ON CUSTCOMP.No_ = C.[Company No_]

	
	INNER JOIN 
		(
				SELECT C.[Company No_] AS Comp_no
						, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Total_Revenue
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND WO_Status IN ('CLOSED', 'SCHEDULED', 'OPEN', 'SERVICED') --(@PARM_Status)
					--AND (service_type in (@PARM_SERVICE_TYPE))
				GROUP BY C.[Company No_]
		) AS WOMax ON WOMax.Comp_no = C.[Company No_]
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'OPEN', 'SERVICED') --(@PARM_Status)
	--AND WOH.service_type in (@PARM_SERVICE_TYPE)
	AND (C.[Company No_]  = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
	AND WOMax.Total_Revenue >= @PARM_Revenue
--ORDER BY S.Service_Date


--select *
--from EXAM_PROD.dbo.Examinetics$Contact
--where No_ = '102457'

select *
from EXAM_PROD.dbo.[Examinetics$Customer]
where No_ = '111225'
