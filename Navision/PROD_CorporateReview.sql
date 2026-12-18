DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SERVICE_TYPE	VARCHAR(20)

SET @PARM_CLIENTID = '102457'
SET @PARM_START = '1/1/2016'
SET @PARM_STOP = '12/31/2016'
SET @PARM_SERVICE_TYPE = 'AUDIO'

SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])) AS Period
		, WOH.[Customer No_] AS CustNo
		, WOH.No_ AS WO_No
		, WOH.[Customer Name] AS CustName
		, WOH.[Service City] AS City
		, WOH.[Service State] AS  State
		, CO.set_code AS SetCode
		, WOH.service_type AS Service_Type
		, WOH.[Service Start Date] AS Service_Start
		, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS Service_End
		, MAX(CASE	WHEN WOH.[Cancelled] = 1	THEN 'CANCELLED'
					WHEN WOH.[Lost] = 1		THEN 'LOST'
					WHEN WOH.[Invoiced] = 1	THEN 'DELIVERED'
					WHEN WOH.[Verbal] = 1	THEN 'SCHEDULED' ELSE 'OPEN' END) AS WO_Status
		, MAX(WOL.Type) AS Type
		, MAX(CASE	WHEN WOL.No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502')	AND WOL.[No_ Completed] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN CONVERT(DEC(4,0), WOL.[No_ Completed]) 
					WHEN WOL.No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502')	AND WOL.[invoice_ready] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN CONVERT(DEC(4,0), WOL.[invoice_ready]) 
					WHEN WOL.No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502')	AND WOL.[No_ Serviced] > 0  AND WOL.[Billing Option] <> 'CANCELLED'	THEN CONVERT(DEC(4,0), WOL.[No_ Serviced]) 
					WHEN WOL.No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502')	AND WOL.[No_ Scheduled] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN CONVERT(DEC(4,0), WOL.[No_ Scheduled])  
					ELSE 0 END) AS Audio
		, MAX(CASE	WHEN WOL.No_ IN ('3130','00010','00011','00501','00502','00503','00506')	AND WOL.[No_ Completed] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN  CONVERT(DEC(4,0), WOL.[No_ Completed]) 
					WHEN WOL.No_ IN ('3130','00010','00011','00501','00502','00503','00506')	AND WOL.[invoice_ready] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN  CONVERT(DEC(4,0), WOL.[invoice_ready]) 
					WHEN WOL.No_ IN ('3130','00010','00011','00501','00502','00503','00506')	AND WOL.[No_ Serviced] > 0  AND WOL.[Billing Option] <> 'CANCELLED'	THEN  CONVERT(DEC(4,0), WOL.[No_ Serviced]) 
					WHEN WOL.No_ IN ('3130','00010','00011','00501','00502','00503','00506')	AND WOL.[No_ Scheduled] > 0 AND WOL.[Billing Option] <> 'CANCELLED'	THEN  CONVERT(DEC(4,0), WOL.[No_ Scheduled])  
					ELSE 0 END) AS RC
		, MAX(CASE	WHEN WOL.No_ IN ('1650','00020')	AND WOL.[No_ Completed] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Completed]) 
					WHEN WOL.No_ IN ('1650','00020')	AND WOL.[invoice_ready] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[invoice_ready]) 
					WHEN WOL.No_ IN ('1650','00020')	AND WOL.[No_ Serviced] > 0	AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Serviced]) 
					WHEN WOL.No_ IN ('1650','00020')	AND WOL.[No_ Scheduled] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Scheduled])  
					ELSE 0 END) AS PFT
		, MAX(CASE	WHEN WOL.No_ IN ('1930','1940','00021','00022','00505','00501','00502','00503','00504')	AND WOL.[No_ Completed] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Completed]) 
					WHEN WOL.No_ IN ('1930','1940','00021','00022','00505','00501','00502','00503','00504')	AND WOL.[invoice_ready] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[invoice_ready]) 
					WHEN WOL.No_ IN ('1930','1940','00021','00022','00505','00501','00502','00503','00504')	AND WOL.[No_ Serviced] > 0  AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Serviced]) 
					WHEN WOL.No_ IN ('1930','1940','00021','00022','00505','00501','00502','00503','00504')	AND WOL.[No_ Scheduled] > 0 AND WOL.[Billing Option] <> 'CANCELLED' THEN CONVERT(DEC(4,0), WOL.[No_ Scheduled])  
					ELSE 0 END) AS FIT
		, MAX(CASE WHEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0 AND [Billing Option] = 'BILLABLE' THEN MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) ELSE 0 END) AS 'Days'
		, SUM(CASE WHEN WOL.[No_] Like '%DAY%'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END)
		+ SUM(CASE WHEN WOL.[No_] = 'DISCOUNT'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END)
		+ SUM(CASE WHEN WOL.[No_] = 'OTHER'		AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END)
		+ SUM(CASE WHEN WOL.[No_] = 'CANCEL'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS DayRate
		, SUM(CASE WHEN WOL.[No_] = 'TECH FEE'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS TechFee
		, SUM(CASE WHEN WOL.[No_] IN ('3130','00010','00011')	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS RCCost
		, SUM(CASE WHEN WOL.[No_] IN ('1650','00020')			AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS PFTCost
		, SUM(CASE WHEN WOL.[No_] = 'OT RATE'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS OT
		, SUM(CASE WHEN WOL.[No_] = 'ENERGY'	AND WOL.[Billing Option] = 'BILLABLE' THEN WOL.Amount ELSE 0 END) AS Surchg
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL') As Amount
FROM  dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN dbo.[Examinetics$Contact] CO ON CO.[No_] = WOH.[Customer No_]
WHERE CO.[Company No_] = @PARM_CLIENTID
	AND CO.No_ <> @PARM_CLIENTID 
	AND (S.Service_Start_Date >= @PARM_START AND S.Service_End_Date <= @PARM_STOP) 
	AND CO.[Type] = 2  
	AND CO.Inactive = 0 
	AND WOH.service_type IN (@PARM_SERVICE_TYPE)
	AND WOH.Lost = 0
GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]))
		, WOH.[Customer No_]
		, WOH.[Customer Name]
		, WOH.[Service City]
		, WOH.[Service State]
		, CO.set_code
		, WOH.service_type
		, WOH.[Service Start Date]
		, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])
		, WOH.[Status]
		, MIS_Reports.dbo.uf_NAV_WO_Amount_Total(WOH.No_)
		, WOH.No_
ORDER BY COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])
		, WOH.No_