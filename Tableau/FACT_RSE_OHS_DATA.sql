USE [EXM_DW001]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



alter PROC [dbo].[sp_FACT_RSE_OHS_DATA] 
AS 
BEGIN 

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME
	DECLARE @PARM_WOID	INT

	SET @PARM_START = DATEADD(MONTH, -2, DATEADD(DAY, 1, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE())))))
	SET @PARM_STOP	= DATEADD(MONTH, 3, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_WOID	= (SELECT ID FROM dbo.FACT_WO_DATA WHERE WO_No = 'NON-WO TIME')

	--======================================================================================================================================================
	-- OHS Data
	--======================================================================================================================================================
	-- DELETE from FACT_RSE_OHS_DATA of WO's that no long exist
	PRINT 'DELETE from FACT_RSE_OHS_DATA of entries with DRIVE, SHIFT, TRAVEL that no long exist:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	DELETE
	FROM dbo.FACT_RSE_OHS_DATA
	WHERE WO_ID NOT IN (SELECT WO_ID FROM dbo.FACT_WO_DATA)

	DELETE
	FROM dbo.FACT_RSE_OHS_DATA
	WHERE ID IN (	SELECT	R.ID
					FROM dbo.FACT_RSE_OHS_DATA R
						LEFT OUTER JOIN
							(	
								
								SELECT	X.OHS_ID
										, WO_ID
										, DateKey
										, Purpose_ID
								FROM
								(
									SELECT	DISTINCT T1.ID	AS OHS_ID
											, WOH.ID		AS WO_ID
											, D.DateKey		AS DateKey
											, P.ID			AS Purpose_ID
											, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.FACT_WO_DATA WOH ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Purpose IN ('DRIVE', 'SHIFT', 'TRAVEL') -- DIM_RESSCHED_TYPE = 7, 18, 20
										AND RSE.No_ <> ''
										AND RSE.Type = 1
										AND RSE.[Work Order No_] <> 'NON-WO TIME'

									UNION ALL
									SELECT	T1.ID AS OHS_ID
											, @PARM_WOID  AS WO_ID
											, D.DateKey
											, P.ID AS Purpose_ID
											, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN EXM_DW001.dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										INNER JOIN EXM_DW001.dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
										LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																									AND OS.type = 'RESSCHED_TYPE'
																									AND OS.productive_time = 0
									WHERE RSE.[Work Order No_] = 'NON-WO TIME'
										AND RSE.No_ <> ''
										AND RSE.Type = 1
										AND OS.setting IS NULL

									-- Time Off Days
									UNION ALL
									SELECT	T.ID AS OHS_ID
											, @PARM_WOID  AS WO_ID
											, D.DateKey
											, P.ID AS Purpose_ID
											, '1900-01-01 00:00:00.000' AS Start_Time
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																					AND OS.type = 'RESSCHED_TYPE'
																					AND OS.productive_time = 0
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Type = 1
										AND RSE.No_ <> ''
										AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
										AND DATEPART(WEEKDAY, RSE.[Date]) NOT IN (1, 7)

									-- 'TRAINING'
									UNION ALL
									SELECT	T.ID AS OHS_ID
											, @PARM_WOID  AS WO_ID
											, D.DateKey
											, P.ID AS Purpose_id
											, '1900-01-01 00:00:00.000' AS Start_Time
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
										INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Type = 1
										AND RSE.No_ <> ''
										AND RSE.Purpose = 'TRAINING'

									-- 'HOLIDAY' and 'PROD_OFF_PTO' 
									UNION ALL
									SELECT	T.ID AS OHS_ID
											, @PARM_WOID  AS WO_ID
											, D.DateKey
											, P.ID AS Purpose_id
											, '1900-01-01 00:00:00.000' AS Start_Time
									FROM dbo.DIM_TECHS T
										INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
										INNER JOIN dbo.DIM_DATES D ON D.FullDate = H.holiday
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END COLLATE Latin1_General_100_CI_AS
									WHERE T.Employment_Date <= H.holiday

									-- ROTATION Days
									UNION ALL
									SELECT	DISTINCT T.ID AS OHS_ID
											, @PARM_WOID  AS WO_ID
											, D.DateKey
											, P.ID AS Purpose_id
											, '1900-01-01 00:00:00.000' AS Start_Time
									FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										INNER JOIN dbo.DIM_DATES D ON D.WeekOf = DATEADD(DAY, - DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date)
																	AND D.DayNumberOfWeek NOT IN (1, 7)
										INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
									WHERE RSE.Type = 1
										AND RSE.No_ <> ''
										AND RSE.Purpose = 'ROTATION'
								) X
							) RSE ON RSE.OHS_ID = R.OHS_ID
								AND RSE.WO_ID = R.WO_ID
								AND RSE.DateKey = R.DateKey
								AND RSE.Purpose_ID = R.Purpose_ID
					WHERE RSE.OHS_ID IS NULL)

	--======================================================================================================================================================
	-- UPDATE WOs FACT_RSE_OHS_DATA
	PRINT 'UPDATE WOs FACT_RSE_OHS_DATA:  ' + CONVERT(VARCHAR, GETDATE(), 22)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		OHS_ID					INT
		, WO_ID					INT
		, DateKey				INT
		, Row_No				INT
		, Purpose_ID			INT
		, Start_Time			DATETIME
		, Stop_Time				DATETIME
		, Shift_Duration		DEC(10,2)
		, Screening_Start		DATETIME
		, Screening_Stop		DATETIME
		, Screening_Duration	DEC(10,2)
	)

	INSERT INTO #TBL_TEMP
		SELECT	X.OHS_ID
				, X.WO_ID
				, X.DateKey
				, ROW_NUMBER() OVER (PARTITION BY X.OHS_ID, X.WO_ID, X.DateKey ORDER BY X.Start_Time) AS Row_No
				, X.Purpose_ID
				, X.Start_Time
				, X.Stop_Time
				, X.Shift_Duration
				, X.Screening_Start
				, X.Screening_Stop
				, X.Screening_Duration
		FROM
		(
			SELECT	T1.ID AS OHS_ID
					, WOH.ID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_ID
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
				INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN EXM_DW001.dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN EXM_DW001.dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.No_ <> ''
				AND RSE.Type = 1
				AND RSE.Purpose IN ('DRIVE', 'SHIFT', 'TRAVEL') -- DIM_RESSCHED_TYPE = 7, 18, 20
				AND RSE.[Work Order No_] <> 'NON-WO TIME'
	
			UNION ALL
			SELECT	T1.ID AS OHS_ID
					, @PARM_WOID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_ID
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN EXM_DW001.dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN EXM_DW001.dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																			AND OS.type = 'RESSCHED_TYPE'
																			AND OS.productive_time = 0
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.[Work Order No_] = 'NON-WO TIME'
				AND RSE.No_ <> ''
				AND RSE.Type = 1
				AND OS.setting IS NULL
		) X

	INSERT INTO #TBL_TEMP
		-- Time Off Days
		SELECT	X.OHS_ID
				, X.WO_ID
				, X.DateKey
				, COALESCE(R.MAX_RowNo + 1, 1) AS Row_No
				, X.Purpose_ID
				, X.Start_Time
				, X.Stop_Time
				, X.Shift_Duration
				, X.Screening_Start
				, X.Screening_Stop
				, X.Screening_Duration
		FROM
		(
			SELECT	T.ID	AS OHS_ID
					, @PARM_WOID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_ID
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
															AND OS.type = 'RESSCHED_TYPE'
															AND OS.productive_time = 0
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
				AND DATEPART(WEEKDAY, RSE.[Date]) NOT IN (1, 7)

			-- 'TRAINING'
			UNION ALL
			SELECT	T.ID	AS OHS_ID
					, @PARM_WOID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose = 'TRAINING'

			-- 'HOLIDAY' and 'PROD_OFF_PTO' 
			UNION ALL
			SELECT	T.ID	AS OHS_ID
					, @PARM_WOID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, '1900-01-01 00:00:00.000' AS Start_Time
					, '1900-01-01 08:00:00.000' AS Stop_Time
					, CONVERT(DEC(10,2), 8.00) AS Shift_Duration
					, '1900-01-01 00:00:00.000' AS Screening_Start
					, '1900-01-01 00:00:00.000' AS Screening_Stop
					, CONVERT(DEC(10,2), 0.00) AS Screening_Duration
			FROM dbo.DIM_TECHS T
				INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																	AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = H.holiday
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END COLLATE Latin1_General_100_CI_AS
			WHERE T.Employment_Date <= H.holiday

			-- ROTATION Days
			UNION ALL
			SELECT	DISTINCT T.ID	AS OHS_ID
					, @PARM_WOID AS WO_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_DATES D ON D.WeekOf = DATEADD(DAY, - DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date)
											AND D.DayNumberOfWeek NOT IN (1, 7)
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose = 'ROTATION'
		) X
			LEFT OUTER JOIN
				(
					SELECT	OHS_ID
							, DateKey
							, MAX(Row_No) AS MAX_RowNo
					FROM dbo.FACT_RSE_OHS_DATA
					GROUP BY OHS_ID
							, DateKey
				) R ON R.OHS_ID = X.OHS_ID
					AND R.DateKey = X.DateKey

	UPDATE FACT
	SET	FACT.WO_ID					= N.WO_ID
		, FACT.Start_Time			= N.Start_Time
		, FACT.Stop_Time			= N.Stop_Time
		, FACT.Shift_Duration		= N.Shift_Duration
		, FACT.Screening_Start		= N.Screening_Start
		, FACT.Screening_Stop		= N.Screening_Stop
		, FACT.Screening_Duration	= N.Screening_Duration
	FROM dbo.FACT_RSE_OHS_DATA FACT
		INNER JOIN
			(
				SELECT	ID
						, COALESCE(CONVERT(VARCHAR, WO_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Start_Time),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Stop_Time),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(5), Shift_Duration),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Screening_Start),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Screening_Stop),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(5), Screening_Duration),'') AS Current_CompSTR
				FROM dbo.FACT_RSE_OHS_DATA
			) C ON C.ID = FACT.ID
		INNER JOIN
			(
				SELECT	OHS_ID
						, WO_ID
						, DateKey
						, Row_No
						, Purpose_ID
						, Start_Time
						, Stop_Time
						, Shift_Duration
						, Screening_Start
						, Screening_Stop
						, Screening_Duration
						, COALESCE(CONVERT(VARCHAR, WO_ID),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Start_Time),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Stop_Time),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(5), Shift_Duration),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Screening_Start),'') + '~'
							+ COALESCE(CONVERT(VARCHAR, Screening_Stop),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(5), Screening_Duration),'') AS NEW_CompSTR
				FROM #TBL_TEMP
			) N ON N.OHS_ID = FACT.OHS_ID
				AND N.WO_ID = FACT.WO_ID
				AND N.DateKey = FACT.DateKey
				AND N.Row_No = FACT.Row_No
				AND N.Purpose_ID = FACT.Purpose_ID
	WHERE Current_CompSTR <> NEW_CompSTR

	--======================================================================================================================================================
	-- INSERT new FACT_RSE_OHS_DATA into dbo.FACT_RSE_OHS_DATA table
	PRINT 'INSERT new FACT_RSE_OHS_DATA into dbo.FACT_RSE_OHS_DATA table:  ' + CONVERT(VARCHAR, GETDATE(), 22)
	INSERT INTO dbo.FACT_RSE_OHS_DATA (OHS_ID, WO_ID, DateKey, Row_No, Purpose_ID, Start_Time, Stop_Time, Shift_Duration, Screening_Start, Screening_Stop, Screening_Duration)
		SELECT	Z.OHS_ID
				, Z.WO_ID
				, Z.DateKey
				, Z.Row_No
				, Z.Purpose_ID
				, Z.Start_Time
				, Z.Stop_Time
				, Z.Shift_Duration
				, Z.Screening_Start
				, Z.Screening_Stop
				, Z.Screening_Duration
		FROM
		(
			SELECT	X.OHS_ID
					, X.WO_ID
					, X.DateKey
					, ROW_NUMBER() OVER (PARTITION BY X.OHS_ID, X.WO_ID, X.DateKey ORDER BY X.Start_Time) AS Row_No
					, X.Purpose_ID
					, X.Start_Time
					, X.Stop_Time
					, X.Shift_Duration
					, X.Screening_Start
					, X.Screening_Stop
					, X.Screening_Duration
			FROM
			(
				SELECT	T1.ID AS OHS_ID
						, WOH.ID AS WO_ID
						, D.DateKey
						, P.ID AS Purpose_ID
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
						, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
								THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
								ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
								END AS Shift_Duration
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
						, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
								THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
								ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
								END AS Screening_Duration
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN EXM_DW001.dbo.FACT_WO_DATA WOH ON WOH.WO_No = RSE.[Work Order No_] COLLATE Latin1_General_100_CI_AS
					INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.Date
					INNER JOIN EXM_DW001.dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
					INNER JOIN EXM_DW001.dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
				WHERE RSE.No_ <> ''
					AND RSE.Type = 1
					AND RSE.Purpose IN ('DRIVE', 'SHIFT', 'TRAVEL') -- DIM_RESSCHED_TYPE = 7, 18, 20
					AND RSE.[Work Order No_] <> 'NON-WO TIME'
	
				UNION ALL
				SELECT	T1.ID AS OHS_ID
						, @PARM_WOID AS WO_ID
						, D.DateKey
						, P.ID AS Purpose_ID
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
						, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
								THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
								ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
								END AS Shift_Duration
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
						, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
						, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
								THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
								ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
								END AS Screening_Duration
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.Date
					INNER JOIN EXM_DW001.dbo.DIM_TECHS T1 ON T1.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
					INNER JOIN EXM_DW001.dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																				AND OS.type = 'RESSCHED_TYPE'
																				AND OS.productive_time = 0
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND RSE.[Work Order No_] = 'NON-WO TIME'
					AND RSE.No_ <> ''
					AND RSE.Type = 1
					AND OS.setting IS NULL
			) X
		) Z
			LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA FACT ON FACT.OHS_ID = Z.OHS_ID
														AND FACT.WO_ID = Z.WO_ID
														AND FACT.DateKey = Z.DateKey
														AND FACT.Row_No = Z.Row_No
														AND FACT.Purpose_ID = Z.Purpose_ID
		WHERE FACT.ID IS NULL

	INSERT INTO dbo.FACT_RSE_OHS_DATA (OHS_ID, WO_ID, DateKey, Row_No, Purpose_ID, Start_Time, Stop_Time, Shift_Duration, Screening_Start, Screening_Stop, Screening_Duration)
		SELECT	X.OHS_ID
				, @PARM_WOID AS WO_ID
				, X.DateKey
				, COALESCE(R.MAX_RowNo + 1, 1) AS Row_No
				, X.Purpose_ID
				, X.Start_Time
				, X.Stop_Time
				, X.Shift_Duration
				, X.Screening_Start
				, X.Screening_Stop
				, X.Screening_Duration
		FROM
		(
			-- Time Off Days
			SELECT	T.ID	AS OHS_ID
					, D.DateKey
					, P.ID AS Purpose_ID
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
															AND OS.type = 'RESSCHED_TYPE'
															AND OS.productive_time = 0
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
				AND DATEPART(WEEKDAY, RSE.[Date]) NOT IN (1, 7)

			-- 'TRAINING'
			UNION ALL
			SELECT	T.ID	AS OHS_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = RSE.Date
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose = 'TRAINING'

			-- 'HOLIDAY' and 'PROD_OFF_PTO' 
			UNION ALL
			SELECT	T.ID	AS OHS_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, '1900-01-01 00:00:00.000' AS Start_Time
					, '1900-01-01 08:00:00.000' AS Stop_Time
					, CONVERT(DEC(10,2), 8.00) AS Shift_Duration
					, '1900-01-01 00:00:00.000' AS Screening_Start
					, '1900-01-01 00:00:00.000' AS Screening_Stop
					, CONVERT(DEC(10,2), 0.00) AS Screening_Duration
			FROM dbo.DIM_TECHS T
				INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																	AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
				INNER JOIN dbo.DIM_DATES D ON D.FullDate = H.holiday
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END COLLATE Latin1_General_100_CI_AS
			WHERE T.Employment_Date <= H.holiday


			-- ROTATION Days
			UNION ALL
			SELECT	DISTINCT T.ID	AS OHS_ID
					, D.DateKey
					, P.ID AS Purpose_id
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)) AS Start_Time
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5)) AS Stop_Time
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Start Time], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[Stop Time], 120), 12, 5))) * 1.0) / 60)
							END AS Shift_Duration
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)) AS Screening_Start
					, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5)) AS Screening_Stop
					, CASE	WHEN DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) < 0
							THEN CONVERT(DEC(10,2), 24 + (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							ELSE CONVERT(DEC(10,2), (DATEDIFF(MINUTE, CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_start], 120), 12, 5)), CONVERT(DATETIME, SUBSTRING(CONVERT(VARCHAR(20), RSE.[screening_stop], 120), 12, 5))) * 1.0) / 60)
							END AS Screening_Duration
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.DIM_DATES D ON D.WeekOf = DATEADD(DAY, - DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date)
											AND D.DayNumberOfWeek NOT IN (1, 7)
				INNER JOIN dbo.DIM_RESSCHED_TYPE P ON P.Purpose = RSE.Purpose COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.Type = 1
				AND RSE.No_ <> ''
				AND RSE.Purpose = 'ROTATION'
		) X
			LEFT OUTER JOIN
				(
					SELECT	OHS_ID
							, DateKey
							, MAX(Row_No) AS MAX_RowNo
					FROM dbo.FACT_RSE_OHS_DATA
					GROUP BY OHS_ID
							, DateKey
				) R ON R.OHS_ID = X.OHS_ID
					AND R.DateKey = X.DateKey
			LEFT OUTER JOIN dbo.FACT_RSE_OHS_DATA FACT ON FACT.OHS_ID = X.OHS_ID
														AND FACT.WO_ID = @PARM_WOID
														AND FACT.DateKey = X.DateKey
														--AND FACT.Row_No = COALESCE(R.MAX_RowNo + 1, 1)
														AND FACT.Purpose_ID = X.Purpose_ID
		WHERE FACT.ID IS NULL

END


GO


