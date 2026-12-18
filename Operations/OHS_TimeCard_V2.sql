DECLARE @PARM_WE			DATETIME
DECLARE @PARM_OHS			VARCHAR(20)
DECLARE @PARM_PlanActual	VARCHAR(20)

SET	@PARM_WE	= '2/21/2016'
SET @PARM_OHS	= 'ALL'
SET @PARM_PlanActual = 'Actual' -- Plan or Actual

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START		= @PARM_WE
SET @PARM_STOP		= DATEADD(d, 6, @PARM_WE)


SELECT *
FROM
(
SELECT	  Res_No			AS Res_No
		, Res_Name			AS Res_Name
		, Res_Group			AS Res_Group
		, Res_State			AS Res_State
		, WeekOf			AS WeekOf
		, WeekOf			AS DTE
		, NULL				AS WO_no
		, NULL				AS Customer
		, NULL				AS Location
		, NULL				AS Start_Plan
		, NULL				AS Stop_Plan
		, Duration_Plan		AS Duration_Plan
		, NULL				AS Start_Actual
		, NULL				AS Stop_Actual
		, Duration_Actual	AS Duration_Actual
		, NULL				AS Break_Time
		, NULL				AS Purpose
		, AT
		, CASE	WHEN ST > 40.00 AND NOT (Res_Group = 'OHS_AUDIO_ROT' AND AllROT > 0.00) THEN 40.00 
				WHEN Res_Group = 'OHS_AUDIO_FT' OR (Res_Group = 'OHS_AUDIO_ROT' AND AllROT = 0) AND (ST > 0.00 AND (ST + OT + DT + AllTO) < 40.00) THEN 40.00 - (OT + DT + AllTO) 
					ELSE ST END AS ST
		, CASE	WHEN Res_State <> 'CA' AND ST > 40.00 AND AllROT = 0 THEN ST - 40.00
				WHEN Res_State = 'CA'  AND ST > 40.00 AND AllROT = 0 THEN (ST - 40.00) + OT ELSE OT END AS OT
		, DT

		--, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'PTO'), 0)
		--	+ COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'UNSCHED_PTO'), 0)		AS PTO
		--, CASE WHEN Shift_Hours > 0 THEN 
		--	CASE WHEN Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', Res_No, @PARM_START, @PARM_STOP) <= 0 THEN 0
		--		ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'PROD_OFF_PTO') - Nav_Reports.dbo.NAV_OHS_RuleHours('ST', Res_No, @PARM_START, @PARM_STOP) END
		--	ELSE Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'PROD_OFF_PTO') END			AS PROD_OFF_PTO
		--, Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_START, @PARM_STOP, Res_No)										AS ROT
		--, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'HOLIDAY')							AS HOL
		--, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'JURY')								AS JURY
		--, Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'BEREAVEMENT')						AS BEREAVEMENT
		--, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(Res_No, 'SUPERVISOR'), 'USERID')	AS superID
		--, NAV_Reports.dbo.NAV_EmployeeInfo(NAV_Reports.dbo.NAV_EmployeeInfo(Res_No, 'MANAGER'), 'USERID')		AS mgrID
		--, 'SUMMARY' as RowType
FROM
(
		SELECT	Res_No
				, Res_Name
				, Res_Group
				, Res_State
				, WeekOf
				, SUM(Duration_Plan)	AS Duration_Plan
				, SUM(Duration_Actual)	AS Duration_Actual
				, SUM(Shift_Hours)		AS Shift_Hours
				, CASE WHEN SUM(Shift_Hours) > 0 THEN 
					CASE WHEN Res_Group = 'OHS_TEMP' THEN .50 ELSE 2.00 END ELSE 0.00 END AS AT
				, SUM(ST) + CASE WHEN SUM(Shift_Hours) > 0 THEN 
								CASE WHEN Res_Group = 'OHS_TEMP' THEN .50 ELSE 2.00 END ELSE 0.00 END AS ST
				, SUM(OT) AS OT
				, SUM(DT) AS DT
				, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours(@PARM_START, @PARM_STOP, Res_No, 'ALLTO'), 0) AS AllTO
				, COALESCE(Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_START, @PARM_STOP, Res_No), 0) AS AllROT
		FROM
		(
			SELECT	R.No_			AS Res_No
					, R.Name		AS Res_Name
					, R.[Resource Group No_] AS Res_Group
					, R.County		AS Res_State
					, @PARM_START	AS WeekOf
					, WK_NUM
					, COALESCE(RSE.DTE, @PARM_START) AS DTE
					, CASE WHEN COALESCE(RSE.productive_time, 0) <> 0 AND COALESCE(RSE.paid_time, 0) <> 0 THEN COALESCE(RSE.Duration_Plan, 0) ELSE 0.00 END	AS Duration_Plan
					, CASE WHEN COALESCE(RSE.productive_time, 0) <> 0 AND COALESCE(RSE.paid_time, 0) <> 0 THEN COALESCE(RSE.Duration_Actual, 0)	ELSE 0.00 END AS Duration_Actual
					, COALESCE(RSE.Shift_Hours, 0)		AS Shift_Hours

					, CASE WHEN COALESCE(RSE.productive_time, 0) <> 0 AND COALESCE(RSE.paid_time, 0) <> 0 THEN
						CASE	WHEN R.County <> 'CA' THEN Duration_Actual	-- Non-CA OHS's - Just a make Duration_Actual = ST
								WHEN R.County = 'CA' THEN -- CA OHS's - Check for if the 7th day worked (if so, all goes to DT) and hours worked > 8.00
									CASE WHEN WK_NUM = 7 THEN 0.00 --CA OHS's - Check for if the 7th day worked (if so, all goes to DT)
										 WHEN WK_NUM < 7 AND Duration_Actual > 8.00 THEN 8.00 ELSE Duration_Actual END END ELSE 0.00 END AS ST -- Hours worked > 8.00 the rest is either OT or DT

					, CASE WHEN COALESCE(RSE.productive_time, 0) <> 0 AND COALESCE(RSE.paid_time, 0) <> 0 THEN
						CASE WHEN R.County = 'CA' AND WK_NUM < 7 THEN --CA OHS's - Check for if the 7th day worked (if so, no calculation, all goes to DT)
							CASE WHEN Duration_Actual BETWEEN 8.00 AND 12.00 THEN Duration_Actual - 8.00	--CA OHS's - Calculate OT if Duration_Actual between 8.00 and 12.00
								WHEN Duration_Actual > 12.00 THEN 4.00 ELSE 0.00 END ELSE 0.00 END ELSE 0.00 END AS OT	--CA OHS's - Calculate OT if Duration_Actual > 12.00 then automatic 4.00 hrs OT

					, CASE WHEN COALESCE(RSE.productive_time, 0) <> 0 AND COALESCE(RSE.paid_time, 0) <> 0 THEN
						CASE WHEN R.County = 'CA' THEN 
							CASE WHEN WK_NUM = 7 THEN Duration_Actual --CA OHS's - Check for if the 7th day worked (if so, all goes to DT)
								WHEN WK_NUM < 7 AND Duration_Actual > 12.00 THEN Duration_Actual - 12.00 ELSE 0.00 END ELSE 0.00 END ELSE 0.00 END AS DT --CA OHS's - Calculate DT of Duration_Actual > 12.00
			FROM EXAM_PROD.dbo.Examinetics$Resource R
				LEFT OUTER JOIN 
					(
						SELECT	RSE1.Res_no				AS OHS_ID
								, RSE1.Date				AS DTE
								, ROW_NUMBER() OVER (PARTITION BY RSE1.Res_no ORDER BY COALESCE(RSE1.Date, @PARM_START)) AS WK_NUM
								, OS.productive_time	AS Productive_Time
								, OS.paid_time			AS Paid_Time
								, SUM(CASE WHEN (COALESCE(RSE1.duration_plan, 0) - RSE1.break_time) < 0 THEN 0
											ELSE (COALESCE(RSE1.duration_plan, 0) - RSE1.break_time) END) AS Duration_Plan
								, SUM(CASE WHEN (COALESCE(RSE1.duration_actual, 0) - RSE1.break_time) < 0 THEN 0
											ELSE (COALESCE(RSE1.duration_actual, 0) - RSE1.break_time) END) AS Duration_Actual
								, SUM(CASE	WHEN RSE1.Purpose = 'SHIFT' THEN RSE1.duration_actual ELSE 0 END) AS Shift_Hours
						FROM EXAM_PROD.dbo.uv_SQL_RSE_SplitShifts RSE1
							INNER JOIN EXAM_PROD.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE1.Purpose
																				AND OS.type = 'RESSCHED_TYPE'
						WHERE (RSE1.Res_no = @PARM_OHS OR @PARM_OHS = 'ALL')
							AND RSE1.Type = 1
							AND RSE1.Date BETWEEN @PARM_START AND @PARM_STOP
							AND RSE1.duration_actual IS NOT NULL
						GROUP BY RSE1.Res_no
								, RSE1.Date
								, OS.productive_time
								, OS.paid_time	
					) RSE ON RSE.OHS_ID = R.No_
			WHERE (R.[Employment Date] <= @PARM_WE
				OR NULLIF([EMPLOYMENT DATE], '1/1/1753') IS NULL)
				AND R.placeholder = 0
				AND (R.Blocked = 0 OR (R.Blocked = 1
										AND CASE WHEN @PARM_PlanActual = 'Plan' THEN RSE.Duration_Plan
												WHEN @PARM_PlanActual = 'Actual' THEN RSE.Duration_Actual END > 0))
--and R.No_ = '101081'
		) T
		GROUP BY Res_No
				, Res_Name
				, Res_Group
				, Res_State
				, WeekOf
) F
) S
ORDER BY Res_Name 


