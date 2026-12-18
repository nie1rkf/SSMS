DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2021'
SET @PARM_STOP	= '12/31/2021'

SELECT	DATENAME(MONTH, WO.Service_Date) As Month
		, WO.Set_Code
		, WO.Cust_No
		, WO.Customer
		, WO.City
		, WO.State
		, WO.Service_Start
		, WO.Service_End
		, WO.[Status]
		, WO.Service_Type
		, WO.Description
		, WO.Service_Date
		, CASE WHEN WO.[Status] Not In('CANCELLED','LOST','NOT SCHEDULED') THEN SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WO.WO_no, 'OPEN', NULL, 'NON')) ELSE 0 END AS RPR_revenue
		, CASE WHEN SUM(dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) > 0 THEN SUM(dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) ELSE 0 END AS DAYS
		, WO.WO_no
		, WO.Reason_Code
		, SiteContact
FROM
(
	SELECT	COALESCE(dbo.uf_NAV_DateClean(WOH.[Service End Date]), dbo.uf_NAV_DateClean(WOH.[Service Start Date])) AS Service_Date
			, CUST.[Set_Code] AS Set_Code
			, WOH.[Customer No_] AS Cust_No
			, WOH.[Customer Name] AS Customer
			, WOH.[Service City] AS City
			, WOH.[Service State] AS State
			, WOH.[Service Start Date] AS Service_Start
			, WOH.[Service End Date] AS Service_End
			, CASE WHEN WOH.Cancelled = 1 THEN 'CANCELLED'  
				WHEN WOH.Lost = 1 THEN 'LOST' 
				WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.Invoiced <> 0 OR WOH.CDT_done <> 0 OR WOH.Closed <> 0 THEN 'TESTING COMPLETED' 
				WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' 
					ELSE 'NOT SCHEDULED' END AS [Status]
			, WOH.Service_Type
			, WOH.No_ AS WO_no
			, WOL.Description
			, WOH.[Reason Code] AS Reason_Code
			, CON.[Name] AS SiteContact
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								AND WOL.Type  IN ('PANEL', 'TEST')
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
	WHERE CON.[Company No_] = @PARM_CLIENTID
		AND WOH.[Customer No_] IN (@PARM_FACILITYID)
		AND COALESCE(dbo.uf_NAV_DateClean(WOH.[Service End Date]), dbo.uf_NAV_DateClean(WOH.[Service Start Date])) BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.Service_Type <> 'LOST' 
		AND  WOH.[Reason Code] <> 'VARIANCE'
		--AND (((1 IN (@PARM_SERVICE) OR 2 IN (@PARM_SERVICE)) 
		--	AND WOH.service_type = 'AUDIO'
		--	AND WOL.No_ IN (SELECT panel_no COLLATE SQL_Latin1_General_CP1_CI_AS FROM @TBL_PANELS ))
		AND ((WOH.service_type = 'AUDIO' 
			AND 1 IN (@PARM_SERVICE)		-- AUDIO Only
			AND WOL.No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502'))
			--AND Description LIKE '%AUDIO%'			
			--AND (Description NOT LIKE '%RC%'
			--	AND Description NOT LIKE '%QNFT%' 
			--	AND Description NOT LIKE '%QLFT%' 
			--	AND Description NOT LIKE '%RespCLR%'))

			OR (WOH.service_type = 'AUDIO'			
				AND 2 IN (@PARM_SERVICE)	-- RESPFIT Only
				AND WOL.No_ IN ('3130','00010','00011','00501','00502','00503','00506',
								'1930','1940','00021','00022','00505','00501','00502','00503','00504'))
				--AND Description NOT LIKE '%AUDIO%'	
				--AND (Description LIKE '%RC%'										
				--	OR Description LIKE '%QNFT%' 
				--	OR Description LIKE '%QLFT%' 
				--	OR Description LIKE '%RespCLR%'))

			OR (WOH.service_type = 'DATASVCS'	AND 3 IN (@PARM_SERVICE))
			OR (WOH.service_type = 'MMP'		AND 4 IN (@PARM_SERVICE))
			OR (WOH.service_type = 'NESS'		AND 5 IN (@PARM_SERVICE))
			OR (WOH.service_type = 'OTHER'		AND 6 IN (@PARM_SERVICE))
			OR (WOH.service_type = 'PROSVCS'	AND 7 IN (@PARM_SERVICE))
			OR (WOH.service_type = 'XRAY	'	AND 8 IN (@PARM_SERVICE)))

) WO 
GROUP BY WO.Set_Code
		, WO.Cust_No
		, WO.Customer
		, WO.City
		, WO.State
		, WO.Service_Start
		, WO.Service_End
		, [Status]
		, WO.Description
		, WO.Service_Type
		, WO.Service_Date
		, WO.WO_no
		, WO.Reason_Code
		, WO.SiteContact
ORDER BY WO.Service_Start
		, WO.WO_no