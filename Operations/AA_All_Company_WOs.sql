
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_service_type	VARCHAR(20)
DECLARE	@PARM_ALL_WOC		VARCHAR(20)

SET @PARM_CLIENTID = '113020'
SET @PARM_FACILITYID = '303271'
SET @PARM_START = '1/1/2025'
SET @PARM_STOP = '12/31/2025'
SET @PARM_service_type = 'ALL'
SET @PARM_ALL_WOC = 'ALL'


IF @PARM_ALL_WOC = 'ALL'
BEGIN
	SELECT	DATENAME(MONTH, S.Service_Date) AS Month
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END AS Cust_Sort
			, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN WOC.[Customer No_] ELSE '*' + WOC.[Customer No_] END AS Cust_No
			, C.[Name] AS Cust_Name
			, C.City
			, C.County AS State
			, S.Service_Start_Date
			, S.Service_End_Date
			, S.WO_Status
			--, CASE WHEN S.WO_Status IN ('OPEN') THEN 'NOT SCHEDULED'
			--	WHEN S.WO_Status IN ('SERVICED', 'CLOSED') THEN 'TESTING COMPLETED' 
			--	ELSE S.WO_Status END AS [Status]
			, CASE	WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS', 'ON DEMAND') THEN
						CASE WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) < S.Service_Start_Date THEN 'SCHEDULED'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN S.Service_Start_Date AND S.Service_End_Date THEN 'ACTIVE'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) > S.Service_End_Date THEN 'TESTING COMPLETED' END
					WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
					WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
					WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS [Status]
			, CASE WHEN S.WO_Status NOT IN ('CANCELLED', 'OPEN') THEN CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL')) ELSE 0 END AS RPR_revenue
			, COALESCE(OHS.OHS_Days, 0)		AS OHS_Days
			, COALESCE(OHS.OHS_HDays, 0)	AS OHS_HDays
			, COALESCE(OHS.Tech_Days, 0)	AS Tech_Days
			, C.[Company No_] AS Company_No
			, C.[Company Name] AS Company_Name
			, WOH.[No_] AS WO_No 
			, WOH.service_type
			, WOH.[Account Administrator] AS CSC
			, WOH.region_no AS Region_No
			, RM.name AS Region_Name
			, STUFF((SELECT DISTINCT '|' + No_
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = woh.No_
						AND Type = 'CHARGE'
						AND (No_ LIKE 'DAY-%' OR No_ LIKE 'SALUX RENTAL%')
					FOR XML PATH('')),1,1,'') AS ChargeLine
	FROM  dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
		INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOC.[Customer No_]
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOC.[Customer No_]
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS OHS_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
						, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE C.[Company No_] = @PARM_CLIENTID
		--AND WOH.[Customer No_] IN (@PARM_FACILITYID)
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST')
		AND (WOH.service_type IN (@PARM_service_type) OR 'ALL' IN (@PARM_service_type))
	ORDER BY S.Service_Date
END
ELSE
BEGIN
	SELECT	DATENAME(MONTH, S.Service_Date) AS Month
			, 1 AS Cust_Sort
			, WOC.[No_] AS Cust_No
			, WOC.[Name] AS Cust_Name
			, WOC.City
			, WOC.County AS State
			, S.Service_Start_Date
			, S.Service_End_Date
			, S.WO_Status
			--, CASE WHEN S.WO_Status IN ('OPEN') THEN 'NOT SCHEDULED'
			--	WHEN S.WO_Status IN ('SERVICED', 'CLOSED') THEN 'TESTING COMPLETED' 
			--	ELSE S.WO_Status END AS [Status]
			, CASE	WHEN WOH.service_type IN ('DATASVCS', 'PROSVCS', 'ON DEMAND') THEN
						CASE WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) < S.Service_Start_Date THEN 'SCHEDULED'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN S.Service_Start_Date AND S.Service_End_Date THEN 'ACTIVE'
							 WHEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) > S.Service_End_Date THEN 'TESTING COMPLETED' END
					WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
					WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
					WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
					WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS [Status]
			, CASE WHEN S.WO_Status NOT IN ('CANCELLED', 'OPEN') THEN CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.[No_], 'OPEN', NULL, 'ALL')) ELSE 0 END AS RPR_revenue
			, COALESCE(OHS.OHS_Days, 0)		AS OHS_Days
			, COALESCE(OHS.OHS_HDays, 0)	AS OHS_HDays
			, COALESCE(OHS.Tech_Days, 0)	AS Tech_Days
			, WOC.[Company No_] AS Company_No
			, WOC.[Company Name] AS Company_Name
			, WOH.[No_] AS WO_No 
			, WOH.service_type 
			, WOH.[Account Administrator] AS CSC
			, WOH.region_no AS Region_No
			, RM.name AS Region_Name
			, STUFF((SELECT DISTINCT '|' + No_
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 'CHARGE'
						AND (No_ LIKE 'DAY-%' OR No_ LIKE 'SALUX RENTAL%')
					FOR XML PATH('')),1,1,'') AS ChargeLine
	FROM  dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		LEFT OUTER JOIN dbo.Examinetics$Contact WOC ON WOC.[No_] = WOH.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS OHS_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
						, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE WOC.[Company No_] = @PARM_CLIENTID
		AND WOH.[Customer No_] IN (@PARM_FACILITYID)
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST')
		AND (WOH.service_type IN (@PARM_service_type) OR 'ALL' IN (@PARM_service_type))
	ORDER BY S.Service_Date
END