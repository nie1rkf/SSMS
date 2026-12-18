DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_START			= '1/1/2025'
SET @PARM_STOP			= '12/31/2025'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	MON						VARCHAR(20)
	, Company_No			VARCHAR(12)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, City					VARCHAR(30)
	, State					VARCHAR(10)
	, Region_Type			VARCHAR(30)
	, WO_No					VARCHAR(20)
	, CSC					VARCHAR(65)
	, Service_Start			DATETIME
	, Service_End			DATETIME
	, WO_Status				VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Description			VARCHAR(800)
	, Total_Days			DEC(10,1)
	, OHS_Days				DEC(10,1)
	, OHS_HDays				DEC(10,1)
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT DATENAME(MONTH, S.Service_Date) AS MON
			, C.[Company No_]					AS Company_No
			, C.[Company Name]					AS Company_Name
			, woh.[Customer No_]				AS Customer_No
			, woh.[Customer Name]				AS Customer_Name
			, WOH.[Service City]				AS City
			, WOH.[Service State]				AS State
			, RM.type							AS Region_Type
			, WOH.No_							AS WO_No
			, WOH.[Account Administrator]		AS CSC
			, WOH.[Service Start Date]			AS Service_Start
			, WOH.[Service End Date]			AS Service_End
			, S.WO_Status
			, WOH.service_type					AS Service_Type
			--, WOL.Description
			, STUFF((SELECT DISTINCT ', ' + Description
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE  [Work Order No_] = WOH.No_
						AND Type IN ('PANEL', 'TEST')
						AND [No_ Scheduled] > 0
					FOR XML PATH('')),1,1,'') AS Description

			, COALESCE(OHS.OHS_Days, 0) + COALESCE(OHS.OHS_HDays, 0) AS Total_OHS_Days
			, COALESCE(OHS.OHS_Days, 0)			AS OHS_Days
			, COALESCE(OHS.OHS_HDays, 0)		AS OHS_HDays
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type IN ('PANEL', 'TEST')
													--AND WOL.[No_ Scheduled] > 0
		LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		-- Add Test Categories
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
					, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.Type IN ('PANEL')
						AND T.dp_table = 'SPIROMETRY'
						AND W.[No_ Scheduled] > 0

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.Type IN ('TEST')
						AND W.[No_ Scheduled] > 0
						AND T.dp_table = 'SPIROMETRY'

				) A
			) T1 ON T1.WO_No = WOH.No_

		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(OHS_Days))		AS OHS_Days
						, CONVERT(DEC(10,1), SUM(OHS_HDays))	AS OHS_HDays
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE 'DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Item LIKE 'HDAY-%' 
									THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS OHS_HDays
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
								, WOL.Type AS WOL_Type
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
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.Service_Type IN ('AUDIO', 'AUDIO NT')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		--AND WOH.No_ = '702424'

SELECT *
		, DATEDIFF(YEAR, SER
FROM #TBL_FINAL T
	LEFT OUTER JOIN 
		(
			SELECT	Org9_ID
					, MAX(TEST_DATE) AS MAX_TESTDATE
					, COUNT(*) AS EMP_CT
			FROM dbo.EXM_Clearance 
			WHERE Review_Category_ID = 2
			GROUP BY Org9_ID
		) C ON C.Org9_ID = T.Customer_No
