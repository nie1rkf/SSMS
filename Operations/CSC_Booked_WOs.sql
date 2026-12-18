
DECLARE @PARM_PERIOD		VARCHAR(31)
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_TEST_CATEGORY	VARCHAR(65)


SET @PARM_PERIOD		= 'PERIOD 3 2020'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_CSC			= 'TEAM EAST'
SET @PARM_TEST_CATEGORY	= 'ALL'


DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

--SELECT @PARM_START, @PARM_STOP	

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	CSC						VARCHAR(65)
	, WO_No					VARCHAR(20)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Service_Type			VARCHAR(20)
	, Unit_No				VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Verbal_Date			DATETIME
	, Verbal_Date_Delta		INT
	, Booked_Date			DATETIME
	, Booked_Date_Delta		INT
	, Less_Than_30			INT
	, Test_Category			VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Account Administrator]					AS CSC
			, WOH.no_									AS WO_No
			, C.[Company No_]							AS Company_No
			, C.[Company Name]							AS Company_Name
			, C.[No_]									AS Customer_No
			, C.[Name]									AS Customer_Name
			, WOH.service_type							AS Service_Type
			, WOH.[Primary Unit No_]					AS Unit_No
			, S.WO_Status								AS WO_Status
			, S.Service_Start_Date						AS Service_Start_Date
			, NULLIF(S.Service_End_Date	, '1/1/1753')	AS Service_End_Date
			, NULLIF(WOH.date_verbal		, '1/1/1753')	AS Verbal_Date
			, CASE	WHEN NULLIF(WOH.date_verbal, '1/1/1753') IS NULL THEN NULL
					ELSE DATEDIFF(d, WOH.date_verbal, WOH.[Service Start Date]) END AS Verbal_Date_Delta
			, NULLIF(WOH.date_booked		, '1/1/1753')	AS Booked_Date
			, CASE	WHEN NULLIF(WOH.date_booked, '1/1/1753') IS NULL THEN NULL
					ELSE DATEDIFF(d, WOH.date_booked, WOH.[Service Start Date]) END AS Booked_Date_Delta
			, CASE WHEN DATEDIFF(d, WOH.date_booked, WOH.[Service Start Date]) < 30 THEN 1 ELSE 0 END AS Less_Than_30
			, WOL.Test_Category
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WO_No
						, Test_Category
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  (W.[No_ Scheduled] > 0) -- AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
					FROM dbo.[Examinetics$Work Order Line] W
						INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0) -- AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
				) A
			) WOL ON WOL.WO_No = WOH.No_
	WHERE S.Service_Start_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN (@PARM_Service_Type)
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'VERBAL', 'REQUESTED')
		AND WOH.[Account Administrator] IN (@PARM_CSC)

SELECT *
FROM
(
	SELECT	DISTINCT T.CSC					
			, T.WO_No				
			, T.Company_No		
			, T.Company_Name		
			, T.Customer_No		
			, T.Customer_Name		
			, T.Service_Type
			, T.Unit_No	
			, T.WO_Status			
			, T.Service_Start_Date
			, T.Service_End_Date	
			, T.Verbal_Date		
			, T.Verbal_Date_Delta	
			, T.Booked_Date		
			, T.Booked_Date_Delta	
			, T.Less_Than_30
			, WOL.WOL_Unit_Days
			, WOL.WOL_OHS_Days
			, LTRIM(RTRIM(STUFF(
					(	SELECT DISTINCT ', ' + COALESCE(Test_Category, '')
						FROM #TBL_TEMP 
						WHERE WO_No = T.WO_No 
						FOR XML PATH('')),1,1,''
					))) AS Test_Category
	FROM #TBL_TEMP T
			-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE 'DAY-%' OR WOL_Item LIKE 'HDAY-%' OR WOL_Item = 'XRAY MOBILE') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE 'DAY-%' OR WOL_Item LIKE 'HDAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE')) 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
								, WOL.Type AS WOL_Type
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
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
							AND  WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
) X
WHERE (CHARINDEX(Test_Category, 'HEARING') > 0 AND @PARM_TEST_CATEGORY = 'HEARING')
	OR (Test_Category NOT LIKE '%HEARING%' AND @PARM_TEST_CATEGORY = 'SS')
	OR @PARM_TEST_CATEGORY = 'ALL'
ORDER BY CSC
		, Service_Type
		, Service_Start_Date
