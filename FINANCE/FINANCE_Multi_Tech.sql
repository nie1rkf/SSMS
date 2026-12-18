DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

--SET @PARM_CLIENTID = '100692'  -- Ameren
--SET @PARM_CLIENTID = '100313'  -- OWENS CORNING WORLD  HQ
--SET @PARM_CLIENTID = '103145'  -- ConAgra
SET @PARM_START = '8/25/2013'
SET @PARM_STOP = '9/28/2013'

DECLARE @PAM_CLIENTID	VARCHAR(12)
DECLARE @PAM_FACILITYID	VARCHAR(12)
DECLARE @PAM_START		DATETIME
DECLARE @PAM_STOP		DATETIME

SET @PAM_CLIENTID	= @PARM_CLIENTID	
SET	@PAM_FACILITYID	= @PARM_FACILITYID
SET	@PAM_START		= @PARM_START		
SET	@PAM_STOP		= @PARM_STOP		

DECLARE @TBL_EXAM_PROD TABLE
(
	ORG2_ID			VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, REGION_TYPE	VARCHAR(20)
	, WO_No			VARCHAR(20)
	, STATUS		VARCHAR(20)
	, PERIOD		INT
	, SERVICE_DATE	DATETIME
	, WOL_No		VARCHAR(20)
	, DESCRIPTION	VARCHAR(200)
	, UNIT_days		DEC(10,2)
	, OHS_days		DEC(10,2)
	, Base_Charge	DEC(10,2)
)

INSERT INTO @TBL_EXAM_PROD
	SELECT	ORG2_ID
			, ORG9_ID
			, REGION_TYPE
			, WO_No
			, STATUS
			, PERIOD
			, SERVICE_DATE
			, WOL_No
			, Description
			, UNIT_days
			, OHS_days
			, Base_Charge
	FROM
	(
		SELECT	E.ORG2_ID
				, E.ORG9_ID
				, E.STATUS
				, E.REGION_TYPE
				, E.WO_No
				, E.SERVICE_TYPE
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(E.SERVICE_DATE) AS PERIOD
				, E.SERVICE_DATE
				, E.WOL_No
				, E.Description
				, E.UNIT_days AS UNIT_days
				, E.OHS_days * E.UNIT_days AS OHS_days
				, E.Base_Charge AS Base_Charge
		FROM
		(
			SELECT	DISTINCT WOH.No_ AS WO_No
					, WOH.Status
					, C.[Company No_] AS ORG2_ID
					, WOH.[Customer No_] AS ORG9_ID
					, REG.type AS REGION_TYPE
					, WOH.service_type AS SERVICE_TYPE
					, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS SERVICE_DATE
					, WOL.No_ AS WOL_No
					, WOL.Description
					, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0) AS UNIT_days
					, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_), 0) AS OHS_days
					, Base_Charge
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND WOL.[Type] = 'CHARGE'
																				AND WOL.No_ LIKE '%Day%'
																				AND WOL.[Billing Option] = 'BILLABLE'
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(CASE WHEN [Type] = 'CHARGE' THEN [Amount] ELSE 0 END) AS Base_Charge
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
						WHERE No_ <> 'TECH FEE'
						GROUP BY [Work Order No_]
					) W ON W.WO_No = WOL.[Work Order No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		) E
	--	WHERE E.OHS_days * E.UNIT_days > E.UNIT_days

		UNION ALL
		SELECT	E.ORG2_ID
				, E.ORG9_ID
				, E.STATUS
				, E.REGION_TYPE
				, E.WO_No
				, E.SERVICE_TYPE
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(E.SERVICE_DATE) AS PERIOD
				, E.SERVICE_DATE
				, E.WOL_No
				, E.Description
				, E.UNIT_days AS UNIT_days
				, E.OHS_days * E.UNIT_days AS OHS_days
				, E.Base_Charge AS Base_Charge
		FROM
		(
			SELECT	DISTINCT WOH.No_ AS WO_No
					, WOH.Status
					, C.[Company No_] AS ORG2_ID
					, WOH.[Customer No_] AS ORG9_ID
					, REG.type AS REGION_TYPE
					, WOH.service_type  AS SERVICE_TYPE
					, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS SERVICE_DATE
					, WOL.No_ AS WOL_No
					, WOL.Description
					, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0) AS UNIT_days
					, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_), 0) AS OHS_days
					, Base_Charge
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND WOL.[Type] = 'CHARGE'
																				AND WOL.No_ = 'TECH FEE'
																				AND WOL.[Billing Option] = 'BILLABLE'
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(CASE WHEN [Type] = 'CHARGE' THEN [Amount] ELSE 0 END) AS Base_Charge
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
						WHERE No_ = 'TECH FEE'
						GROUP BY [Work Order No_]
					) W ON W.WO_No = WOL.[Work Order No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		) E
	) T
		WHERE (ORG2_ID = @PAM_CLIENTID OR @PAM_CLIENTID IS NULL)
			AND (ORG9_ID = @PAM_FACILITYID OR @PAM_FACILITYID IS NULL)
			AND SERVICE_DATE BETWEEN @PAM_START AND @PAM_STOP
			AND SERVICE_TYPE = 'AUDIO'
			AND STATUS NOT IN ('OPEN', 'LOST', 'CANCELLED')

SELECT	ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, REGION_TYPE
		, WO_No
		, STATUS
		, PERIOD
		, SERVICE_DATE
		, WOL_No
		, Description
		, UNIT_days
		, OHS_days
		, Base_Charge
FROM @TBL_EXAM_PROD T
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
WHERE ((T.OHS_days > T.UNIT_days AND WO_No <> 'TECH FEE')
	OR WO_No = 'TECH FEE')


