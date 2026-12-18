
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP   DATETIME

SET @PARM_START	= '6/29/2014'
SET @PARM_STOP	= '7/26/2014'


DECLARE @TBL_EXAM_PROD TABLE
(
	service_year		INT
	, service_period	INT
	, New_Existing		INT
	, Company_No		VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, WO_DESCRIPTION	VARCHAR(200)
	, RPR_revenue		DEC(38,2)
)

DECLARE @TBL_QUEST TABLE
(
	CATEGORY_Sort		INT			-- 1 = Online, 2 = Scanned, 3 = Other, 4 = Unavailable
	, CATEGORY			VARCHAR(20)
	, Questionnaire_ID	VARCHAR(100)
	, WO_No				VARCHAR(12)
	, Questionnaire_CT	INT		
)

DECLARE @TBL_FINAL TABLE
(
	service_year		INT
	, service_period	INT
	, New_Existing		INT
	, Company_No		VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, WOH_WO_No			VARCHAR(20)
	, Q_WO_No			VARCHAR(12)
	, WO_DESCRIPTION	VARCHAR(200)
	, CATEGORY_Sort		INT
	, CATEGORY			VARCHAR(20)
	, Questionnaire_ID	VARCHAR(100)
	, Questionnaire_CT	INT		
	, RPR_revenue		DEC(38,2)
)

DECLARE @Existing_Clients TABLE
(
	ORG2_ID	VARCHAR(12)
)

DECLARE @PARM_PREVIOUS_YEAR DATETIME

SET @PARM_PREVIOUS_YEAR = (	SELECT	period_stop
							FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
							WHERE period_name = 'Period 12 ' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) - 2))

INSERT INTO @Existing_Clients
	SELECT	DISTINCT ORG2_ID
	FROM dbo.QUESTIONNAIRE 
	WHERE APPLY_DATE <= @PARM_PREVIOUS_YEAR
		AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004')
		AND ORG2_ID NOT IN ('100000','100001','100754','111307')

--select * from @Existing_Clients

INSERT INTO @TBL_EXAM_PROD
	SELECT	service_year
			, service_period
			, 0 AS New_Existing
			, Company_No
			, Customer_No
			, WO_No
			, MAX(WO_DESCRIPTION) AS WO_DESCRIPTION
			, SUM(RPR_revenue) AS RPR_revenue
	FROM
	(
		SELECT	service_year
				, service_period
				, Company_No
				, Customer_No
				, WO_No
				, WO_DESCRIPTION
				, RPR_revenue
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(COALESCE([Service End Date], [Service Start Date])) as service_year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(COALESCE([Service End Date], [Service Start Date])) AS service_period
					, COALESCE([Service End Date], [Service Start Date]) AS service_date
					, C.[Company No_] AS Company_No
					, WOH.[Customer No_] AS Customer_No
					, WOH.No_ AS WO_No
					, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
						WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
						WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
						WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
						WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
						WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0)  /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
					,WOL.DESCRIPTION AS WO_DESCRIPTION
					--, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR') AS RPR_revenue
					, WOL.RPR_revenue AS RPR_revenue
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, DESCRIPTION
								, COALESCE(SUM(Amount),0) AS RPR_revenue
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
						WHERE [Invoice No_] <> ''
							AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
							  OR ([Type] = 'TEST'  AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
						GROUP BY [Work Order No_]
								, DESCRIPTION
					) WOL ON WOL.WO_No = WOH.No_
			WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
		) AS WOClear
		WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
			AND  WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')

		UNION ALL
		SELECT	service_year
				, service_period
				, Company_No
				, Customer_No
				, WO_No
				, WO_DESCRIPTION
				, RPR_revenue
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(COALESCE([Service End Date], [Service Start Date])) as service_year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(COALESCE([Service End Date], [Service Start Date])) AS service_period
					, COALESCE([Service End Date], [Service Start Date]) AS service_date
					, C.[Company No_] AS Company_No
					, WOH.[Customer No_] AS Customer_No
					, WOH.No_ AS WO_No
					, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
						WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
						WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
						WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
						WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
						WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0)  /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
					,WOL.DESCRIPTION AS WO_DESCRIPTION
					--, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR') AS RPR_revenue
					, WOL.RPR_revenue AS RPR_revenue
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, DESCRIPTION
								, COALESCE(SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price), 0) AS RPR_revenue
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] AS WOL
						WHERE [Billing Option] IN ('BILLABLE')
							AND [Invoice No_] = ''
							AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
							  OR ([Type] = 'TEST'  AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
						GROUP BY [Work Order No_]
								, DESCRIPTION
					) WOL ON WOL.WO_No = WOH.No_
			WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
		) AS WOClear
		WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
			AND  WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
	) T
	GROUP BY service_year
			, service_period
			, Company_No
			, Customer_No
			, WO_No
	HAVING SUM(RPR_revenue) > 0


UPDATE T
SET NEW_EXISTING = 1
FROM @TBL_EXAM_PROD T
	INNER JOIN @Existing_Clients E ON E.ORG2_ID = T.Company_No

--SELECT * FROM @TBL_EXAM_PROD

INSERT INTO @TBL_QUEST
	SELECT	CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 2
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 1 END AS CATEGORY_Sort
			, CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 'Scanned'
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 'Online' END AS CATEGORY
			, Q.Questionnaire_ID
			, B.WO_No 
			, COUNT(Q.EMPLOYEE_ID) AS Questionnaire_CT 
	FROM dbo.QUESTIONNAIRE Q
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
		INNER JOIN @TBL_EXAM_PROD E ON E.WO_No = B.WO_No
	WHERE Q.ORG2_ID NOT IN ('100000','100001','100754','111307')
		AND Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004')
	GROUP BY CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 'Scanned'
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 'Online' END
			, Q.Questionnaire_ID
			, B.WO_No
			, E.WO_No 

--SELECT * FROM @TBL_QUEST

INSERT INTO @TBL_FINAL
	SELECT	E.service_year	
			, E.service_period
			, E.New_Existing
			, E.Company_No
			, E.Customer_No	
			, E.WO_No				AS WOH_WO_No	
			, Q.WO_No				AS Q_WO_No	
			, E.WO_DESCRIPTION
			, CATEGORY_Sort
			, Q.CATEGORY			
			, Q.Questionnaire_ID	
			, Q.Questionnaire_CT
			, E.RPR_revenue	
	FROM @TBL_EXAM_PROD E
		LEFT OUTER JOIN @TBL_QUEST Q ON Q.WO_No = E.WO_No

UPDATE T
SET	T.CATEGORY_Sort = A.CATEGORY_Sort
	, T.CATEGORY = A.CATEGORY
	, T.Q_WO_No = A.Q_WO_No
	, T.Questionnaire_ID = A.Questionnaire_ID
	, T.Questionnaire_CT = A.Questionnaire_CT
FROM @TBL_FINAL T
	INNER JOIN
	(
		SELECT	3 AS CATEGORY_Sort
				, 'Other' AS CATEGORY
				, Q.Questionnaire_ID
				, B.WO_No AS Q_WO_No
				, COUNT(Q.EMPLOYEE_ID) AS Questionnaire_CT 
		FROM dbo.QUESTIONNAIRE Q
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
		GROUP BY Q.Questionnaire_ID
				, B.WO_No
	) A ON A.Q_WO_No = T.WOH_WO_No
WHERE T.Q_WO_No IS NULL

UPDATE T
SET	T.CATEGORY_Sort = A.CATEGORY_Sort
	, T.CATEGORY = A.CATEGORY
	, T.Q_WO_No = A.Q_WO_No
	, T.Questionnaire_ID = A.Questionnaire_ID
	, T.Questionnaire_CT = A.Questionnaire_CT
FROM @TBL_FINAL T
	INNER JOIN
	(
		SELECT	3 AS CATEGORY_Sort
				, 'Other' AS CATEGORY
				, B.Source_Detail AS Questionnaire_ID
				, B.WO_No AS Q_WO_No
				, B.MMP_Total_Participants AS Questionnaire_CT 
		FROM dbo.BATCH B
	) A ON A.Q_WO_No = T.WOH_WO_No
WHERE T.Q_WO_No IS NULL


UPDATE @TBL_FINAL
SET	CATEGORY_Sort = 4
	, CATEGORY = 'Unavailable'
	, Q_WO_No = '999999'
	, Questionnaire_ID = 'Unavailable'
	, Questionnaire_CT = 0
WHERE Q_WO_No IS NULL


SELECT	T.service_year		
		, T.service_period
		, T.New_Existing
		, T.Company_No AS ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, T.Customer_No	AS ORG9_ID	
		, O9.ORG_NAME AS ORG9_NAME
		, T.WOH_WO_No			
		, T.Q_WO_No			
		, T.WO_DESCRIPTION
		, T.CATEGORY_Sort
		, T.CATEGORY			
		, T.Questionnaire_ID	
		, T.Questionnaire_CT	
		, T.RPR_revenue		
FROM @TBL_FINAL T
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.Company_No
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.Customer_No		
ORDER BY O2.ORG_NAME
		, O9.ORG_NAME, T.CATEGORY