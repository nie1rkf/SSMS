
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_Supervisor VARCHAR(65)
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_OHS		VARCHAR(20)
DECLARE @WO_MilesFactor	DEC(10,1)
DECLARE @Tech_MilesFactor	DEC(10,1)

SET @PARM_PERIOD = 'Period 12 2026'
SET @PARM_CSC = 'LISA.SCHERMAN'
SET @PARM_Supervisor = '102337'
SET @PARM_SERVICE = 'AUDIO'
SET @PARM_OHS = '102095'
SET @WO_MilesFactor = 1.25
SET @Tech_MilesFactor = 1.3

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
--SELECT  @PARM_START, @PARM_STOP	

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Techs'))
DROP TABLE #TBL_Techs;

CREATE TABLE #TBL_Techs
(
	Supervisor_No		VARCHAR(20)
	, Supervisor		VARCHAR(50)
	, RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, RSE_NAME			VARCHAR(50)
	, Resource_Group_Sort	INT
	, Resource_Group	VARCHAR(20)
	, Tech_Rank			INT
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, City				VARCHAR(30)	
	, ST				VARCHAR(30)
	, ZipCode			VARCHAR(10)
	, WeekOf			DATETIME
	, DTE				DATETIME
	, Plan_ProductionDays	DEC(10,1)
	, Placeholder		INT
	, Region_CSC		VARCHAR(65)
)

CREATE CLUSTERED INDEX IX_TBL_Techs ON #TBL_Techs (RSE_No, DTE);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ProdDays'))
DROP TABLE #TBL_ProdDays;

CREATE TABLE #TBL_ProdDays
(
	RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WO_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Company_Name	VARCHAR(50)
	, Facility_Count	INT
	, Service_City	VARCHAR(100)
	, Service_State	VARCHAR(10)
	, Service_Zip	VARCHAR(10)
	, WeekOf		DATETIME
	, DTE			DATETIME
	, Start_Actual	VARCHAR(10)
	, Stop_Actual	VARCHAR(10)
	, Screen_Start	VARCHAR(10)
	, Screen_Stop	VARCHAR(10)
	, Purpose		VARCHAR(20)
	, Purpose_Label	VARCHAR(10)
	, Duration_Hrs	DEC(10,2)
	, Screening_Hrs DEC(10,2)
	, RSE_Prod_Days	DEC(10,1)
	, WOL_Prod_Days	DEC(10,2)
	, Unit_No		VARCHAR(20)
	, CSC	VARCHAR(65)
)

CREATE CLUSTERED INDEX IX_TBL_ProdDays ON #TBL_ProdDays (RSE_No, DTE, WO_No);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEST_Category'))
DROP TABLE #TBL_TEST_Category;

CREATE TABLE #TBL_TEST_Category
(
	RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WeekOf		DATETIME
	, TEST_Category	VARCHAR(20)
)

CREATE CLUSTERED INDEX IX_TBL_TEST_Category ON #TBL_TEST_Category (RSE_No, WeekOf);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TimeOff'))
DROP TABLE #TBL_TimeOff;

CREATE TABLE #TBL_TimeOff
(
	RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, DTE			DATETIME
	, Purpose		VARCHAR(20)
	, Purpose_Label	VARCHAR(10)
	, TimeOff_Days	DEC(10,1)
)

CREATE CLUSTERED INDEX IX_TBL_TimeOff ON #TBL_TimeOff (RSE_No, DTE);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Supervisor_No		VARCHAR(20)
	, Supervisor		VARCHAR(50)
	, Region_CSC		VARCHAR(65)
	, RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, RSE_NAME			VARCHAR(50)
	, Resource_Group_Sort	INT
	, Resource_Group	VARCHAR(20)
	, Tech_Rank			INT
	, City				VARCHAR(30)
	, ST				VARCHAR(30)
	, ZipCode			VARCHAR(10)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, WeekOf			DATETIME
	, DTE				DATETIME
	, DTE_ROW_No		INT
	, WO_No				VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WO_ROWNo			INT
	, Company_Name		VARCHAR(50)
	, Facility_Count	INT
	, Service_City		VARCHAR(100)
	, Service_State		VARCHAR(10)
	, Service_Zip		VARCHAR(10)
	, Purpose			VARCHAR(20)
	, Purpose_Label		VARCHAR(10)
	, Start_Actual		VARCHAR(10)
	, Stop_Actual		VARCHAR(10)
	, Screen_Start		VARCHAR(10)
	, Screen_Stop		VARCHAR(10)
	, Duration_Hrs		DEC(10,2)
	, Screening_Hrs		DEC(10,2)
	, Plan_ProductionDays DEC(10,1)
	, RSE_Prod_Days		DEC(10,1)
	, WOL_Prod_Days		DEC(10,2)
	, TimeOff_Days		DEC(10,1)
	, Total_Days		DEC(10,1)
	, DisplayLabel		VARCHAR(20)
	, DurationLabel		VARCHAR(20)
	, Unit_No			VARCHAR(20)
	, CSC				VARCHAR(65)
	, CSC_Label			VARCHAR(5)
	, TEST_Category		VARCHAR(800)
)

CREATE CLUSTERED INDEX IX_TBL_FINAL ON #TBL_FINAL (RSE_No, WeekOf, DTE);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WeekAgg'))
DROP TABLE #TBL_WeekAgg;

CREATE TABLE #TBL_WeekAgg
(
	RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WeekOf		DATETIME
	, Company_Name	VARCHAR(500)
	, Service_City	VARCHAR(500)
	, Service_State	VARCHAR(500)
	, Service_Zip	VARCHAR(10)
	, Unit_No		VARCHAR(500)
	, CSC			VARCHAR(500)
	, CSC_Label		VARCHAR(500)
)
CREATE CLUSTERED INDEX IX_TBL_WeekAgg ON #TBL_WeekAgg (RSE_No, WeekOf);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')
				AND O.id = object_id(N'tempdb..#TBL_LastDayTravel'))
DROP TABLE #TBL_LastDayTravel;

CREATE TABLE #TBL_LastDayTravel
(
	RSE_No		VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WeekOf	DATETIME
	, LastWOToTech_Miles	INT
)
CREATE CLUSTERED INDEX IX_TBL_DayTravel ON #TBL_LastDayTravel (RSE_No, WeekOf);

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')
				AND O.id = object_id(N'tempdb..#TBL_DayTravel'))
DROP TABLE #TBL_DayTravel;

CREATE TABLE #TBL_DayTravel
(
	RSE_No		VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WeekOf	DATETIME
	, WO_Miles	INT
)
CREATE CLUSTERED INDEX IX_TBL_DayTravel ON #TBL_DayTravel (RSE_No, WeekOf);


INSERT INTO #TBL_Techs
	SELECT	T.Supervisor_No
			, T.Supervisor
			, T.RSE_No
			, T.RSE_NAME
			, T.Resource_Group_Sort
			, T.Resource_Group
			, T.Tech_Rank
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, T.City
			, T.ST
			, T.ZipCode
			, D.WeekOf
			, D.FullDate AS DTE
			, D.ProductionDays AS Plan_ProductionDays
			, T.Placeholder
			, T.Region_CSC
	FROM
	(
		SELECT	DISTINCT COALESCE(NULLIF(E.[Supervisor ID], ''), '101109') AS Supervisor_No
				, COALESCE(NULLIF(SUP.[Last Name] + ', ' + SUP.[First Name], ''), 'Gardner, Merle') AS Supervisor
				, R.No_ AS RSE_No 
				, E.[Last Name] + CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END + CASE WHEN E.Blocked = 1 THEN ' (Term)' ELSE '' END AS RSE_NAME
				, CASE	WHEN R.placeholder = 1 OR CHARINDEX('NURSE', E.[Last Name] + CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END) > 0 THEN 2
						WHEN CHARINDEX('COVID', R.[Resource Group No_]) > 0 THEN 3
						WHEN CHARINDEX('OHS', R.[Resource Group No_]) > 0 THEN 1
						ELSE 4 END AS Resource_Group_Sort
				, CASE	WHEN R.placeholder = 1 OR CHARINDEX('NURSE', COALESCE(E.[Last Name] + CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END, R.Name)) > 0 THEN 'Placeholder'
						WHEN CHARINDEX('COVID', R.[Resource Group No_]) > 0 THEN 'Contractor' 
						WHEN CHARINDEX('OHS', R.[Resource Group No_]) > 0 THEN 'OHS Tech' 
						ELSE 'MMP Staff' END AS Resource_Group
				, COALESCE(NULLIF(R.[rank], 0), 9) AS Tech_Rank
				, COALESCE(NULLIF(E.[Employment Date], '17530101'), '19000101') AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
				, R.blocked AS Blocked
				, NULLIF(E.City, '') AS City
				, NULLIF(E.County, '') AS ST
				, NULLIF(LEFT(E.[Post Code], 5), '') AS ZipCode
				, R.placeholder AS Placeholder
				, TT.Region_CSC
		FROM dbo.Examinetics$Resource R
			INNER JOIN dbo.Examinetics$Employee E 
					LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
						ON E.No_ = R.No_
			INNER JOIN
				(
					SELECT 	DISTINCT No_	AS OHS_ID
							, DATEADD(DAY, 1 - DATEPART(WEEKDAY, [Date]), [Date]) AS WeekOf
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE Date BETWEEN @PARM_START AND @PARM_STOP
						AND Type = 1
						AND No_ <> ''
				) S ON S.OHS_ID = R.No_
			LEFT OUTER JOIN
				(
					SELECT B.RSE_No
							, [owner] AS Region_CSC
						FROM dbo.[Examinetics$region_mgmt] A
							INNER JOIN
								(
									SELECT	RR.target	AS RSE_No
												, MIN(RM.region_no) AS Region_No
												, MAX(RM.productivity) AS MAX_Productivity
										FROM dbo.Examinetics$region_mgmt RM
											INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
										WHERE RM.date_start <= @PARM_START
											AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
											AND RR.type = 'PERSON'
										GROUP BY RR.target
								) B ON B.Region_No = A.region_no
				) TT ON TT.RSE_No = R.No_
		WHERE R.No_  IN (@PARM_OHS)
	) T
		CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D
	WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
	--	AND D.DayNumberOfWeek NOT IN (1,7)

	--SELECT * FROM #TBL_Techs --where RSE_No = '100948'

INSERT INTO #TBL_ProdDays
	SELECT DISTINCT R.RSE_No			
			, R.WO_No			
			, R.Company_Name
			, R.Facility_Count
			, R.Service_City
			, R.Service_State
			, R.Service_Zip
			, R.WeekOf
			, R.DTE			
			, R.Start_Actual
			, R.Stop_Actual
			, R.Screen_Start
			, R.Screen_Stop
			, R.Purpose		
			, R.Purpose_Label	
			, R.Duration_Hrs
			, R.Screening_Hrs
			, R.RSE_Prod_Days	
			, CASE WHEN R.Purpose = 'SHIFT' THEN WOL.WOL_OHS_Days ELSE 0 END AS WOL_OHS_Days	
			, R.Unit_No		
			, CASE WHEN DATEPART(WEEKDAY, DTE) NOT IN (1,7) THEN WOL.CSC END AS CSC
	FROM
	(
		-- RSE_OHS_Days & RSE_UNIT_Days
		SELECT	RSE_No
				, WO_No
				, Company_Name
				, Facility_Count
				, Service_City
				, Service_State
				, Service_Zip
				, WeekOf
				, DTE
				, Start_Actual
				, Stop_Actual
				, Screen_Start
				, Screen_Stop
				, Purpose
				, Purpose_Label
				, SUM(Duration_Actual - Break_Time) as Duration_Hrs
				, SUM(Screening_Hrs) AS Screening_Hrs
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= Contract_Day THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS RSE_PROD_Days
				, Unit_No
		FROM
		(
			SELECT	RSE.No_ AS RSE_No
					, NULLIF(RSE.[Work Order No_], 'NON-WO TIME') AS WO_No
					, NULLIF(C.[Company Name], 'EXAMINETICS') AS Company_Name
					, WOC.Facility_Count
					, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE WOH.[Service City] END	AS Service_City
					, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE WOH.[Service State] END	AS Service_State
					, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE NULLIF(LEFT(WOH.[Service Post Code], 5), '') END	AS Service_Zip
					, DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) AS WeekOf
					, RSE.Date AS DTE
					, RSE.Purpose
					, CASE Purpose
						WHEN 'SHIFT' THEN 'S' 
						WHEN 'TRAVEL' THEN 'TV' 
						WHEN 'DRIVE' THEN 'D' END AS Purpose_Label
					, CC.half_day AS Contract_Day
					, CONVERT(VARCHAR(5), CONVERT(TIME, MIS_Reports.[dbo].[uf_NAV_TimeClean](RSE.[start_actual]))) AS Start_Actual
					, CONVERT(VARCHAR(5), CONVERT(TIME, MIS_Reports.[dbo].[uf_NAV_TimeClean](RSE.[stop_actual]))) AS Stop_Actual
					, CONVERT(VARCHAR(5), CONVERT(TIME, MIS_Reports.[dbo].[uf_NAV_TimeClean](RSE.[screening_start]))) AS Screen_Start
					, CONVERT(VARCHAR(5), CONVERT(TIME, MIS_Reports.[dbo].[uf_NAV_TimeClean](RSE.[screening_stop]))) AS Screen_Stop
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_Actual], RSE.[stop_Actual]), 0) AS Duration_Actual
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time), 0) AS Break_Time
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) AS Screening_Hrs
					, STUFF((SELECT DISTINCT '|' + CASE WHEN Description = 'Cotton Dust' THEN 'OTG' ELSE Description END
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
							WHERE [Work Order No_] = RSE.[Work Order No_]
								AND Date = RSE.Date
								AND Purpose = 'SHIFT'
								AND Type = 2
								AND No_ <> ''
							FOR XML PATH('')),1,1,''
							) AS Unit_No
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contract CC ON CC.contract_no = WOH.contract_no
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, COUNT(*) AS Facility_Count
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers]
								GROUP BY [Work Order No_]
							) WOC ON WOC.WO_No = WOH.No_
					ON WOH.No_ = RSE.[Work Order No_]
						AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
			WHERE (RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.No_ <> ''
				AND RSE.Type = 1
				--AND WOH.service_type IN (@PARM_SERVICE)
				AND WOH.[Account Administrator] IN (@PARM_CSC))
					OR (RSE.Date BETWEEN @PARM_START AND @PARM_STOP
						AND RSE.No_ <> ''
						AND RSE.Type = 1
						AND WOH.No_ = 'NON-WO TIME')

		) A
		GROUP BY RSE_No
				, WO_No
				, Company_Name
				, Facility_Count
				, Service_City
				, Service_State
				, Service_Zip
				, WeekOf
				, DTE
				, Start_Actual
				, Stop_Actual
				, Screen_Start
				, Screen_Stop
				, Purpose
				, Purpose_Label
				, Contract_Day
				, Unit_No
	) R
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CSC
						, CONVERT(DEC(10,2), ROUND(SUM(WOL_OHS_Days) / RSE_CT, 2))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CSC
							, RSE_CT
							, CASE	WHEN WOL_Item = 'COVID TECH CONTRACT' THEN RSE_CT
									WHEN WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%'
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOH.[Account Administrator] AS CSC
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
								, RSE.RSE_CT
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							LEFT OUTER JOIN
								(
									SELECT	[Work Order No_] AS WO_No
											, COUNT(No_) AS RSE_CT
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
									WHERE No_ <> ''
										AND Purpose = 'SHIFT'	
										AND Type = 1
									GROUP BY [Work Order No_]
								) RSE ON RSE.WO_No = WOL.[Work Order No_]
						WHERE WOL.Type = 'CHARGE'
							AND WOL.[Billing Option] = 'BILLABLE'
							AND WOL.Price > 0
					) T
				) B	
				GROUP BY B.WO_No
						, B.CSC
						, B.RSE_CT
			) WOL ON WOL.WO_No = R.WO_No

		--SELECT * FROM #TBL_ProdDays WHERE RSE_No = '102081'

INSERT INTO #TBL_TEST_Category
	SELECT	DISTINCT T.RSE_No
			, T.WeekOf
			, WOL.TEST_Category
	FROM #TBL_ProdDays T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE T.dp_table
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'SPIROMETRY'	THEN 'PFT'
							WHEN 'CVISIT'		THEN 'Vitals'
							WHEN 'VISION'		THEN 'Vision'
							WHEN 'RESPFIT'		THEN CASE	WHEN CHARINDEX('QLFT', T.name) > 0 THEN 'QLFT'
															WHEN CHARINDEX('QNFT', T.name) > 0 THEN 'QNFT' ELSE 'RESPFIT' END
							WHEN 'EXM_Clearance' THEN CASE	WHEN CHARINDEX('Clearance', T.name) > 0 THEN 'CLR' END
							ELSE T.dp_table END AS TEST_Category
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE TYPE = 'PANEL'
					AND W.[Billing Option] <> 'CANCELLED'
					AND T.dp_table NOT IN ('QUESTIONNAIRE', '')

				UNION ALL
				SELECT	DISTINCT W.[Work Order No_]	AS WO_No
						, CASE T.dp_table
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'SPIROMETRY'	THEN 'PFT'
							WHEN 'CVISIT'		THEN 'Vitals'
							WHEN 'VISION'		THEN 'Vision'
							WHEN 'RESPFIT'		THEN CASE	WHEN CHARINDEX('QLFT', T.name) > 0 THEN 'QLFT'
															WHEN CHARINDEX('QNFT', T.name) > 0 THEN 'QNFT' ELSE 'RESPFIT' END
							WHEN 'EXM_Clearance' THEN CASE	WHEN CHARINDEX('Clearance', T.name) > 0 THEN 'CLR' END
							ELSE T.dp_table END AS TEST_Category
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE TYPE = 'TEST'
					AND W.[Billing Option] <> 'CANCELLED'
					AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
			) WOL ON WOL.WO_No = T.WO_No
	WHERE T.Purpose = 'SHIFT'

--	SELECT * FROM #TBL_TEST_Category
--============================================================================================================================================
	INSERT INTO #TBL_TimeOff
		-- 'HOLIDAY' and 'PROD_OFF_PTO' 
		SELECT	T.RSE_No AS RSE_No
				, H.holiday AS DTE
				, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS Purpose
				, CASE WHEN H.field = 0 THEN 'H' ELSE 'P' END AS Purpose_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM 
		(
			SELECT DISTINCT RSE_No
					, Employment_Date
			FROM #TBL_Techs
		) T
			INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
		WHERE T.Employment_Date <= H.holiday

	INSERT INTO #TBL_TimeOff
		-- Time Off Days
		SELECT	RSE.No_ AS RSE_No
				, RSE.[Date] AS DTE
				, RSE.Purpose
				, CASE	WHEN RSE.Purpose IN ('LOA', 'PTO') THEN RSE.Purpose 
						--WHEN RSE.Purpose = 'PTO' THEN LEFT(RSE.Purpose, 1) + '\' + CONVERT(VARCHAR(5), CONVERT(DEC(10,1), RSE.Duration))
						ELSE LEFT(RSE.Purpose, 1) END AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
														AND OS.type = 'RESSCHED_TYPE'
														AND OS.productive_time = 0
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_
										AND A.DTE = RSE.[Date]
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
			AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)
			AND A.DTE IS NULL

		-- 'TRAINING'
		UNION ALL
		SELECT	RSE.No_ AS RSE_No
				, RSE.[Date] AS DTE
				, 'TRAINING' AS Purpose
				, 'T' AS Purpose_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_
										AND A.DTE = RSE.[Date]
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'TRAINING'
			AND A.DTE IS NULL

	INSERT INTO #TBL_TimeOff
		-- ROTATION Days
		SELECT	DISTINCT RSE.No_ AS RSE_No
				, D.FullDate
				, RSE.Purpose
				, 'R' AS Purpose_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN 		
				(
					SELECT DISTINCT RSE_No
							, Employment_Date
					FROM #TBL_Techs
				) T ON T.RSE_No = RSE.No_
			FULL OUTER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.WeekOf = RSE.Date
											AND D.DayNumberOfWeek NOT IN (1, 7)
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_
										AND A.DTE = D.FullDate
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'ROTATION'
			AND A.DTE IS NULL

INSERT INTO #TBL_FINAL
	SELECT	T.Supervisor_No
			, T.Supervisor
			, T.Region_CSC
			, T.RSE_No
			, T.RSE_NAME
			, T.Resource_Group_Sort
			, T.Resource_Group
			, T.Tech_Rank
			, T.City
			, T.ST
			, T.ZipCode
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, T.WeekOf
			, T.DTE
			, ROW_NUMBER() OVER (PARTITION BY T.RSE_No, T.DTE ORDER BY T.DTE) AS DTE_ROW_No
			, S.WO_No
			, CASE WHEN S.WO_No IS NOT NULL THEN ROW_NUMBER() OVER (PARTITION BY S.RSE_No, S.WO_No ORDER BY S.DTE) END AS WO_ROWNo
			, S.Company_Name
			, F.Facility_Count
			, S.Service_City
			, S.Service_State
			, S.Service_Zip
			, CASE	WHEN O.Purpose_Label = 'R' AND COALESCE(S.RSE_Prod_Days, 0) > 0 THEN 'ROTSHIFT' 
					WHEN T.DTE>= T.Termination_Date AND COALESCE(O.Purpose, S.Purpose) IS NULL THEN 'TERM'
					ELSE COALESCE(O.Purpose, S.Purpose) END AS Purpose
			, CASE	WHEN (T.DTE < T.Employment_Date OR T.DTE>= T.Termination_Date) AND COALESCE(O.Purpose, S.Purpose) IS NULL THEN 'X' 
					ELSE COALESCE(O.Purpose_Label, S.Purpose_Label, '') END AS Purpose_Label
			, S.Start_Actual
			, S.Stop_Actual
			, S.Screen_Start
			, S.Screen_Stop
			, COALESCE(S.Duration_Hrs, 0) AS Duration_Hrs
			, COALESCE(S.Screening_Hrs, 0) AS Screening_Hrs
			, T.Plan_ProductionDays
			, COALESCE(S.RSE_Prod_Days, 0) AS RSE_Prod_Days
			, COALESCE(S.WOL_Prod_Days, 0) AS WOL_Prod_Days
			, COALESCE(O.TimeOff_Days, 0) AS TimeOff_Days
			, CASE WHEN O.Purpose_Label = 'R' AND COALESCE(S.RSE_Prod_Days, 0) > 0 THEN COALESCE(S.RSE_Prod_Days, 0) ELSE COALESCE(S.RSE_Prod_Days, 0) + COALESCE(O.TimeOff_Days, 0) END AS Total_Days
				
			, CASE	WHEN T.DTE < T.Employment_Date OR T.DTE>= T.Termination_Date THEN 'X'
					--WHEN O.Purpose_Label = 'R' AND COALESCE(S.RSE_Prod_Days, 0) > 0 THEN 'R/' + CONVERT(VARCHAR(5), S.RSE_Prod_Days) 
					WHEN S.Purpose_Label = 'S' THEN CONVERT(VARCHAR(20),S.Screen_Start + CHAR(10) + S.Screen_Stop) 
					ELSE COALESCE(O.Purpose_Label, S.Purpose_Label) END AS DisplayLabel
				
			, CASE	WHEN T.DTE < T.Employment_Date THEN 'X'
					WHEN S.Purpose_Label IN ('D', 'S') THEN CONVERT(VARCHAR(3), CONVERT(INT, ROUND(S.Duration_Hrs, 0)))
					ELSE O.Purpose_Label END AS DurationLabel
			, S.Unit_No
			, S.CSC
			, LEFT(S.CSC, 1) + SUBSTRING(S.CSC, CHARINDEX('.', S.CSC) + 1, 1) AS CSC_Label
			, STUFF((	SELECT DISTINCT '|' + TEST_Category
						FROM #TBL_TEST_Category
						WHERE RSE_No = T.RSE_No
							AND WeekOf = T.WeekOf
						FOR XML PATH('')),1,1,'') AS TEST_Category
	FROM #TBL_Techs T
		LEFT OUTER JOIN #TBL_ProdDays S ON S.RSE_No = T.RSE_No
									AND S.DTE = T.DTE
		LEFT OUTER JOIN #TBL_TimeOff O ON O.RSE_No = T.RSE_No
									AND O.DTE = T.DTE
		LEFT OUTER JOIN 
			(
				SELECT	RSE_No
						, WeekOf
						, SUM(Facility_Count) AS Facility_Count
				FROM
				(				
					SELECT	DISTINCT RSE_No
							, WeekOf
							, Company_Name
							, Facility_Count
					FROM #TBL_ProdDays
				) F1
				GROUP BY RSE_No
						, WeekOf
			) F ON F.RSE_No = T.RSE_No
				AND F.WeekOf = T.WeekOf

--SELECT * FROM #TBL_FINAL WHERE RSE_No = '102408' AND dte = '2021-05-25 00:00:00.000' ORDER BY DTE

-- Pre-aggregate the per-(RSE_No, WeekOf) string rollups ONCE instead of running
-- a correlated FOR XML subquery per output row in the final SELECT.
INSERT INTO #TBL_WeekAgg
	SELECT	X.RSE_No
			, X.WeekOf
			, REPLACE(STUFF((SELECT DISTINCT '|' + Company_Name
							FROM #TBL_FINAL
							WHERE RSE_No = X.RSE_No
								AND WeekOf = X.WeekOf
								AND Purpose = 'SHIFT'
								AND COALESCE(Company_Name, '') <> ''
							FOR XML PATH('')),1,1,''), '&amp;', '') AS Company_Name
			, (SELECT TOP 1 Service_City
				FROM #TBL_FINAL
				WHERE RSE_No = X.RSE_No 
					AND WeekOf = X.WeekOf 
					AND COALESCE(Service_City, '') <> '') AS Service_City
			, STUFF((SELECT DISTINCT '|' + Service_State
					FROM #TBL_FINAL
					WHERE RSE_No = X.RSE_No 
						AND WeekOf = X.WeekOf 
						AND COALESCE(Service_State, '') <> ''
					FOR XML PATH('')),1,1,'') AS Service_State
			, (SELECT TOP 1 Service_Zip
				FROM #TBL_FINAL
				WHERE RSE_No = X.RSE_No 
					AND WeekOf = X.WeekOf 
					AND COALESCE(Service_Zip, '') <> '') AS Service_Zip
			, STUFF((SELECT DISTINCT '|' + Unit_No
					FROM #TBL_FINAL
					WHERE RSE_No = X.RSE_No 
						AND WeekOf = X.WeekOf 
						AND COALESCE(Unit_No, '') <> ''
					FOR XML PATH('')),1,1,'') AS Unit_No
			, STUFF((SELECT DISTINCT '|' + CSC
					FROM #TBL_FINAL
					WHERE RSE_No = X.RSE_No
						AND WeekOf = X.WeekOf
						AND CSC <> ''
					FOR XML PATH('')),1,1,'') AS CSC
			, STUFF((SELECT DISTINCT '|' + CSC_Label
					FROM #TBL_FINAL
					WHERE RSE_No = X.RSE_No
						AND WeekOf = X.WeekOf
						AND CSC <> ''
					FOR XML PATH('')),1,1,'') AS CSC_Label
	FROM
	(
		SELECT DISTINCT RSE_No, WeekOf
		FROM #TBL_FINAL
	) X

-- Consecutive-day travel: miles from each workday's service site to the NEXT calendar day's site
-- (Mon->Tue, Tue->Wed, ... Fri->Sat). Source day restricted to Mon-Fri; INNER JOIN means a row
-- exists only when the next calendar day also has a site, so non-adjacent days yield NULL miles.
INSERT INTO #TBL_DayTravel
	SELECT	RSE_No
			, WeekOf
			, SUM(COALESCE(WO_Miles, 0)) AS WO_Miles
	FROM
	(
		SELECT	D.RSE_No
				, D.WeekOf
				, D.DTE
				, D.Service_Zip
				, D.Next_Service_Zip
				, CASE WHEN TRY_CONVERT(FLOAT, z3.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z3.LONGITUDE) IS NOT NULL
						AND TRY_CONVERT(FLOAT, z4.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z4.LONGITUDE) IS NOT NULL
					THEN COALESCE(CONVERT(INT, (geography::Point(TRY_CONVERT(FLOAT, z3.LATITUDE), TRY_CONVERT(FLOAT, z3.LONGITUDE), 4326)
							.STDistance(geography::Point(TRY_CONVERT(FLOAT, z4.LATITUDE), TRY_CONVERT(FLOAT, z4.LONGITUDE), 4326))/ 1609.344) * @WO_MilesFactor), 0) END AS WO_Miles
		FROM
		(
			SELECT	RSE_No
					, WeekOf
					, DTE
					, Service_Zip
					, LEAD(Service_Zip) OVER (PARTITION BY RSE_No, WeekOf ORDER BY DTE) AS Next_Service_Zip
			FROM
			(
				SELECT	RSE_No
						, WeekOf
						, DTE
						, MIN(Service_Zip) AS Service_Zip
				FROM #TBL_FINAL
				WHERE Purpose = 'SHIFT'
					AND COALESCE(Service_Zip, '') <> ''
					AND DATEPART(WEEKDAY, DTE) BETWEEN 2 AND 6
				GROUP BY RSE_No
						, WeekOf
						, DTE
			) A
		) D
			LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z3 ON z3.ZIP_CODE = D.Service_Zip COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z4 ON z4.ZIP_CODE = D.Next_Service_Zip COLLATE Latin1_General_100_CI_AS
	) X
	GROUP BY RSE_No
		, WeekOf 

INSERT INTO #TBL_LastDayTravel
	SELECT	RSE_No
			, WeekOf
			, CASE	WHEN TRY_CONVERT(FLOAT, z3.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z3.LONGITUDE) IS NOT NULL
						AND TRY_CONVERT(FLOAT, z4.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z4.LONGITUDE) IS NOT NULL
					THEN COALESCE(CONVERT(INT, (geography::Point(TRY_CONVERT(FLOAT, z3.LATITUDE), TRY_CONVERT(FLOAT, z3.LONGITUDE), 4326)
						.STDistance(geography::Point(TRY_CONVERT(FLOAT, z4.LATITUDE), TRY_CONVERT(FLOAT, z4.LONGITUDE), 4326))/ 1609.344) * @Tech_MilesFactor), 0) END AS LastWOToTech_Miles
	FROM
	(
		SELECT	T.RSE_No
				, T.WeekOf
				, T.DTE
				, MIN(T.Service_Zip) AS Service_Zip
				, OHS.ZipCode AS Tech_ZipCode
		FROM #TBL_FINAL T
			INNER JOIN #TBL_Techs OHS ON OHS.RSE_No = T.RSE_No
									AND OHS.DTE = T.DTE
			INNER JOIN
				(
					SELECT RSE_No
							, WeekOf
							, MAX(DTE) AS MAX_DTE
					FROM #TBL_FINAL
					WHERE Purpose = 'SHIFT'
					GROUP BY RSE_No
							, WeekOf
				) M ON M.RSE_No = T.RSE_No
					AND M.MAX_DTE = T.DTE
		WHERE T.Purpose = 'SHIFT'
			AND COALESCE(T.Service_Zip, '') <> ''
			AND DATEPART(WEEKDAY, T.DTE) BETWEEN 2 AND 6
		GROUP BY T.RSE_No
				, T.WeekOf
				, T.DTE
				, OHS.ZipCode 
	) X
		LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z3 ON z3.ZIP_CODE = X.Service_Zip COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z4 ON z4.ZIP_CODE = X.Tech_ZipCode COLLATE Latin1_General_100_CI_AS

SELECT	Supervisor_No
		, Supervisor
		, Region_CSC
		, RSE_No				
		, RSE_NAME
		, Resource_Group_Sort			
		, Resource_Group
		, Tech_Rank
		, City				
		, ST
		, ZipCode
		, Employment_Date	
		, Termination_Date
		, WK_Num	
		, WeekOf			
		, DTE
		, DTE_ROW_No
		, Date_Label
		, WO_No
		, WO_ROWNo
		, Company_Name
		, Facility_Count
		, Service_City
		, Service_State
		, Service_Zip
		, Tech_Miles
		, WO_Miles
		, LastWOToTech_Miles
		, CASE WHEN CHARINDEX(ST, Service_State) = 0 THEN '#fc0000' ELSE '#000000' END AS State_Color
		, Purpose			
		, Purpose_Label
		, Sch_SHIFT
		, Plan_ProductionDays
		, RSE_Prod_Days			
		, WOL_Prod_Days			
		, TimeOff_Days		
		, Total_Days		
		, DisplayLabel
		, CASE  WHEN DOW IN ('Saturday', 'Sunday') OR DisplayLabel = 'D' THEN '#dcdcdc' -- Gray
				WHEN DisplayLabel IS NULL THEN '#00fc00' -- Green
				WHEN Purpose = 'PTO' THEN '#fffacd' -- Chiffon
				ELSE '#ffffff' END AS DisplayBackGroundColor
		, WO_Revenue
		, Unit_No
		, CSC
		, CASE WHEN CSC <> Region_CSC THEN '#FFFF00' ELSE '#FFFFFF' END AS CSC_Color
		, CSC_Label
		, Total_Hrs
		, TEST_Category
		, CASE WHEN CHARINDEX('Vision', TEST_Category) > 0 THEN '#fc0000' ELSE '#000000' END AS Vision_Color
		, PTO_Highlight_Total_Hrs
		, Hours_Highlight
FROM
(
	SELECT	DISTINCT T.Supervisor_No
			, T.Supervisor
			, T.Region_CSC
			, T.RSE_No				
			, T.RSE_NAME
			, T.Resource_Group_Sort			
			, T.Resource_Group
			, T.Tech_Rank
			, T.City				
			, T.ST
			, T.ZipCode
			, T.Employment_Date	
			, T.Termination_Date
			, W.WK_Num	
			, T.WeekOf			
			, DATENAME(WEEKDAY, T.DTE) AS DOW
			, T.DTE
			, T.DTE_ROW_No
			, LEFT(DATENAME(WEEKDAY, T.DTE), 1) + CHAR(10) + CONVERT(VARCHAR(5), T.DTE, 101) AS Date_Label
			, T.WO_No
			, T.WO_ROWNo
			, WA.Company_Name
			, T.Facility_Count
			, WA.Service_City
			, WA.Service_State
			, WA.Service_Zip
			, CASE WHEN TRY_CONVERT(FLOAT, z1.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z1.LONGITUDE) IS NOT NULL
					AND TRY_CONVERT(FLOAT, z2.LATITUDE)  IS NOT NULL AND TRY_CONVERT(FLOAT, z2.LONGITUDE) IS NOT NULL
				THEN CONVERT(INT, (geography::Point(TRY_CONVERT(FLOAT, z1.LATITUDE), TRY_CONVERT(FLOAT, z1.LONGITUDE), 4326)
						.STDistance(geography::Point(TRY_CONVERT(FLOAT, z2.LATITUDE), TRY_CONVERT(FLOAT, z2.LONGITUDE), 4326))/ 1609.344) * @Tech_MilesFactor) END AS Tech_Miles
			, DT.WO_Miles
			, LDT.LastWOToTech_Miles
			, T.Purpose			
			, T.Purpose_Label
			, T.Screen_Start + CHAR(10) + T.Screen_Stop AS Sch_SHIFT
			, CASE WHEN T.DTE_ROW_No = 1 THEN T.Plan_ProductionDays ELSE 0 END AS Plan_ProductionDays
			, T.RSE_Prod_Days			
			, T.WOL_Prod_Days			
			, T.TimeOff_Days		
			, T.Total_Days		
			, CASE	WHEN T.DTE_ROW_No = 1 AND DATEPART(WEEKDAY, T.DTE) <> 7 THEN COALESCE(S.DisplayLabel, T.DisplayLabel) 
					WHEN T.DTE_ROW_No = 1 AND DATEPART(WEEKDAY, T.DTE) = 7 AND T.Purpose_Label = 'D' THEN 
						CASE WHEN LDT.LastWOToTech_Miles < 60 THEN '' ELSE COALESCE(S.DisplayLabel, T.DisplayLabel) END END AS DisplayLabel
			, COALESCE(REV.WO_Revenue, 0) AS WO_Revenue
			, WA.Unit_No
			, WA.CSC
			, WA.CSC_Label
			, HR.Total_Hrs
			, T.TEST_Category

			, CASE WHEN T.Purpose IN ('PTO', 'LOA') THEN 1 ELSE 0 END AS PTO_Highlight_Total_Hrs
			, CASE WHEN (T.Tech_Rank IN (1, 2) AND HR.Total_Hrs < 40) 
						OR (T.Tech_Rank = 3 AND HR.Total_Hrs > 40) THEN 1 END AS Hours_Highlight
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL S ON S.RSE_No = T.RSE_No
									AND S.DTE = T.DTE
									AND S.Purpose = 'SHIFT'
									AND S.DTE_ROW_No > 1
		LEFT OUTER JOIN 
			(
				SELECT	RSE_No
						, WeekOf
						, SUM(Duration_Hrs) AS Total_Hrs
				FROM #TBL_FINAL
				GROUP BY RSE_No
						, WeekOf
			) HR ON HR.RSE_No = T.RSE_No
				AND HR.WeekOf = T.WeekOf
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT A.WO_No
						, A.WO_ROWNo
						, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(A.WO_No, 'OPEN', NULL, 'NON')) / M.WO_CT AS WO_Revenue
				FROM #TBL_FINAL A
					INNER JOIN
						(
							SELECT WO_No
									, COUNT(*) AS WO_CT
							FROM #TBL_FINAL
							WHERE WO_ROWNo = 1
							GROUP BY WO_No
						) M ON M.WO_No = A.WO_No
				WHERE A.WO_ROWNo = 1
			) REV ON REV.WO_No = T.WO_No
				AND REV.WO_ROWNo = T.WO_ROWNo
		INNER JOIN
			(
				SELECT WeekOf
						, ROW_NUMBER() OVER (ORDER BY WeekOf) AS WK_Num
				FROM
				(
					SELECT	DISTINCT WeekOf
					FROM #TBL_FINAL
				) A
			) W ON W.WeekOf = T.WeekOf
		LEFT OUTER JOIN #TBL_WeekAgg WA ON WA.RSE_No = T.RSE_No
										AND WA.WeekOf = T.WeekOf
		LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z1 ON z1.ZIP_CODE = T.ZipCode COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode z2 ON z2.ZIP_CODE = WA.Service_Zip COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN #TBL_DayTravel DT ON DT.RSE_No = T.RSE_No
									AND DT.WeekOf = T.WeekOf
		LEFT OUTER JOIN #TBL_LastDayTravel LDT ON LDT.RSE_No = T.RSE_No
											AND LDT.WeekOf = T.WeekOf

) T1
WHERE T1.WeekOf = '11/29/2026'
ORDER BY T1.Supervisor
		, T1.Resource_Group_Sort
		, T1.RSE_NAME
		, T1.DTE