DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SCHED		VARCHAR(20)
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_TYPE		VARCHAR(20)

SET @PARM_START = '8/25/2013'
SET @PARM_STOP = '9/28/2013'
SET @PARM_SCHED = 'BOOKED'
SET @PARM_TYPE = ''
SET @PARM_SERVICE = 'AUDIO'

DECLARE @TBL_RPR_BACKLOG TABLE
(
	WO_no			VARCHAR(20)
	, RPR_OHS_DAYS	DEC(5,2)
)

INSERT INTO @TBL_RPR_BACKLOG
	SELECT	WO_no
			, dbo.uf_NAV_WOL_TotalOHSReq_Actual(WO_no) AS RPR_OHS_DAYS
	FROM
	(
		SELECT	WOH.No_ AS WO_no
				, dbo.uf_NAV_WO_RevenueStatus(WOH.No_) AS revenue_status
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_  = WOH.[Customer No_]
			LEFT OUTER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		WHERE WOH.service_type IN (@PARM_SERVICE)
		AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
	) T

	WHERE ((revenue_status IN ('OPEN') AND @PARM_SCHED = 'OPEN')
		OR (revenue_status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_SCHED = 'BOOKED'))

select * from @TBL_RPR_BACKLOG ORDER BY WO_No

DECLARE @TBL_OHS_DEPLOYMENT TABLE
(
	AE					VARCHAR(65)
	, REGION_TYPE		VARCHAR(65)
	, REGION_NAME		VARCHAR(255)
	, WO_No				VARCHAR(20)
--	, OHS_ID			VARCHAR(25)
--	, DATE				DATETIME
	, HRS			DEC(5,2)
	, OHS_DEPLOY_DAYS	DEC(5,2)
)

INSERT INTO @TBL_OHS_DEPLOYMENT
	SELECT	AE
			, REGION_TYPE
			, REGION_NAME
			, WO_No
--			, OHS_ID
--			, DATE
			, SUM(HRS) AS HRS
			, SUM(T.PROD_Days_plan) AS OHS_DEPLOY_DAYS
	FROM
	(
		SELECT	DISTINCT WOH.[Account Administrator] AS AE
				, RSE.No_ AS OHS_ID
				, REG.type AS REGION_TYPE
				, REG.NAME AS REGION_NAME
				, WOH.No_ AS WO_No
				, RSE.Date
				, RSE.Duration AS HRS
				, dbo.uf_NAV_RSE_ShiftSize(RSE.Duration, RSE.[Work Order No_], 0) AS PROD_Days_plan
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_

			LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN (@PARM_SERVICE)
			AND (WOH.Status NOT IN ('OPEN', 'LOST', 'CANCELLED'))
			AND WOH.[Account Administrator] <> 'MTROIANO' 
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'SHIFT'
	) T
--		INNER JOIN MIS_Reports.dbo.uv_NAV_RSE_Productive_Hours HRS	ON HRS.RES_No = T.OHS_ID
--																	AND HRS.service_date = T.DATE
	GROUP BY AE
			, REGION_TYPE
			, REGION_NAME
--			, DATE
			, WO_No
--			, OHS_ID

SELECT * FROM @TBL_OHS_DEPLOYMENT ORDER BY WO_No

SELECT * FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WHERE NO_ = '316365'
SELECT * FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] WHERE [Work Order No_] = '316365'
--SELECT	RPR.* 
--		, OHS.WO_No
--		, OHS.OHS_DEPLOY_DAYS
--FROM @TBL_RPR_BACKLOG RPR
--	LEFT OUTER JOIN @TBL_OHS_DEPLOYMENT OHS ON OHS.WO_No = RPR.WO_No
--WHERE OHS.WO_No IS NULL