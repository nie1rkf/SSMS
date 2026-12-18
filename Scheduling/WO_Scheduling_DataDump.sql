IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_RPR'))
DROP TABLE #TBL_RPR;

CREATE TABLE #TBL_RPR
(
	Customer_No		VARCHAR(30)
	, RPR_2019_Revenue	DEC(10,2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No	VARCHAR(30)
	, WO_CT		INT
)

INSERT INTO #TBL_RPR
	SELECT	WOH.[Customer No_]	AS Customer_No
			, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_2019_Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE YEAR(S.Service_Date) = 2019 
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type = 'AUDIO'
	GROUP BY WOH.[Customer No_]

--SELECT * FROM #TBL_RPR WHERE Customer_No = '229871'

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]	AS Customer_No
			, COUNT(*) AS WO_CT
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE ((S.Service_Date BETWEEN '6/28/2020' AND '12/26/2020'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED'))
		OR (S.Service_Date BETWEEN '12/29/2019' AND '6/27/2020'
		AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')))
		AND WOH.service_type = 'AUDIO'
		AND C.[Company No_] NOT IN ('100000', '100010')
	GROUP BY WOH.[Customer No_]

--SELECT * FROM #TBL_TEMP WHERE Customer_No = '155359'


SELECT 	C.[Company No_]	AS Company_No
	, C.[Company Name]		AS Company_Name
	, WOH.[Customer No_]	AS Customer_No
	, WOH.[Customer Name]	AS Customer_Name
	, WOH.No_				AS WO_No
	-- Add Previous WO_No
	, (	SELECT MAX([Service End Date]) 
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
			WHERE WOH1.[Customer No_] = WOH.[Customer No_]
				AND WOH1.[Service Start Date] < WOH.[Service Start Date]
				AND WOH1.variance <> 'MAKEUP'
				AND WOH1.service_type = 'AUDIO'
				AND S1.WO_Status = 'CLOSED') AS Previous_Service_Date
		, S.Service_Date		AS Current_Service_Date
		, S.WO_Status			AS WO_Status
		, RM.type				AS Region_Type
		, CASE WHEN COALESCE(WOL.WOL_Unit_Days, 0) >= 1 THEN COALESCE(WOL.WOL_Unit_Days, 0) ELSE 0 END	AS FULL_Days
		, CASE WHEN COALESCE(WOL.WOL_Unit_Days, 0) < 1 THEN COALESCE(WOL.WOL_Unit_Days, 0) ELSE 0 END	AS HALF_Days
		, COALESCE(WOL.WOL_OHS_Days, 0)	AS Tech_Days
		, CONVERT(DEC(10,2), R.RPR_2019_Revenue / T.WO_CT)	AS [2019_Revenue]

		, R.RPR_2019_Revenue
		, T.WO_CT

		, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS [2020_Revenue]
		, WOL.FULL_Unit_Amount
		, WOL.HALF_Unit_Amount
		, WOL.TECH_Amount
		, COALESCE(CONVERT(INT, H.EMP_CT / T.WO_CT), 0) AS EMP_CT
		, CC.cancellation_clause	AS Cancellation_Fee_Structure
		, C.regulatory_agency	AS Regulatory_Agency
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN #TBL_TEMP T ON T.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN #TBL_RPR R ON R.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	LEFT OUTER JOIN DataPipe_PROD.dbo.vw_EXM_Contact_Contract_to_Use CCU
			INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = CCU.Contract_No
		ON CCU.FirstContactNo = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN
		(
			SELECT	A.ORG2_ID
					, A.ORG9_ID
					, COUNT(DISTINCT A.EMPLOYEE_ID) AS EMP_CT 
			FROM DataPipe_PROD.dbo.HEARING A 
				INNER JOIN
					(
						SELECT	ORG2_ID
								, ORG9_ID
								, MAX(YEAR(TEST_DATE)) AS MAX_TEST_YEAR
						FROM DataPipe_PROD.dbo.HEARING
						WHERE YEAR(TEST_DATE) BETWEEN YEAR(GETDATE()) - 3 AND YEAR(GETDATE())
						GROUP BY ORG2_ID
								, ORG9_ID
					) M ON M.ORG9_ID = A.ORG9_ID
						AND M.MAX_TEST_YEAR = YEAR(A.TEST_DATE)
			GROUP BY A.ORG2_ID
					, A.ORG9_ID
		) H ON H.ORG2_ID = C.[Company No_] COLLATE Latin1_General_100_CI_AS
			AND H.ORG9_ID = C.No_ COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,2), SUM(FULL_Unit_Amount))	AS FULL_Unit_Amount
					, CONVERT(DEC(10,2), SUM(HALF_Unit_Amount))	AS HALF_Unit_Amount
					, CONVERT(DEC(10,1), SUM(TECH_Amount))		AS TECH_Amount
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN T.WOL_Item LIKE 'DAY-%' OR T.WOL_Item = 'XRAY MOBILE' THEN T.Price ELSE 0 END AS FULL_Unit_Amount
						, CASE	WHEN T.WOL_Item LIKE 'HDAY-%' THEN T.Price ELSE 0 END AS HALF_Unit_Amount
						, CASE	WHEN T.WOL_Item  = 'TECH FEE' THEN T.Price  ELSE 0 END AS TECH_Amount
						, CASE	WHEN T.WOL_Item LIKE '%DAY-%' OR T.WOL_Item = 'XRAY MOBILE' OR T.WOL_Item LIKE 'COVID SCR%'
								THEN CASE WHEN T.WOL_Item LIKE 'HDAY-%' THEN (T.WOL_BestLineItemTotal * Charge_Unit_day) * .5 ELSE T.WOL_BestLineItemTotal * Charge_Unit_day END ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN T.WOL_Item LIKE '%DAY-%' OR T.WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR T.WOL_Item LIKE 'COVID TECH%'
								THEN CASE WHEN T.WOL_Item LIKE 'HDAY-%' THEN (T.WOL_BestLineItemTotal * T.Charge_OHS_day) * .5 ELSE T.WOL_BestLineItemTotal * T.Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, WOL.No_ AS WOL_Item
							, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END 
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
							, CHARGE.OHS_day AS Charge_OHS_day
							, CHARGE.days AS Charge_Unit_day	
 							, WOL.Price
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
WHERE ((S.Service_Date BETWEEN '6/28/2020' AND '12/26/2020'
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED'))
	OR (S.Service_Date BETWEEN '12/29/2019' AND '6/27/2020'
	AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')))
	AND WOH.service_type = 'AUDIO'
	AND C.[Company No_] NOT IN ('100000', '100010')
ORDER BY C.[Company Name]
		, C.Name