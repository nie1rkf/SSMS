DECLARE	@PARM_WE		DATETIME
DECLARE @PARM_OHS		VARCHAR(20)
DECLARE @PARM_ACTIVE	INT

SET @PARM_WE		= '9/5/2021'
--SET @PARM_WE		= '7/3/2016'
SET @PARM_OHS		= '100014'
SET @PARM_ACTIVE	= 1

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START		= @PARM_WE
SET @PARM_STOP		= DATEADD(d, 6, @PARM_WE)

IF OBJECT_ID('tempdb..#TBL_TIMECARD') IS NOT NULL
	DROP TABLE #TBL_TIMECARD

CREATE TABLE #TBL_TIMECARD
(
	Res_No				VARCHAR(20)
	, Res_Name			VARCHAR(30)
	, Res_Group			VARCHAR(20)
	, Res_State			VARCHAR(30)
	, Week_No			INT
	, DTE				DATETIME
	, WO_No				VARCHAR(20)
	, Customer			VARCHAR(50)
	, Location			VARCHAR(60)
	, Start_Plan		DATETIME
	, Stop_Plan			DATETIME
	, Duration_Plan		DEC(7,2)
	, Start_Actual		DATETIME
	, Stop_Actual		DATETIME
	, Duration_Actual	DEC(7,2)
	, Break_Time		DEC(7,2)
	, Purpose			VARCHAR(20)
	, AT				DEC(7,2)
	, ST				DEC(7,2)
	, OT				DEC(7,2)
	, DT				DEC(7,2)
	, NT				DEC(7,2)
	, WE				DEC(7,2)
	, PTO				DEC(7,2)
	, PROD_OFF_PTO		DEC(7,2)
	, ROT				DEC(7,2)
	, HOL				DEC(7,2)
	, JURY				DEC(7,2)
	, BEREAVEMENT		DEC(7,2)
	, SuperID			VARCHAR(20)
	, MgrID				VARCHAR(20)
	, RowType			VARCHAR(20)
)

INSERT INTO #TBL_TIMECARD
	SELECT	Res_No				
			, Res_Name			
			, Res_Group			
			, Res_State			
			, Week_No			
			, DTE				
			, WO_No				
			, Customer			
			, Location			
			, Start_Plan		
			, Stop_Plan			
			, Duration_Plan		
			, Start_Actual		
			, Stop_Actual		
			, Duration_Actual	
			, Break_Time			
			, Purpose			
			, AT				
			, ST				
			, OT				
			, DT				
			, NT				
			, WE				
			, PTO				
			, PROD_OFF_PTO		
			, ROT				
			, HOL				
			, JURY				
			, BEREAVEMENT		
			, SuperID			
			, MgrID				
			, RowType			
	FROM
	(
		SELECT	RSE.Res_no					AS Res_No
				, R.Name					AS Res_Name
				, R.[Resource Group No_]	AS Res_Group
				, R.County					AS Res_State		
				, CASE WHEN DATEPART(WEEK, RSE.Date) = 53 THEN 1 ELSE DATEPART(WEEK, RSE.Date) END AS Week_No
				, RSE.Date					AS DTE
				, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN 'NON-WO' ELSE RSE.WO_no END AS WO_No
				, COALESCE(NULLIF(WOH.[Customer No_] + ':', ':'), '') + WOH.[Customer Name] AS Customer
				, COALESCE(NULLIF(WOH.[Service City], '') + ', ', '') + COALESCE(NULLIF(WOH.[Service State], '') + ' ', '') + WOH.[Service Post Code] AS Location 
				, RSE.start_plan			AS Start_Plan
				, RSE.stop_plan				AS Stop_Plan
				, RSE.duration_plan			AS Duration_Plan
				, RSE.start_actual			AS Start_Actual
				, RSE.stop_actual			AS Stop_Actual
				, RSE.duration_actual		AS Duration_Actual
				, RSE.break_time			AS Break_Time
				, CASE WHEN RSE.Purpose = 'MAINTENANCE' THEN 'MAINT' ELSE RSE.Purpose END AS Purpose
				, NULL AS AT
				, NULL AS ST
				, NULL AS OT
				, NULL AS DT
				, NULL AS NT
				, NULL AS WE
				, NULL AS PTO
				, NULL AS PROD_OFF_PTO
				, NULL AS ROT
				, NULL AS HOL
				, NULL AS JURY
				, NULL AS BEREAVEMENT
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(RSE.Res_no, 'SUPERVISOR'), 'USERID') AS SuperID
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(RSE.Res_no, 'MANAGER'), 'USERID') AS MgrID
				, 'DETAIL' as RowType
		FROM dbo.uv_SQL_RSE_SplitShifts RSE 
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
			INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Res_no IN (@PARM_OHS)
		) A

INSERT INTO #TBL_TIMECARD
	SELECT	Res_No
			, Res_Name
			, Res_Group
			, Res_State
			, Week_No
			, DTE
			, WO_No
			, Customer
			, Location
			, Start_Plan
			, Stop_Plan
			, Duration_Plan
			, Start_Actual
			, Stop_Actual
			, Duration_Actual 
			, Break_Time
			, Purpose
			, AT
			, ST
			, OT
			, DT
			, NT
			, WE
			, CASE	WHEN PTO > 0 THEN PTO ELSE CASE WHEN Res_Group IN ('OHS_AUDIO_PT', 'MMP-PT') THEN 0 ELSE 
				CASE WHEN Prod_Off_PTO - ST <= 0 THEN 0 ELSE Prod_Off_PTO END END END AS PTO
			, CASE WHEN Res_Group IN ('OHS_AUDIO_PT', 'MMP-PT') THEN 0 ELSE Prod_Off_PTO END AS Prod_Off_PTO -- OHS_AUDIO_PT and MMP-PT do not get PTO
			, ROT
			, HOL
			, JURY
			, BEREAVEMENT
			, SuperID
			, MgrID
			, RowType
	FROM
	(
		SELECT	R.No_ AS Res_No
				, R.Name AS Res_Name
				, R.[Resource Group No_] AS Res_Group
				, R.County AS Res_State
				, CASE WHEN DATEPART(WEEK, S.WE) = 53 THEN 1 ELSE DATEPART(WEEK, S.WE) END AS Week_No
				, S.WE AS DTE
				, NULL AS WO_no
				, NULL AS Customer
				, NULL AS Location
				, NULL AS Start_Plan
				, NULL AS Stop_Plan
				, S.Duration_Plan
				, NULL AS Start_Actual
				, NULL AS Stop_Actual
				, CONVERT(DEC(10,2), COALESCE(S.duration_actual, 0)) as Duration_Actual
				, NULL AS Break_Time
				, NULL AS Purpose
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('AT', R.No_, @PARM_START, @PARM_STOP) AS AT
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('ST', R.No_, @PARM_START, @PARM_STOP) AS ST
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('OT', R.No_, @PARM_START, @PARM_STOP) AS OT 
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('DT', R.No_, @PARM_START, @PARM_STOP) AS DT 
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('NT', R.No_, @PARM_START, @PARM_STOP) AS NT 
				, Nav_Reports.dbo.NAV_OHS_RuleHours_V3('WE', R.No_, @PARM_START, @PARM_STOP) AS WE 
				, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'PTO'), 0)
					+ COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'UNSCHED_PTO'), 0) AS PTO
				, CASE WHEN Shift_CT > 0 THEN 
					CASE WHEN Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours_V3('ST', R.No_, @PARM_START, @PARM_STOP) <= 0 THEN 0
						ELSE Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours_V3('ST', R.No_, @PARM_START, @PARM_STOP) END
					ELSE Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, No_, 'PROD_OFF_PTO') END AS PROD_OFF_PTO
				, Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_START, @PARM_STOP, R.No_)					AS ROT
				, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'HOLIDAY')	AS HOL
				, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'JURY')		AS JURY
				, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_START, @PARM_STOP, R.No_, 'BEREAVEMENT') AS BEREAVEMENT
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'SUPERVISOR'), 'USERID')	AS SuperID
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'MANAGER'), 'USERID')		AS MgrID
				, 'SUMMARY' as RowType
		FROM	dbo.Examinetics$Resource R
			LEFT OUTER JOIN
				(
					SELECT	Res_No
						, DTE AS WE
						, SUM(Duration_Plan) AS Duration_Plan
						, SUM(Duration_Actual) AS Duration_Actual
						, SUM(Purpose) AS Shift_CT
					FROM
					(
						SELECT	Res_No
								, DATEADD(DAY, - DATEPART(WEEKDAY, DTE) + 1, DTE) AS DTE
								, CASE WHEN Purpose NOT IN ('HOLIDAY', 'PTO', 'UNSCHED_PTO', 'PROD_OFF_PTO', 'BEREAVEMENT', 'JURY', 'LOA', 'ROTATION', 'UTO')
										THEN Duration_Plan - Break_Time ELSE 0 END AS Duration_Plan
								, CASE WHEN Purpose NOT IN ('HOLIDAY', 'PTO', 'UNSCHED_PTO', 'PROD_OFF_PTO', 'BEREAVEMENT', 'JURY', 'LOA', 'ROTATION', 'UTO')
										THEN Duration_Actual - Break_Time ELSE 0 END AS Duration_Actual
								, CASE WHEN Purpose = 'SHIFT' THEN 1 ELSE 0 END AS Purpose
						FROM #TBL_TIMECARD
					) T
					GROUP BY Res_No
							, DTE
				) S ON S.Res_No = R.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE R.No_ IN (@PARM_OHS)
	) A

SELECT *
FROM #TBL_TIMECARD
ORDER BY Res_Name
		, RowType
		, DTE
		, Start_Plan

