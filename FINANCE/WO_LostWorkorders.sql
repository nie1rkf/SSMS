
DECLARE @PARM_StartLostDate	DATETIME
DECLARE @PARM_StopLostDate	DATETIME
DECLARE @PARM_SERVICES		VARCHAR(20)
DECLARE @PARM_REASONCODE	VARCHAR(20)
DECLARE @PARM_CSC			VARCHAR(65)

SET @PARM_StartLostDate		= '1/1/2025'
SET @PARM_StopLostDate		= '12/31/2025'
SET @PARM_SERVICES			= 'ALL'
SET @PARM_REASONCODE		= ''
SET @PARM_CSC				= 'ALYSIA.MOORE'


SELECT	Wk_Label
		, Wk
		, Comp_No
		, Company_Name
		, Cust_No
		, Customer_Name
		, WO_No
		, ServiceType
		, WO_Service_Year
		, WO_Service_Period
		, Service_Start_Date
		, Service_End_Date
		, LOST_Service_Year
		, LOST_Service_Period
		, LostDate
		, SalesPerson
		, CSC
		, AudioRev
		, MMPRev
		, XRAYRev
		, OtherRev
		, COALESCE(AudioRev, 0) + COALESCE(MMPRev, 0) + COALESCE(XRAYRev, 0) + COALESCE(OtherRev, 0) AS TotalRev
		, OHS_Days
		, OHS_HDays
		, Tech_Days
		, COALESCE(OHS_Days, 0) + COALESCE(OHS_HDays, 0) + COALESCE(Tech_Days, 0) AS Total_OHS_Days
		, Unit_Days
		, ReqUnit
		, Prior_WO_No
		, (SELECT [Service Start Date]	FROM dbo.[Examinetics$Work Order Header] WHERE No_ = Prior_WO_No) AS Prior_Service_Start_Date
		, (SELECT [Service End Date]	FROM dbo.[Examinetics$Work Order Header] WHERE No_ = Prior_WO_No) AS Prior_Service_End_Date
		, Reason
		, Warning_Reason
		, Modified_By
FROM
(
	SELECT	'P'  + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1) AS Wk_Label
			, D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1 AS Wk
			, C.[Company No_]			AS Comp_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Cust_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.No_					AS WO_No
			, WOH.service_type			AS ServiceType
			, D1.AccountingPeriodYear	AS WO_Service_Year
			, D1.AccountingPeriodNumber	AS WO_Service_Period
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, D.AccountingPeriodYear	AS LOST_Service_Year
			, D.AccountingPeriodNumber	AS LOST_Service_Period
			, WOH.date_lost				AS LostDate
			, CUS.[Salesperson Code]	AS SalesPerson
			, WOH.[Account Administrator] AS CSC
			, CONVERT(INT, CASE WHEN WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO')	THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')  ELSE 0 END) AS AudioRev
			, CONVERT(INT, CASE WHEN WOH.service_type = 'MMP'	THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END) AS MMPRev
			, CONVERT(INT, CASE WHEN WOH.service_type = 'XRAY'	THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END) AS XRAYRev
			, CONVERT(INT, CASE WHEN WOH.service_type NOT IN ('AUDIO', 'AUDIO NT', 'SSO') THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') ELSE 0 END) AS OtherRev
			, CONVERT(DEC(10,2), OHS.OHS_Days)	AS OHS_Days
			, CONVERT(DEC(10,2), OHS.OHS_HDays)	AS OHS_HDays
			, CONVERT(DEC(10,2), OHS.Tech_Days)	AS Tech_Days
			, CONVERT(DEC(10,2), OHS.Unit_Days)	AS Unit_Days
			, WOH.[Primary Unit No_]			AS ReqUnit
			, COALESCE((SELECT No_ FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
					--NULLIF(WOH.[Prior Work Order No_], '')
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, WOH.[Reason Code]		AS Reason
			, WOH.warning_reason	AS Warning_Reason
			, WOH.Modified_By
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D1 ON D1.FullDate = WOH.[Service Start Date]
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
				INNER JOIN 
					(
						SELECT	AccountingPeriodYear
								, AccountingPeriodNumber
								, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
						FROM MIS_Reports.dbo.Tableau_DimDate
						GROUP BY AccountingPeriodYear
								, AccountingPeriodNumber
					) M ON M.AccountingPeriodYear = D.AccountingPeriodYear
						AND M.AccountingPeriodNumber = D.AccountingPeriodNumber
			ON D.FullDate = WOH.date_lost
		-- Previous WO Information
		LEFT OUTER JOIN
			(
				SELECT	A.No_ AS WO_No
						, A.service_type
						, A.[Service Start Date] AS Service_Start_Date
						, A.[Service End Date] AS Service_End_Date
				FROM dbo.[Examinetics$Work Order Header] A
					INNER JOIN dbo.uv_WO_Status B ON B.WO_No = A.No_
				WHERE B.WO_Status NOT IN ('LOST', 'CANCELLED')
			) SP ON SP.WO_No = WOH.[Prior Work Order No_]
				AND SP.service_type	 = WOH.service_type
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
					, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
					, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
					, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(Unit_Days)))		AS Unit_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
						, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
						, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
						, CASE	WHEN CHARINDEX('DAY', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS Unit_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, WOL.No_ AS WOL_Item
							, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
											, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
													WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
													WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
													WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
													WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
							, CHARGE.OHS_day AS Charge_OHS_day
							, CHARGE.days	AS Charge_Unit_day
							, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) OHS ON OHS.WO_No = WOH.No_
	WHERE WOH.date_lost BETWEEN @PARM_StartLostDate AND @PARM_StopLostDate
		AND WOH.service_type IN (@PARM_SERVICES)
		AND WOH.[Reason Code] IN (@PARM_REASONCODE)
		AND S.WO_Status = 'LOST'
		AND WOH.[Reason Code] <> 'VARIANCE'
		AND WOH.[Account Administrator] IN (@PARM_CSC)
) T
ORDER BY LostDate