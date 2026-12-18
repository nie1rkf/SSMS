DECLARE @PARM_Period_Start	VARCHAR(31)
DECLARE @PARM_Period_Stop	VARCHAR(31)
SET @PARM_Period_Start	= 'Period 1 2019' 
SET @PARM_Period_Stop	= 'Period 12 2019'


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOs'))
DROP TABLE #TBL_WOs;

CREATE TABLE #TBL_WOs
(
	Period_Yr	INT
	, Period_No	INT
	, WO_No		VARCHAR(20)
	, Service_Type	VARCHAR(20)
)
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Period_Yr	INT
	, Period_No	INT
	, WO_Class	VARCHAR(20)
	, UNIT_Days	DEC(10,2)
)

INSERT INTO #TBL_WOs
	-- 2019
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period_No
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_Period_Start)
								AND (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_Period_Stop)
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

	UNION ALL
	-- 2018
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period_No
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = REPLACE(@PARM_Period_Start, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Start, 4)) - 1)))
								AND (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = REPLACE(@PARM_Period_Stop, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Stop, 4)) - 1)))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

	UNION ALL
	-- 2017
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period_No
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = REPLACE(@PARM_Period_Start, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Start, 4)) - 2)))
								AND (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = REPLACE(@PARM_Period_Stop, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Stop, 4)) - 2)))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

	UNION ALL
	-- 2016
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period_No
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = REPLACE(@PARM_Period_Start, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Start, 4)) - 3)))
								AND (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = REPLACE(@PARM_Period_Stop, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Stop, 4)) - 3)))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

	UNION ALL
	-- 2015
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Period_Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period_No
			, WOH.No_ AS WO_No
			, WOH.service_type AS Service_Type
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = REPLACE(@PARM_Period_Start, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Start, 4)) - 4)))
								AND (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = REPLACE(@PARM_Period_Stop, RIGHT(@PARM_Period_Start, 4), CONVERT(VARCHAR(4), CONVERT(INT, RIGHT(@PARM_Period_Stop, 4)) - 4)))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

INSERT INTO #TBL_FINAL
	SELECT	Period_Yr
			, Period_No
			, WO_Class
			, SUM(UNIT_Days) AS UNIT_Days
	FROM
	(
		SELECT	WO.Period_Yr
				, WO.Period_No
				, WO.WO_No
				, CASE WHEN W1.CT = 1 THEN 'Audio Only' ELSE 'Audio Plus' END AS WO_Class
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_No) AS UNIT_Days
		FROM #TBL_WOs WO
			INNER JOIN
				(
					SELECT	WO_No
							, SUM(CT) AS CT
					FROM
					(
						SELECT [Work Order No_] AS WO_No
								, COUNT(*) CT
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P 
									INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
									INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
								ON P.panel_no = W.No_
						WHERE W.Type = 'PANEL'
							AND T.dp_table IN (SELECT DISTINCT dp_table FROM EXM_NAVISION.dbo.Examinetics$test WHERE dp_table NOT IN ('', 'QUESTIONNAIRE'))
						GROUP BY [Work Order No_]

						UNION ALL			
						SELECT [Work Order No_] AS WO_No
								, COUNT(*) CT
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE TYPE = 'TEST'
							AND T.dp_table IN (SELECT DISTINCT dp_table FROM EXM_NAVISION.dbo.Examinetics$test WHERE dp_table NOT IN ('', 'QUESTIONNAIRE'))
						GROUP BY [Work Order No_]
					) R 
					GROUP BY WO_No
				) W1 ON W1.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
		WHERE Service_Type IN ('AUDIO', 'XRAY')
	) X
	GROUP BY Period_Yr
			, Period_No
			, WO_Class

	UNION ALL
	SELECT	Period_Yr
			, Period_No
			, 'MMP' AS WO_Class
			, SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO_No)) AS UNIT_Days
	FROM #TBL_WOs
	WHERE Service_Type = 'MMP'
	GROUP BY Period_Yr
			, Period_No

SELECT * FROM #TBL_FINAL --where Period_Yr = 2019 order by Period_No, WO_Class
