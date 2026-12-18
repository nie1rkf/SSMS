DECLARE @PARM_PERIOD	VARCHAR(31)

SET @PARM_PERIOD	= 'PERIOD 3 2016'

DECLARE @PARM_START_PERIOD	DATETIME
DECLARE @PARM_STOP_PERIOD	DATETIME

SET @PARM_START_PERIOD	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP_PERIOD	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

IF OBJECT_ID('tempdb..#TBL_REGION_ASSIGNMENTS') IS NOT NULL
    DROP TABLE #TBL_REGION_ASSIGNMENTS

CREATE TABLE #TBL_REGION_ASSIGNMENTS
(
	ROW_NO			INT
	, RES_Name		VARCHAR(30)
	, Assigned_AE	VARCHAR(65)
)

INSERT INTO #TBL_REGION_ASSIGNMENTS
	SELECT	ROW_NUMBER() OVER (ORDER BY RES_Name) AS ROW_NO
			, RES_Name
			,  Assigned_AE
	FROM
	(
		SELECT	DISTINCT FA.No_	AS RES_Name
				, T.AE			AS Assigned_AE
		FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset] FA
			LEFT OUTER JOIN
				(
					SELECT	RM.owner		AS AE
							, RR.target		AS RES_No
							, RM.region_no	AS Region_No
							, RM.name		AS Region_Name	
					FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
						INNER JOIN EXAM_PROD.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
					WHERE RM.date_start <= @PARM_START_PERIOD
						AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP_PERIOD)
						AND	 RR.type IN ('UNIT')
				) T ON T.RES_No = FA.No_
			WHERE Blocked = 0
				AND Inactive = 0
				AND [Resource Type] = 2
				AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
	) T

--SELECT * FROM #TBL_REGION_ASSIGNMENTS ORDER BY RES_Name

--==================================================================================================================================================
-- Create the #TBL_TEMP table - BOOKED WO's for current period
--==================================================================================================================================================
--INSERT INTO #TBL_TEMP
	SELECT	RSE_UNIT
			, WE
			, CASE WHEN CHARINDEX('.', WO_AE) > 0 THEN LEFT(WO_AE, 1) + SUBSTRING(WO_AE, CHARINDEX('.', WO_AE) + 1, 1) ELSE LEFT(WO_AE, 2) END AS WO_AE
			, CONVERT(DEC(10,1), SUM((UNIT_Days))) AS UNIT_Days
	FROM
	(
		SELECT	WOH.[Account Administrator]	AS WO_AE
				, DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date) AS WE
				, RSE.RSE_UNIT				AS RSE_UNIT
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN  
				(
					SELECT	DISTINCT [Work Order No_]	AS WO_No
							, No_						AS RSE_UNIT
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 2
				)	RSE ON RSE.WO_No= WOH.No_
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Start_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')
			AND WOH.service_type = 'AUDIO'
	) T
	GROUP BY RSE_UNIT
			, WE
			, WO_AE
--SELECT * FROM #TBL_TEMP
