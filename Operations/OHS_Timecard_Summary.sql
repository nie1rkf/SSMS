USE [MIS_Reports]
/*
GO
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ==========================================================================================================
-- Author:		Randy Frain
-- Create date: 8/22/2017
-- Description:	Stored procedure to append previous weeks Tech TimeCard Information for Finance
--				Results in table are used in an Excel document Finance is using
-- ==========================================================================================================
--	Date of change:			20200320
--	Developer:				RKF
--	Action(s) taken:		Added fields showing Techs hours worked during the night shift or WE's
--===========================================================================================================

alter PROCEDURE [dbo].[up_Tech_Timecard_Summary]
AS
BEGIN
	SET NOCOUNT ON;
*/	

	DECLARE @PARM_WE DATETIME
	SET @PARM_WE = '4/26/2020'

	DECLARE @PARM_START		DATETIME
	DECLARE @PARM_STOP		DATETIME

	SET @PARM_START = @PARM_WE
	SET @PARM_STOP	= DATEADD(DAY, 6, @PARM_WE)

SELECT @PARM_START, @PARM_STOP
	--SET @PARM_START = '3/29/2020'
	--SET @PARM_STOP	= '4/4/2020'
	--SET @PARM_START = '4/5/2020'
	--SET @PARM_STOP	= '4/11/2020'
	--SET @PARM_START = '4/12/2020'
	--SET @PARM_STOP	= '4/18/2020'

	--DELETE
	--FROM dbo.NAV_Tech_Timecard_Summary
	--WHERE WeekOf BETWEEN @PARM_START AND @PARM_STOP


	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_RSE'))
	DROP TABLE #TBL_RSE;

	CREATE TABLE #TBL_RSE
	(
		Res_No				VARCHAR(25)
		, DTE				DATETIME
		, Purpose			VARCHAR(20)
		, Duration_Actual	DEC(10,2)
		, Night				DEC(10,2)
		, WE				DEC(10,2)
	)

	IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
		DROP TABLE #TBL_TEMP

	CREATE TABLE #TBL_TEMP
	(
		Res_No				VARCHAR(20)
		, Res_Name			VARCHAR(30)
		, Blocked			INT
		, Res_Group			VARCHAR(20)
		, Res_State			VARCHAR(10)
		, WeekOf			DATETIME
		, DTE				DATETIME
		, Display_Purpose	VARCHAR(30)
		, Purpose			VARCHAR(20)
		--, Duration_Plan		DEC(7,2)
		, Duration_Actual	DEC(7,2)
		, Productive_Time	INT
		, TC				INT -- Entry comes from the Timecards
	)

	IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
		DROP TABLE #TBL_FINAL

	CREATE TABLE #TBL_FINAL
	(
		Res_No				VARCHAR(20)
		, Res_Name			VARCHAR(250)
		, Blocked			INT
		, Res_Group			VARCHAR(20)
		, Res_State			VARCHAR(10)
		, WeekOf			DATETIME
		, DTE				DATETIME
		, DAY_NUM			INT
		, [Shift]			DEC(7,2)
		, [Drive]			DEC(7,2)
		, [Travel]			DEC(7,2)
		, [Admin]			DEC(7,2)
		, [Training]		DEC(7,2)
		, [Maint]			DEC(7,2)
		, [Tot Prod Hrs]	DEC(7,2)
		, [Rotation]		DEC(7,2)
		, [LOA]				DEC(7,2)
		, [Holiday]			DEC(7,2)
		, [Prod_Off_PTO]	DEC(7,2)	
		, [PTO]				DEC(7,2)
		, [Bereave]			DEC(7,2)
		, [Jury]			DEC(7,2)
		, [UTO]				DEC(7,2)
		, [UNSCHEDPTO]		DEC(7,2)
		, [Working on MMP]	DEC(7,2)
		, [DOT]				DEC(7,2)
		, [Night]			DEC(7,2)
		, [WE]				DEC(7,2)
		, [TC]				INT
	)

INSERT INTO #TBL_RSE
	SELECT	Res_No
			, DTE					
			, Purpose
			, SUM(Duration_Total) - SUM(Break_Time) AS Duration_Total
			, CASE WHEN SUM(Duration_Total) - SUM(COALESCE(Night, 0)) < SUM(COALESCE(Night, 0)) THEN SUM(COALESCE(Night, 0)) - SUM(Break_Time) ELSE SUM(COALESCE(Night, 0)) END AS Night
			, CASE WHEN SUM(COALESCE(WE, 0)) > 0 THEN SUM(COALESCE(WE, 0)) - SUM(Break_Time) ELSE 0 END	 	AS WE
	FROM
	(
		SELECT	Res_No
				, DTE
				, Start_Actual
				, Stop_Actual
				, Purpose
				, Duration_Total
				, Break_Time
				, CASE	WHEN Purpose = 'SHIFT' AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual > '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, '1900-01-01 07:00:00.000')
						WHEN Purpose = 'SHIFT' AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual <= '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
						WHEN Purpose = 'SHIFT' AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual >= '1900-01-01 19:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
						WHEN Purpose = 'SHIFT' AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual <= '1900-01-01 19:00:00.000' AND (Stop_Actual > '1900-01-01 19:00:00.000' OR Stop_Actual = '1900-01-01 00:00:00.000') THEN MIS_Reports.dbo.uf_NAV_TimeDuration('1900-01-01 19:00:00.000', Stop_Actual)
						END AS Night
				, CASE WHEN Purpose = 'SHIFT' AND DATEPART(WEEKDAY, DTE) IN (1, 7) AND CHARINDEX('CONTRACTOR', Resource_Group) > 0  THEN Duration_Total END AS WE
		FROM
		(
			SELECT	RSE.Res_no			AS Res_No
					, R.[Resource Group No_] AS Resource_Group
					, RSE.Date			AS DTE
					, RSE.start_actual	AS Start_Actual
					, RSE.stop_actual	AS Stop_Actual
					, RSE.Purpose		AS Purpose
					, RSE.duration_actual	AS Duration_Total
					, RSE.break_time	AS Break_Time
			FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
			WHERE RSE.Type = 1
				AND RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND COALESCE(RSE.duration_actual, 0) > 0
		) R
	) X
	GROUP BY Res_No
			, DTE					
			, Purpose

--select * from #TBL_RSE where res_no = '101707' AS  order by dte

	INSERT INTO #TBL_TEMP
		SELECT	T.Res_No
				, T.Res_Name
				, T.Blocked
				, T.Res_Group
				, T.Res_State
				, T.WeekOf
				, T.DTE
				, T.Display_Purpose
				, T.Purpose
				--, COALESCE(RSE.Duration_Plan, 0) + COALESCE(P.Duration_Plan, 0) AS Duration_Plan
				, COALESCE(RSE.Duration_Actual, 0) + COALESCE(P.Duration_Actual, 0) AS Duration_Actual
				, T.Productive_Time
				, COALESCE(RSE.TC, 0) AS TC
		FROM
		(
			-- Query all OHS's and the work Purposes and dates between the @PARM_START and @PARM_STOP
			SELECT	R.No_						AS Res_No
					, R.Name					AS Res_Name
					, R.[Resource Group No_]	AS Res_Group
					, R.County					AS Res_State
					, R.Blocked					AS Blocked
					, DATEADD(DAY, 1 - DATEPART(WEEKDAY, D.DTE), D.DTE) AS WeekOf
					, D.DTE						AS DTE
					, C.Display_Purpose			AS Display_Purpose
					, C.Purpose					AS Purpose
					, C.Productive_Time			AS Productive_Time
			FROM EXM_NAVISION.dbo.Examinetics$Resource R
				CROSS JOIN 
					(
						SELECT	abbreviation		AS Display_Purpose
								, setting			AS Purpose
								, productive_time	AS Productive_Time
						FROM EXM_NAVISION.dbo.Examinetics$Option_Settings
						WHERE type = 'RESSCHED_TYPE'

						UNION ALL
						SELECT	'Prod_Off_PTO'		AS Display_Purpose
								, 'PROD_OFF_PTO'	AS Purpose
								, 0					AS Productive_Time

						UNION ALL
						SELECT	'Night'		AS Display_Purpose
								, 'NIGHT'	AS Purpose
								, 0			AS Productive_Time

						UNION ALL
						SELECT	'WE'	AS Display_Purpose
								, 'WE'	AS Purpose
								, 0		AS Productive_Time
					) C
			CROSS JOIN
					(
						SELECT DATEADD(DAY, number,	@PARM_START) DTE
						FROM master.dbo.spt_values
						WHERE type = 'P'
							AND DATEADD(DAY, number - 1, @PARM_START) < @PARM_STOP
					) D
			WHERE (DATEADD(d, - DATEPART(dw, R.[Employment Date]) + 1, CONVERT(DATE, R.[Employment Date])) <= @PARM_START 
					OR NULLIF(R.[EMPLOYMENT DATE], '1/1/1753') IS NULL)
				AND R.placeholder = 0
				AND R.Name NOT LIKE 'Nurse%'
		) T
			-- Add hours worked from the Resource Schedule Calendar
			LEFT OUTER JOIN
				(
					SELECT	Res_No
							, Purpose
							, DTE
							, Duration_Actual
							, 1 AS TC
					FROM #TBL_RSE

					UNION ALL
					SELECT	Res_No
							, 'NIGHT' Purpose
							, DTE
							, Night
							, 0 AS TC
					FROM #TBL_RSE

					UNION ALL
					SELECT	Res_No
							, 'WE' Purpose
							, DTE
							, WE
							, 0 AS TC
					FROM #TBL_RSE
				) RSE ON RSE.Res_No = T.Res_No COLLATE Latin1_General_100_CI_AS
					AND RSE.Purpose = T.Purpose COLLATE Latin1_General_100_CI_AS
					AND RSE.DTE = T.DTE
/*			LEFT OUTER JOIN
				(
					SELECT	R.Res_no	AS Res_No
							, R.Date	AS DTE
							, R.Purpose	AS Purpose
							--, SUM(CASE	WHEN (COALESCE(R.duration_plan, 0) - R.break_time) < 0 THEN 0
							--		ELSE (COALESCE(R.duration_plan, 0) - R.break_time)
							--		END) AS Duration_Plan
							, SUM(CASE	WHEN (COALESCE(R.duration_actual, 0) - R.break_time) < 0 THEN 0
										ELSE (COALESCE(R.duration_actual, 0) - R.break_time)
										END) AS Duration_Actual
							, 1 AS TC -- Entry comes from the Timecards
					FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts R
					WHERE R.Type = 1
						AND R.Date BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY R.Res_no
							, R.Date
							, R.Purpose
				) RSE ON RSE.Res_No = T.Res_No
					AND RSE.Purpose = T.Purpose
					AND RSE.DTE = T.DTE
*/
			-- Add HOLIDAY or PROD_OFF_PTO hours, if any
			LEFT OUTER JOIN
				(
					SELECT	R.Date	AS DTE
							, R.Purpose	AS Purpose
							--, CASE	WHEN (COALESCE(R.duration_plan, 0) - R.break_time) < 0 THEN 0
							--		ELSE (COALESCE(R.duration_plan, 0) - R.break_time)
							--		END AS Duration_Plan
							, CASE	WHEN (COALESCE(R.duration_actual, 0) - R.break_time) < 0 THEN 0
									ELSE (COALESCE(R.duration_actual, 0) - R.break_time)
									END AS Duration_Actual
							, 0	AS Productive_Time
					FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts R
					WHERE R.Type = 1
						AND R.Date BETWEEN @PARM_START AND @PARM_STOP
						AND Res_No IN ('HOLIDAY', 'PROD_OFF_PTO')
				) P ON P.DTE = T.DTE
					AND P.Purpose = T.Purpose
			WHERE (T.Blocked = 0 OR (T.Blocked = 1 AND COALESCE(RSE.Duration_Actual, 0) > 0))

--select * from #TBL_TEMP where res_no = '101502'

	--  Total Productive Hours
	INSERT INTO #TBL_TEMP
		SELECT	Res_No
				, Res_Name
				, Blocked
				, Res_Group
				, Res_State
				, WeekOf
				, DTE
				, 'Tot Prod Hrs' AS Display_Purpose
				, 'TOT_PROD_HRS' AS Purpose
				--, SUM(Duration_Plan) AS Duration_Plan
				, SUM(Duration_Actual) AS Duration_Actual
				, 1 AS Productive_Time
				, 0 AS TC	-- Entry comes from the Timecards
		FROM #TBL_TEMP
		WHERE Productive_Time = 1
		GROUP BY Res_No
				, Res_Name
				, Blocked
				, Res_Group
				, Res_State
				, WeekOf
				, DTE

		--select * from #TBL_TEMP WHERE Res_No = '101260' and Purpose = 'HOLIDAY'

	INSERT INTO #TBL_FINAL
		SELECT	Res_No
				, Res_Name
				, Blocked	
				, Res_Group
				, Res_State
				, WeekOf
				, DTE
				, COALESCE(SUM(DAY_NUM) OVER (PARTITION BY Res_No, WeekOf ORDER BY DTE), 0) AS DAY_NUM
				, [Shift]
				, [Drive]
				, [Travel]
				, [Admin]
				, [Training]
				, [Maint]
				, [Tot Prod Hrs]	
				, [Rotation]
				, [LOA]
				, [Holiday]
				, [Prod_Off_PTO]
				, [PTO]
				, [Bereave]
				, [Jury]
				, [UTO]
				, [UNSCHEDPTO]
				, [Working on MMP]
				, [DOT]
				, [Night]	
				, CASE WHEN CHARINDEX('CONTRACTOR', Res_Group) > 0 THEN [WE]		ELSE 0 END AS [WE]		
				, TC
		FROM
		(
			SELECT	Res_No
					, Res_Name
					, Blocked	
					, Res_Group
					, Res_State
					, WeekOf
					, DTE
					, CASE WHEN SUM(COALESCE([Tot Prod Hrs], 0)) > 0 THEN 1 ELSE 0 END AS DAY_NUM
					, SUM(COALESCE([Shift], 0))				AS [Shift]
					, SUM(COALESCE([Drive], 0))				AS [Drive]
					, SUM(COALESCE([Travel], 0))			AS [Travel]
					, SUM(COALESCE([Admin], 0))				AS [Admin]
					, SUM(COALESCE([Training], 0))			AS [Training]
					, SUM(COALESCE([Maint], 0))				AS [Maint]
					, SUM(COALESCE([Tot Prod Hrs], 0))		AS [Tot Prod Hrs]	
					, SUM(COALESCE([Rotation], 0))			AS [Rotation]
					, SUM(COALESCE([LOA], 0))				AS [LOA]
					, SUM(COALESCE([HOLIDAY], 0))			AS [Holiday]
					, SUM(COALESCE([Prod_Off_PTO], 0))		AS [Prod_Off_PTO]
					, SUM(COALESCE([PTO], 0))				AS [PTO]
					, SUM(COALESCE([Bereave], 0))			AS [Bereave]
					, SUM(COALESCE([Jury], 0))				AS [Jury]
					, SUM(COALESCE([UTO], 0))				AS [UTO]
					, SUM(COALESCE([UNSCHEDPTO], 0))		AS [UNSCHEDPTO]
					, SUM(COALESCE([Working on MMP], 0))	AS [Working on MMP]
					, SUM(COALESCE([DOT], 0))				AS [DOT]
					, SUM(COALESCE([Night], 0))				AS [Night]
					, SUM(COALESCE([WE], 0))				AS [WE]
					, SUM([TC])								AS [TC]
			FROM
			(
				SELECT	T.Res_No
						, T.Res_Name + CASE WHEN T.Blocked = 1 THEN ' (TERM)' ELSE '' END AS Res_Name
						, T.Blocked
						, T.Res_Group
						, T.Res_State		
						, T.WeekOf		
						, T.DTE
						, T.Display_Purpose
						, T.Purpose
						, COALESCE(T.Duration_Actual, 0) AS Duration_Total
						, T.TC
				FROM #TBL_TEMP T
			) X
					PIVOT
						(
							SUM(Duration_Total) FOR Display_Purpose IN ([Shift], [Drive], [Travel], [Admin], [Training], [Maint], [Tot Prod Hrs]
																		, [Rotation], [LOA], [Holiday], [Prod_Off_PTO], [PTO], [Bereave], [Jury]
																		, [UTO], [UNSCHEDPTO], [Working on MMP], [DOT], [Night], [WE]) --, [Tot NonProd Hrs])
						) P
			GROUP BY Res_No
					, Res_Name
					, Blocked	
					, Res_Group
					, Res_State
					, WeekOf
					, DTE
		) R

		--SELECT * FROM #TBL_FINAL WHERE res_no = '101502' --Res_Group IN  ('OHS_AUDIO_PT', 'MMP-PT') AND PTO > 0

	--INSERT INTO dbo.NAV_Tech_Timecard_Summary
		SELECT	Res_No			
				, Res_Name
				, Blocked		
				, Res_Group		
				, Res_State		
				, WeekOf		
				, [Shift]
				, [Drive]
				, [Travel]
				, [Admin]
				, [Training]
				, [Maint]
				, [Tot Prod Hrs]
				, [Tot NonProd Hrs]
				, AT
				, CASE	WHEN CHARINDEX('COVID', Res_Group) > 0 THEN ST
						WHEN ST > 40.00 AND NOT (Res_Group = 'OHS_AUDIO_ROT' AND [Rotation] > 0.00) THEN 40.00
					--WHEN Res_Group = 'OHS_AUDIO_FT' OR (Res_Group = 'OHS_AUDIO_ROT' AND [Rotation] = 0) AND (ST > 0.00 AND (ST + OT + DT + [Tot NonProd Hrs]) < 40.00) THEN 40.00 - (OT + DT + [Tot NonProd Hrs]) 
						WHEN Res_Group = 'OHS_AUDIO_FT' OR (Res_Group = 'OHS_AUDIO_ROT' AND [Rotation] = 0) AND (ST + OT + DT + [Tot NonProd Hrs]) < 40.00 THEN 40.00 - (OT + DT + [Tot NonProd Hrs])
						ELSE ST END AS ST
				, CASE	WHEN CHARINDEX('COVID', Res_Group) > 0 THEN 0
						WHEN Res_State NOT IN ('CA', 'CO') AND ST > 40.00 AND [Rotation] = 0 THEN ST - 40.00
						WHEN Res_State = 'CO'  AND ST > 40.00 AND [Rotation] = 0 THEN (ST - 40.00) + OT
						WHEN Res_State = 'CA'  AND ST > 40.00 AND [Rotation] = 0 THEN (ST - 40.00) + OT 
						ELSE OT END AS OT
				, DT
				, [Rotation]
				, [LOA]
				, [Holiday]
				, CASE WHEN ([Prod_Off_PTO] > 0 AND [PTO] > [Prod_Off_PTO]) OR (Blocked = 1 AND [Prod_Off_PTO] = 0 AND [PTO] > 0) THEN 1 ELSE 0 END AS PTO_Flag
				, CASE WHEN [PTO] > 0 THEN [PTO] ELSE [Prod_Off_PTO] END AS [Final_PTO]
				, [PTO] AS [Timecard_PTO]
				, [Prod_Off_PTO] 
				, [Bereave]
				, [Jury]
				, [UTO]
				, [UNSCHEDPTO]
				, [Working on MMP]
				, [DOT]
				, [Night]
				, [WE]
		FROM
		(
			SELECT	Res_No			
					, Res_Name
					, Blocked		
					, Res_Group		
					, Res_State		
					, WeekOf		
					, SUM([Shift])				AS [Shift]
					, SUM([Drive])				AS [Drive]
					, SUM([Travel])				AS [Travel]
					, SUM([Admin])				AS [Admin]
					, SUM([Training])			AS [Training]
					, SUM([Maint])				AS [Maint]
					, SUM([Tot Prod Hrs])		AS [Tot Prod Hrs]
				
					, CASE WHEN SUM([Rotation]) > 0 THEN 40.00 ELSE 0.00 END 
						+ SUM([LOA]) + SUM([Holiday]) + SUM([Bereave]) + SUM([Jury]) + SUM([UTO]) + SUM([UNSCHEDPTO]) + SUM([Working on MMP]) + SUM([DOT]) 
						+ SUM([PTO]) AS [Tot NonProd Hrs]
				
					, CASE WHEN SUM([Shift]) > 0 THEN CASE	WHEN Res_Group = 'OHS_TEMP' THEN .50 
															WHEN Res_Group LIKE '%CONTRACTOR%' THEN 0.00
															ELSE 2.00 END ELSE 0.00 END AS AT
					, SUM(ST) + CASE WHEN SUM([Shift]) > 0 THEN CASE WHEN Res_Group = 'OHS_TEMP' THEN .50 
																	WHEN Res_Group LIKE '%CONTRACTOR%' THEN 0.00 
																	ELSE 2.00 END ELSE 0.00 END AS ST
					, SUM(OT)				AS OT
					, SUM(DT)				AS DT
					, CASE WHEN SUM([Rotation]) > 0 THEN 40.00 ELSE 0.00 END AS [Rotation]
					, SUM([LOA])			AS [LOA]
					, SUM([Holiday])		AS [Holiday]
					, CASE	WHEN SUM([Prod_Off_PTO]) - (SUM([Tot Prod Hrs]) + /*AT Time*/CASE WHEN SUM([Shift]) > 0 THEN CASE WHEN Res_Group = 'OHS_TEMP' THEN .50 ELSE 2.00 END ELSE 0.00 END)  <= 0 
							THEN 0 
							ELSE SUM([Prod_Off_PTO]) - (SUM([Tot Prod Hrs]) + /*AT Time*/CASE WHEN SUM([Shift]) > 0 THEN CASE WHEN Res_Group = 'OHS_TEMP' THEN .50 ELSE 2.00 END ELSE 0.00 END) END AS [Prod_Off_PTO]
					, SUM([PTO])			AS [PTO]
					, SUM([Bereave])		AS [Bereave]
					, SUM([Jury])			AS [Jury]
					, SUM([UTO])			AS [UTO]
					, SUM([UNSCHEDPTO])		AS [UNSCHEDPTO]
					, SUM([Working on MMP])	AS [Working on MMP]
					, SUM([DOT])			AS [DOT]
					, SUM([Night])			AS [Night]
					, SUM([WE])				AS [WE]
			FROM
			(
				SELECT	Res_No			
						, Res_Name
						, Blocked		
						, Res_Group		
						, Res_State		
						, WeekOf		
						, DTE			
						, DAY_NUM		
						, [Shift]
						, [Drive]
						, [Travel]
						, [Admin]
						, [Training]
						, [Maint]
						, [Tot Prod Hrs]	

						, CASE	WHEN Res_State NOT IN ('CA', 'CO') THEN [Tot Prod Hrs]	-- Non-CA OHS's - Make Duration_Total = ST
								WHEN Res_State = 'CO' THEN
									CASE WHEN [Tot Prod Hrs] > 12 THEN 12 ELSE [Tot Prod Hrs] END -- CO OHS's Hours worked > 12.00 the rest is OT
								WHEN Res_State = 'CA' THEN -- CA OHS's - Check for if the 7th day worked (if so, all goes to DT) and hours worked > 8.00
									CASE WHEN DAY_NUM = 7 THEN 0.00 --CA OHS's - Check for if the 7th day worked (if so, all goes to DT)
										WHEN DAY_NUM < 7 AND [Tot Prod Hrs] > 8.00 THEN 8.00 ELSE [Tot Prod Hrs] END END AS ST -- Hours worked > 8.00 the rest is either OT or DT

						, CASE WHEN Res_State = 'CO' THEN
									CASE WHEN [Tot Prod Hrs] > 12 THEN [Tot Prod Hrs] - 12 ELSE 0.00 END -- CO OHS's Hours worked > 12.00 the rest is OT
								WHEN Res_State = 'CA' AND DAY_NUM < 7 THEN --CA OHS's - Check for if the 7th day worked (if so, no calculation, all goes to DT)
									CASE WHEN [Tot Prod Hrs] BETWEEN 8.00 AND 12.00 THEN [Tot Prod Hrs] - 8.00	--CA OHS's - Calculate OT if Duration_Actual between 8.00 and 12.00
										WHEN [Tot Prod Hrs] > 12.00 THEN 4.00 ELSE 0.00 END ELSE 0.00 END AS OT	--CA OHS's - Calculate OT if Duration_Actual > 12.00 then automatic 4.00 hrs OT

						, CASE WHEN Res_State = 'CA' THEN 
							CASE WHEN DAY_NUM = 7 THEN [Tot Prod Hrs] --CA OHS's - Check for if the 7th day worked (if so, all goes to DT)
								WHEN DAY_NUM < 7 AND [Tot Prod Hrs] > 12.00 THEN [Tot Prod Hrs] - 12.00 ELSE 0.00 END ELSE 0.00 END AS DT --CA OHS's - Calculate DT of Duration_Actual > 12.00
						, [Rotation]
						, [LOA]
						, CASE	WHEN Res_Group IN ('OHS_AUDIO_PT', 'MMP-PT') THEN 0 ELSE [Holiday] END AS [Holiday]
						, CASE	WHEN Res_Group NOT IN ('OHS_AUDIO_PT', 'MMP-PT') AND ([PTO] = 0 AND [TC] = 0) AND [Prod_Off_PTO] - [Tot Prod Hrs] > 0
								THEN CASE WHEN [Prod_Off_PTO] - [Tot Prod Hrs] <= 0 THEN 0 ELSE [Prod_Off_PTO] - [Tot Prod Hrs] END 
								ELSE [PTO] END [PTO]
						--, [PTO]
						, CASE	WHEN Res_Group IN ('OHS_AUDIO_PT', 'MMP-PT') THEN 0 ELSE [Prod_Off_PTO] END AS [Prod_Off_PTO]	-- OHS_AUDIO_PT and MMP-PT do not get PTO
						, [Bereave]
						, [Jury]
						, [UTO]
						, [UNSCHEDPTO]
						, [Working on MMP]
						, [DOT]
						, [Night]
						, [WE]
				FROM #TBL_FINAL
			) T
			GROUP BY Res_No			
					, Res_Name
					, Blocked	
					, Res_Group		
					, Res_State		
					, WeekOf
		) S
	ORDER BY WeekOf
			, Res_Name


--END
--GO
