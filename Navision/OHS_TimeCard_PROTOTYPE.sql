declare @PARM_start datetime
declare @PARM_end datetime
declare @PARM_ResNo varchar(10)
declare @PARM_superID varchar(10)
declare @PARM_ACTIVE int

set @PARM_start = '2/1/2015'
set @PARM_end = '2/7/2015'
set @PARM_superID = ' ALL'
--set @PARM_ResNo = '100279'
set @PARM_ResNo = '100326'
 set @PARM_ResNo = ''
set @PARM_ACTIVE = 1

IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_TIMECARD

CREATE TABLE #TBL_TIMECARD
(
	Res_no				VARCHAR(20)
	, Res_name			VARCHAR(30)
	, Res_group			VARCHAR(20)
	, Res_state			VARCHAR(30)
	, WK				INT
	, Date				DATETIME
	, WO_no				VARCHAR(20)
	, Customer			VARCHAR(50)
	, Location			VARCHAR(60)
	, start_plan		DATETIME
	, stop_plan			DATETIME
	, duration_plan		FLOAT
	, start_actual		DATETIME
	, stop_actual		DATETIME
	, duration_actual	FLOAT
	, break_time		DEC(7,2)
	, Purpose			VARCHAR(20)
	, AT				DEC(7,2)
	, ST				DEC(7,2)
	, OT				DEC(7,2)
	, DT				DEC(7,2)
	, PTO				DEC(7,2)
	, ROT				DEC(7,2)
	, HOL				DEC(7,2)
	, JURY				DEC(7,2)
	, BEREAVEMENT		DEC(7,2)
	, superID			VARCHAR(20)
	, mgrID				VARCHAR(20)
	, RowType			VARCHAR(20)
)
/*
INSERT INTO #TBL_TIMECARD
	SELECT	Res_no
			, Res_name
			, Res_group
			, Res_state
			, WK
			, Date
			, WO_no
			, Customer
			, Location
			, start_plan
			, stop_plan
			, duration_plan
			, start_actual
			, stop_actual
			, duration_actual 
			, break_time
			, Purpose
			, AT
			, ST
			, OT
			, DT
			, PTO
			, ROT
			, HOL
			, JURY
			, BEREAVEMENT
			, superID
			, mgrID
			, RowType
	FROM
	(
		SELECT	RSE.Res_no
				, R.Name AS Res_name
				, R.[Resource Group No_] as Res_group
				, R.County AS Res_state		-- detail rows of RSE
				, DATEPART(wk, RSE.Date) AS WK
				, RSE.Date
				, RSE.WO_no
				, COALESCE(CASE WHEN WOH.[Customer No_] <> '' THEN WOH.[Customer No_] + ':' ELSE '' END + WOH.[Customer Name], RSE.Description) AS Customer
				, CASE WHEN WOH.[Service City] <> '' THEN WOH.[Service City] ELSE '' END
					 + CASE WHEN WOH.[Service State] <> '' THEN ', ' + WOH.[Service State] ELSE '' END 
					 + CASE WHEN WOH.[Service Post Code] <> '' THEN ' ' + WOH.[Service Post Code] ELSE '' END AS Location 
				, RSE.start_plan
				, RSE.stop_plan
				, RSE.duration_plan
				, RSE.start_actual
				, RSE.stop_actual
				, RSE.duration_actual
				, RSE.break_time
				, RSE.Purpose
				, NULL AS AT
				, NULL AS ST
				, NULL AS OT
				, NULL AS DT
				, NULL AS PTO
				, NULL AS ROT
				, NULL AS HOL
				, NULL AS JURY
				, NULL AS BEREAVEMENT
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(RSE.Res_no, 'SUPERVISOR'), 'USERID') AS superID
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(RSE.Res_no, 'MANAGER'), 'USERID') AS mgrID
				, 'DETAIL' as RowType
		FROM dbo.uv_SQL_RSE_SplitShifts RSE 
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
			INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
		WHERE (RSE.Date BETWEEN @PARM_start AND @PARM_end) 
			AND (RSE.Res_no = @PARM_ResNo OR @PARM_ResNo = '') 
			AND RSE.Res_no <> ''
			AND RSE.Type = 1 
			AND R.Type = 0 
			AND ((R.Blocked = 0 AND @PARM_ACTIVE = 1) OR @PARM_ACTIVE = 0)
		) A
	WHERE (@PARM_superID COLLATE SQL_Latin1_General_CP1_CI_AS IN (superID, mgrID) OR @PARM_superID = ' ALL')
*/

--INSERT INTO #TBL_TIMECARD
	SELECT	Res_no
			, Res_name
			, Res_group
			, Res_state
			, week
			, Date
			, WO_no
			, Customer
			, Location
			, start_plan
			, stop_plan
			, duration_plan
			, start_actual
			, stop_actual
			, duration_actual 
			, break_time
			, Purpose
			, AT
			--, CASE WHEN Res_group IN ('OHS_AUDIO_FT', 'OHS_AUDIO_ROT') AND ST > 0 THEN 
			--		CASE WHEN PROD_OFF_PTO + HOL > 0 THEN 
			--			CASE WHEN ST + (PROD_OFF_PTO + HOL) > 40 THEN ST ELSE 40 - (PROD_OFF_PTO + HOL) END
			--		ELSE ST END
			--	ELSE ST END AS ST
			----, ST
			--, OT
			--, DT
			--, PTO + PROD_OFF_PTO AS PTO
			--, ROT
			, HOL
			, JURY
			, BEREAVEMENT
			, superID
			, mgrID
			, RowType
			--, PROD_OFF
	FROM
	(
		SELECT	No_ AS Res_no
				, Name AS Res_name
				, [Resource Group No_] as Res_group
				, County AS Res_state	-- summary totals
				, DATEPART(wk, S.WE) AS week
				, S.WE as Date
				, NULL as WO_no
				, NULL as Customer
				, NULL as Location
				, NULL as start_plan
				, NULL as stop_plan
				, NULL as duration_plan
				, NULL as start_actual
				, NULL as stop_actual
				, NULL as duration_actual
				, NULL as break_time
				, NULL as purpose
				, 0 AS AT
				--, Nav_Reports.dbo.NAV_OHS_RuleHours('AT', No_, @PARM_start, @PARM_end) AS AT
				--, Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) AS ST
				--, Nav_Reports.dbo.NAV_OHS_RuleHours('OT', No_, @PARM_start, @PARM_end) AS OT 
				--, Nav_Reports.dbo.NAV_OHS_RuleHours('DT', No_, @PARM_start, @PARM_end) AS DT 
				, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PTO'), 0)
					+ COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'UNSCHED_PTO'), 0) AS PTO
				--, CASE WHEN SHIFT_CT > 0 THEN 
				--	CASE WHEN Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) <= 0 THEN 0
				--		ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) END
				--	ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') END AS PROD_OFF_PTO
				--, Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_start, @PARM_end, No_) AS ROT
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'HOLIDAY') AS HOL
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'JURY') AS JURY
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'BEREAVEMENT') AS BEREAVEMENT
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'SUPERVISOR'), 'USERID') AS superID
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'MANAGER'), 'USERID') AS mgrID
				, 'SUMMARY' as RowType
		FROM dbo.Examinetics$Resource R
			LEFT OUTER JOIN
				(
					SELECT	Res_no
							, Date
							, Purpose
							, SUM(dbo.MINfloat(8, COALESCE(duration_actual, 0) - break_time) ) AS duration_total
					FROM dbo.uv_SQL_RSE_SplitShifts
					WHERE Type = 1 
						AND (Date BETWEEN @CONST_start AND @CONST_end)
						AND (Res_no = @CONST_resource OR Res_no IN ('HOLIDAY')) 
						AND (Purpose = @CONST_respurpose)
				) RSE ON RSE.Res_no = R.No_
					AND 







			LEFT OUTER JOIN
				(
					SELECT	Res_no
							, DATEADD(d, - DATEPART(dw, DATE) + 1, DATE) AS WE
							, SUM(CASE WHEN Purpose = 'SHIFT' THEN 1 ELSE 0 END) AS SHIFT_CT
					FROM #TBL_TIMECARD
					GROUP BY Res_no
							, DATEADD(d, - DATEPART(dw, DATE) + 1, DATE)
				) S ON S.Res_no = R.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

		WHERE (Type = 0) 
			AND (No_ = @PARM_ResNo OR @PARM_ResNo = '') 
			AND ((Blocked = 0 AND @PARM_ACTIVE = 1) OR @PARM_ACTIVE = 0)
		) A
WHERE (@PARM_superID COLLATE SQL_Latin1_General_CP1_CI_AS IN (superID, mgrID) OR @PARM_superID = ' ALL')

--SELECT *
--FROM #TBL_TIMECARD
--ORDER BY Res_name, RowType, Date, start_plan

DROP TABLE #TBL_TIMECARD