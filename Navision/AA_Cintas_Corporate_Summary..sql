
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE	@PARM_Source		VARCHAR(20)
DECLARE @PARM_service_type	VARCHAR(20)

SET @PARM_START			= '1/1/2015'
SET @PARM_STOP			= '12/31/2015'
SET @PARM_Source		= 'CINTAS'
SET @PARM_service_type	= 'AUDIO'

SELECT	DISTINCT DATENAME(MONTH, S.Service_Date)	AS MTH
		, DATEPART(MONTH, S.Service_Date)			AS MON_NUM
		, CO.set_code								AS Set_Code
        , WOC.[Customer No_]						AS Customer_No
		, WOC.[Customer Name]						AS Customer_Name
		, CO.City									AS City
		, CO.County									AS ST
		, S.Service_Start_Date						AS Service_Start_Date
		, S.Service_End_Date						AS Service_End_Date
		, CASE	WHEN S.WO_Status = 'CANCELLED'	THEN 'Cancelled'
				WHEN S.WO_Status = 'LOST'		THEN 'Lost'
				WHEN S.WO_Status = 'SCHEDULED'	THEN 'Scheduled'
				WHEN S.WO_Status IN ('OPEN', 'REQUESTED')	THEN 'Not Scheduled' 
				WHEN S.WO_Status IN ('CLOSED', 'SERVICED')	THEN 'Testing Completed'
				END									AS WO_Status
		, WOH.service_type							AS Service_Type
		, S.Service_Date							AS Service_Date
		, CONVERT(DEC(12,2), dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS RPR_revenue 

     	 -- , CASE WHEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0 THEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) ELSE 0 END AS 'Days'
		-- Replace with function below to allow Technician Fees to be included
		, CASE WHEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) > 0 THEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) ELSE 0 END AS 'Days'
		
		, WOH.No_									AS WO_No
		, WOH.[New Customer]						AS New_Customer
		, CO.CTAS_Loc								AS CTAS_Loc
		, CO.CTAS_Rep								AS CTAS_Rep
		, CO.CTAS_Position							AS CTAS_Position
		, CO.Inactive								AS Inactive
		, WOH.[Reason Code]							AS Reason_Code
		, CO.creation_date							AS Sales_Date
		, STUFF((SELECT DISTINCT ',' +  WOL.Description
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
				WHERE WOL.[Work Order No_] = WOH.No_
					AND WOL.Type IN ('PANEL', 'CHARGE')
					AND WOL.No_ NOT LIKE '%OHS%'
					AND WOL.No_ <> ''
				FOR XML PATH('')),1,1,''
				)									AS Panels
		, INV.Invoice_Date							AS Invoice_Date
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type IN ('PANEL', 'CHARGE')
	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
	LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Customer CO ON CO.[No_] = WOC.[Customer No_]
	LEFT OUTER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					, MIN([Posting Date]) AS Invoice_Date
			FROM EXAM_PROD.dbo.[Examinetics$Sales Invoice Header]
			GROUP BY [Work Order No_] 
		) INV ON INV.WO_No = WOH.No_
--WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
--	AND WOH.[Source] = @PARM_Source
--	--AND WOH.service_type IN (@PARM_Service_Type)
--	AND WOH.[Reason Code] <> 'VARIANCE'
	where woh.no_ = '352924'
ORDER BY S.Service_Date
		, WOH.No_		


