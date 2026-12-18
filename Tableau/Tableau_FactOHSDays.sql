
	DECLARE	@PARM_Period_Start	VARCHAR(31)
	DECLARE @PARM_Period_Stop	VARCHAR(31)

	SET @PARM_Period_Start	= 'Period 1 2019'
	SET @PARM_Period_Stop	= 'Period 12 2019'

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME
	SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_Period_Start)
	SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_Period_Stop)


	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_ProdDays'))
	DROP TABLE #TBL_ProdDays;

	CREATE TABLE #TBL_ProdDays
	(
		RSE_No			VARCHAR(20)
		, DTE			DATETIME
		, Purpose		VARCHAR(20)
		, Purpose_Label	VARCHAR(1)
		, Prod_Days		DEC(10,1)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TimeOff'))
	DROP TABLE #TBL_TimeOff;

	--INSERT INTO #TBL_ProdDays
SELECT *
FROM dbo.DIM_TECHS T
	INNER JOIN
		(
				SELECT	RSE_No
						, DTE
						, 'SHIFT' AS Purpose
						, 'S' AS Purpose_Label
						, WO_ID
						, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
				FROM
				(
					SELECT	RSE.No_ AS RSE_No
							, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END AS DTE
							, WO.ID AS WO_ID
							, RSE.Type AS RSE_Type
							, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, CUS.Customer_No, WO.Service_Date, 1) AS Contract_Day
							, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])) AS Shift_Duration
					FROM dbo.DIM_WORKORDERHEADER WO 
						INNER JOIN dbo.DIM_CUSTOMERS CUS ON CUS.ID = WO.Customer_ID
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WO.WO_No COLLATE Latin1_General_100_CI_AS
					WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
						AND RSE.Purpose = 'SHIFT'
						AND RSE.No_ <> ''
					GROUP BY RSE.No_
						, CASE WHEN YEAR(RSE.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE.Date)) ELSE NULL END
						, WO.ID
						, RSE.Type
						, CUS.Customer_No
						, WO.Service_Date
				) X
				GROUP BY RSE_No
						, DTE
						, WO_ID
						, RSE_Type

				-- Time Off Days
				UNION ALL
				SELECT	RSE.No_ AS RSE_No
						, RSE.[Date] AS DTE
						, RSE.Purpose
						, LEFT(RSE.Purpose, 1) AS Purpose_Label
						, WO.ID AS WO_ID
						, CONVERT(DEC(10,1), 1) AS RSE_OHS_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN dbo.DIM_WORKORDERHEADER WO ON WO.WO_No = RSE.[Work Order No_]  COLLATE Latin1_General_100_CI_AS
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																AND OS.type = 'RESSCHED_TYPE'
																AND OS.productive_time = 0
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND RSE.Type = 1
					AND RSE.No_ <> ''
					AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
					AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)

				-- 'TRAINING'
				UNION ALL
				SELECT	RSE.No_ AS RSE_No
						, RSE.[Date] AS DTE
						, 'TRAINING' AS Purpose
						, 'T' AS Purpose_Label
						, WO.ID AS WO_ID
						, CONVERT(DEC(10,1), 1) AS RSE_OHS_Days
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN dbo.DIM_WORKORDERHEADER WO ON WO.WO_No = RSE.[Work Order No_]  COLLATE Latin1_General_100_CI_AS
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND RSE.Type = 1
					AND RSE.No_ <> ''
					AND RSE.Purpose = 'TRAINING'
					AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)

				-- 'HOLIDAY' and 'PROD_OFF_PTO' 
				UNION ALL
				SELECT	T.RSE_No COLLATE Latin1_General_100_CI_AS AS RSE_No
						, H.holiday AS DTE
						, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS Purpose
						, CASE WHEN H.field = 0 THEN 'H' ELSE 'P' END AS Purpose_Label
						, WO.ID AS WO_ID
						, CONVERT(DEC(10,1), 1) AS RSE_OHS_Days
				FROM dbo.DIM_TECHS T
					INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																		AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
					CROSS JOIN dbo.DIM_WORKORDERHEADER WO 
				WHERE T.Employment_Date <= H.holiday
					AND WO.WO_No = 'NON-WO TIME'

				-- ROTATION Days
				UNION ALL
				SELECT	RSE_No
						, DATEADD(DAY, D.date_index, DTE) AS DTE
						, Purpose
						, Purpose_Label
						, WO_ID
						, RSE_OHS_Days
				FROM
				(
						SELECT	DISTINCT RSE.No_ AS RSE_No
								, RSE.Date AS DTE
								, RSE.Purpose
								, 'R' AS Purpose_Label
								, WO.ID AS WO_ID
								, CONVERT(DEC(10,1), 1) AS RSE_OHS_Days
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							INNER JOIN dbo.DIM_WORKORDERHEADER WO ON WO.WO_No = RSE.[Work Order No_]  COLLATE Latin1_General_100_CI_AS
							INNER JOIN dbo.DIM_TECHS T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
						WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
							AND RSE.Type = 1
							AND RSE.No_ <> ''
							AND RSE.Purpose = 'ROTATION'
				) A
					CROSS JOIN MIS_Reports.dbo.Date_Index D
				WHERE DATEADD(DAY, D.date_index, DTE) BETWEEN DTE AND DATEADD(DAY, 5, DTE)
		) X ON X.RSE_No = T.RSE_No
WHERE T.RSE_No = '100014'
/*
	--INSERT INTO dbo.Tableau_FactOHSDays
		SELECT	T.RSE_No
				, T.DTE
				, CASE WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN 'ROTSHIFT' ELSE COALESCE(O.Purpose, S.Purpose) END AS Purpose
				--, COALESCE(O.Purpose_Label, S.Purpose_Label) AS Purpose_Label
				, CASE	WHEN T.DTE < T.Employment_Date THEN 'X' ELSE COALESCE(O.Purpose_Label, S.Purpose_Label, 'NA') END AS Purpose_Label
				, S.Prod_Days
				, O.TimeOff_Days
				, CASE WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN COALESCE(S.Prod_Days, 0) ELSE COALESCE(S.Prod_Days, 0) + COALESCE(O.TimeOff_Days, 0) END AS Total_Days
				, CASE	WHEN T.DTE < T.Employment_Date THEN 'X'
						WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN 'R/' + CONVERT(VARCHAR(5), S.Prod_Days) 
						WHEN S.Purpose_Label = 'S' THEN CONVERT(VARCHAR(5), S.Prod_Days) 
						ELSE O.Purpose_Label END AS DisplayLabel
		FROM #TBL_Techs T
			LEFT OUTER JOIN #TBL_ProdDays S ON S.RSE_No = T.RSE_No
										AND S.DTE = T.DTE
			LEFT OUTER JOIN #TBL_TimeOff O ON O.RSE_No = T.RSE_No
										AND O.DTE = T.DTE

GO
*/
