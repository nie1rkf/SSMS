DECLARE @PARM_start		DATETIME
DECLARE @PARM_end		DATETIME
DECLARE @PARM_ResNo		VARCHAR(20)
DECLARE @PARM_superID	VARCHAR(20)
DECLARE @PARM_ACTIVE	INT

SET @PARM_start		= '10/11/2015'
SET @PARM_end		= '10/17/2015'
SET @PARM_superID	= ' ALL'
SET @PARM_ResNo		= '100043'
--SET @PARM_ResNo		= ''
SET @PARM_ACTIVE	= 1

DECLARE @TBL_TIMECARD TABLE
(
	Res_no				VARCHAR(20)
	, Res_name			VARCHAR(30)
	, Res_group			VARCHAR(20)
	, Res_state			VARCHAR(30)
	, week				INT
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
	, ST1				DEC(7,2)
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

INSERT INTO @TBL_TIMECARD
	SELECT	Res_no
			, Res_name
			, Res_group
			, Res_state
			, [week]
			, [Date]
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
			, ST1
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
			--, PROD_OFF
	FROM
	(
		SELECT	RSE.Res_no					AS Res_no
				, R.Name					AS Res_name
				, R.[Resource Group No_]	AS Res_group
				, R.County				AS Res_state		
				, DATEPART(wk, RSE.Date)	AS [week]
				, RSE.Date					AS [Date]
				, RSE.WO_no					AS WO_no
				, COALESCE(NULLIF(WOH.[Customer No_] + ':', ':'), 0) + WOH.[Customer Name] AS Customer
				, COALESCE(NULLIF(WOH.[Service City], 0) + ', ', 0) + COALESCE(NULLIF(WOH.[Service State], 0) + ' ', 0) + WOH.[Service Post Code] AS Location 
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
				, NULL AS ST1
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
		WHERE RSE.Date BETWEEN @PARM_start AND @PARM_end
			AND (RSE.Res_no = @PARM_ResNo OR @PARM_ResNo = '') 
			AND RSE.Res_no <> ''
			AND RSE.Type = 1 
			AND R.Type = 0 
			AND ((R.Blocked = 0 AND @PARM_ACTIVE = 1) OR @PARM_ACTIVE = 0)
		) A

INSERT INTO @TBL_TIMECARD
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
			, CASE WHEN Res_group IN ('OHS_AUDIO_FT', 'OHS_AUDIO_ROT') AND ST > 0 THEN 
					CASE WHEN PTO + PROD_OFF_PTO + HOL > 0 THEN 
						CASE WHEN ST + (PTO + PROD_OFF_PTO + HOL) > 40 THEN ST ELSE 40 - (PTO + PROD_OFF_PTO + HOL) END
					ELSE ST END
				ELSE ST END AS ST
			, ST AS ST1
			, OT
			, DT
			, PTO + PROD_OFF_PTO AS PTO
			, ROT
			, HOL
			, JURY
			, BEREAVEMENT
			, superID
			, mgrID
			, RowType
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
				, Nav_Reports.dbo.NAV_OHS_RuleHours('AT', No_, @PARM_start, @PARM_end) AS AT
				, Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) AS ST
				, Nav_Reports.dbo.NAV_OHS_RuleHours('OT', No_, @PARM_start, @PARM_end) AS OT 
				, Nav_Reports.dbo.NAV_OHS_RuleHours('DT', No_, @PARM_start, @PARM_end) AS DT 

				, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PTO'), 0)
					+ COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'UNSCHED_PTO'), 0) AS PTO
				
				, CASE WHEN SHIFT_CT > 0 THEN 
					CASE WHEN Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) <= 0 THEN 0
						ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', No_, @PARM_start, @PARM_end) END
					ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'PROD_OFF_PTO') END AS PROD_OFF_PTO
				
				, Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_start, @PARM_end, No_) AS ROT
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'HOLIDAY') AS HOL
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'JURY') AS JURY
				, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_start, @PARM_end, No_, 'BEREAVEMENT') AS BEREAVEMENT
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'SUPERVISOR'), 'USERID') AS superID
				, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(No_, 'MANAGER'), 'USERID') AS mgrID
				, 'SUMMARY' as RowType
		FROM	dbo.Examinetics$Resource R
			LEFT OUTER JOIN
				(
					SELECT	Res_no
						, Date AS WE
						, SUM(Purpose) AS SHIFT_CT
					FROM
					(
						SELECT	Res_no
								, DATEADD(d, - DATEPART(dw, DATE) + 1, DATE) AS Date
								, CASE WHEN Purpose = 'SHIFT' THEN 1 ELSE 0 END AS Purpose
						FROM @TBL_TIMECARD
					) T
					GROUP BY Res_no
							, Date
				) S ON S.Res_no = R.No_

		WHERE (Type = 0) 
			AND (No_ = @PARM_ResNo OR @PARM_ResNo = '') 
			AND ((Blocked = 0 AND @PARM_ACTIVE = 1) OR @PARM_ACTIVE = 0)
		) A
WHERE (@PARM_superID COLLATE SQL_Latin1_General_CP1_CI_AS IN (superID, mgrID) OR @PARM_superID = ' ALL')

SELECT *
FROM @TBL_TIMECARD
--WHERE RowType = 'SUMMARY'
ORDER BY Res_no
		, RowType
		, Date
		, start_plan
