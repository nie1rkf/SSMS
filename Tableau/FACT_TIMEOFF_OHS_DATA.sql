--============================================================================================================================================
INSERT INTO dbo.FACT_TIMEOFF_OHS_DATA (OHS_ID, DateKey, TO_Purpose, TO_Label, TO_Days)
	SELECT	X.OHS_ID		
			, X.DateKey	
			, X.TO_Purpose
			, X.TO_Label	
			, X.TO_Days	
	FROM	  
	(
		SELECT	T.ID AS OHS_ID
				, D.DateKey
				, RSE.Purpose AS TO_Purpose
				, LEFT(RSE.Purpose, 1) AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TO_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE 
			INNER JOIN 
				(
					SELECT	MIN(Service_Start_Date) AS MIN_Service_Start_Date
							, MAX(Service_End_Date) AS MAX_Service_End_Date
					FROM dbo.FACT_WO_DATA 
					WHERE ServiceType_ID IN (2,4,8)	-- AUDIO, MMP, XRAY
				) WO ON RSE.Date BETWEEN WO.MIN_Service_Start_Date AND WO.MAX_Service_End_Date
			INNER JOIN EXM_DW001.dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.[Date] 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
														AND OS.type = 'RESSCHED_TYPE'
														AND OS.productive_time = 0
		WHERE RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
			AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)

		-- 'TRAINING'
		UNION ALL
		SELECT	T.ID AS OHS_ID
				, D.DateKey
				, 'TRAINING' AS TO_Purpose
				, 'T' AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TO_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN 
				(
					SELECT	MIN(Service_Start_Date) AS MIN_Service_Start_Date
							, MAX(Service_End_Date) AS MAX_Service_End_Date
					FROM dbo.FACT_WO_DATA 
					WHERE ServiceType_ID IN (2,4,8)
				) WO ON RSE.Date BETWEEN WO.MIN_Service_Start_Date AND WO.MAX_Service_End_Date
			INNER JOIN EXM_DW001.dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = RSE.[Date] 
		WHERE RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'TRAINING'

		-- 'HOLIDAY' and 'PROD_OFF_PTO' 
		UNION ALL
		SELECT	T.ID AS OHS_ID
				, D.DateKey
				, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS TO_Purpose
				, CASE WHEN H.field = 0 THEN 'H' ELSE 'P' END AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TO_Days
		FROM dbo.DIM_TECHS T
			INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
			INNER JOIN 
				(
					SELECT	MIN(Service_Start_Date) AS MIN_Service_Start_Date
							, MAX(Service_End_Date) AS MAX_Service_End_Date
					FROM dbo.FACT_WO_DATA 
					WHERE ServiceType_ID IN (2,4,8)
				) WO ON H.holiday BETWEEN WO.MIN_Service_Start_Date AND WO.MAX_Service_End_Date
			INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.FullDate = H.holiday
			INNER JOIN 
				(
					SELECT	OHS_ID
							, DATEADD(DAY, 30, MAX(CONVERT(DATETIME, CONVERT(VARCHAR(10), DateKey, 101)))) AS MAX_RSE_DateKey
					FROM dbo.FACT_RSE_OHS_DATA
					GROUP BY OHS_ID
				) R ON R.OHS_ID = T.ID
					AND R.MAX_RSE_DateKey >= D.FullDate
		WHERE T.Employment_Date <= H.holiday

		-- ROTATION Days
		UNION ALL
		SELECT	T.ID AS OHS_ID
				, D.DateKey
				, RSE.Purpose AS TO_Purpose
				, 'R' AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TO_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			FULL OUTER JOIN dbo.DIM_DATES D ON D.WeekOf = RSE.Date
									AND D.DayNumberOfWeek NOT IN (1, 7)
			INNER JOIN 
				(
					SELECT	MIN(Service_Start_Date) AS MIN_Service_Start_Date
							, MAX(Service_End_Date) AS MAX_Service_End_Date
					FROM dbo.FACT_WO_DATA 
					WHERE ServiceType_ID IN (2,4,8)	-- AUDIO, MMP, XRAY
				) WO ON RSE.Date BETWEEN WO.MIN_Service_Start_Date AND WO.MAX_Service_End_Date
			INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
		WHERE RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'ROTATION'
			AND D.DateKey IS NOT NULL

	) X
		LEFT OUTER JOIN dbo.FACT_TIMEOFF_OHS_DATA T ON T.OHS_ID = X.OHS_ID
												AND T.DateKey = X.DateKey
												AND T.TO_Label = X.TO_Label COLLATE Latin1_General_100_CI_AS
	WHERE T.ID IS NULL
	ORDER BY X.OHS_ID, X.DateKey


