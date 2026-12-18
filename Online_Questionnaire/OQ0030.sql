DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '1/1/2017'
SET @PARM_STOP	= '12/31/2017'

DECLARE @PARM_PREVIOUS_YEAR DATETIME

SET @PARM_PREVIOUS_YEAR = (	SELECT	period_stop
							FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
							WHERE period_name = 'Period 12 ' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) - 1))

DECLARE @Existing_Clients TABLE
(
	ORG2_ID	VARCHAR(12)
)

DECLARE @TBL_FINAL TABLE
(
	CLIENT_SORT			INT
	, CLIENT_TYPE		VARCHAR(20)
	, CATEGORY_SORT		INT
	, CATEGORY			VARCHAR(20)
	, PER_YTD			VARCHAR(20)
	, service_year		INT
	, service_period	INT
	, QUEST_CT			INT
	, CLIENTS_CT		INT
	, PCT				DEC(10, 4)
)

--NEW Counts of Questionnaire by Type
INSERT INTO @Existing_Clients
	SELECT DISTINCT ORG2_ID 
	FROM dbo.QUESTIONNAIRE 
	WHERE APPLY_DATE <= @PARM_PREVIOUS_YEAR
		AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004', 'RESPCLR_011')

INSERT INTO @TBL_FINAL
	--  New Clients
	SELECT	1 AS CLIENT_SORT
			, 'New' AS CLIENT_TYPE
			, CATEGORY_SORT
			, CATEGORY
			, 'Period' AS PER_YTD
			, service_year
			, service_period
			, COUNT(EMPLOYEE_ID) 		AS QUEST_CT
			, COUNT(DISTINCT ORG2_ID)	AS CLIENTS_CT
			, 0 AS PCT
	FROM
	(
		SELECT	CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 1
				WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_011') THEN 2 END AS CATEGORY_SORT
				, CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 'Scanned'
					WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_011') THEN 'Online' END AS CATEGORY
				, Questionnaire_ID
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(APPLY_DATE)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(APPLY_DATE)		AS service_period
				, EMPLOYEE_ID
				, ORG2_ID
		FROM dbo.QUESTIONNAIRE
		WHERE APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ORG2_ID NOT IN ('100000','100001','100754','111307')
			AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004', 'RESPCLR_011', 'RESPCLR_012')
			AND ORG2_ID NOT IN (SELECT ORG2_ID FROM @Existing_Clients)
	) T
	GROUP BY CATEGORY_SORT
			, CATEGORY
			, service_year
			, service_period

	--  Existing Clients
	UNION ALL
	SELECT	2 AS CLIENT_SORT
			, 'Existing' AS CLIENT_TYPE
			, CATEGORY_SORT
			, CATEGORY
			, 'Period' AS PER_YTD
			, service_year
			, service_period
			, COUNT(EMPLOYEE_ID) 		AS QUEST_CT
			, COUNT(DISTINCT ORG2_ID)	AS CLIENTS_CT
			, 0 AS PCT
	FROM
	(
		SELECT	CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 1
				WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_011') THEN 2 END AS CATEGORY_SORT
				, CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 'Scanned'
					WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_011') THEN 'Online' END AS CATEGORY
				, Questionnaire_ID
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(APPLY_DATE)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(APPLY_DATE)		AS service_period
				, EMPLOYEE_ID
				, ORG2_ID
		FROM dbo.QUESTIONNAIRE
		WHERE APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ORG2_ID NOT IN ('100000','100001','100754','111307')
			AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004', 'RESPCLR_011', 'RESPCLR_012')
			AND ORG2_ID IN (SELECT ORG2_ID FROM @Existing_Clients)
	) T
	GROUP BY CATEGORY_SORT
			, CATEGORY
			, service_year
			, service_period

--  Append Totals of the Period
INSERT INTO @TBL_FINAL
	SELECT	3 AS CLIENT_SORT
			, 'Totals' AS CLIENT_TYPE
			, CATEGORY_SORT
			, CATEGORY
			, PER_YTD
			, service_year
			, service_period
			, SUM(QUEST_CT) 	AS QUEST_CT
			, SUM(CLIENTS_CT)	AS CLIENTS_CT
			, 0 AS PCT
	FROM @TBL_FINAL
	GROUP BY CATEGORY_SORT
			, CATEGORY
			, PER_YTD
			, service_year
			, service_period

--  Append Totals for YTD
DECLARE @PARM_YTD INT
SET @PARM_YTD = (SELECT MAX(service_period) FROM @TBL_FINAL) + 1

INSERT INTO @TBL_FINAL
	SELECT	CLIENT_SORT		
			, CLIENT_TYPE	
			, CATEGORY_SORT	
			, CATEGORY
			, 'YTD' AS PER_YTD
			, service_year	
			, @PARM_YTD AS service_period
			, SUM(QUEST_CT) AS QUEST_CT
			, SUM(CLIENTS_CT) AS CLIENTS_CT
			, 0 AS PCT			
	FROM @TBL_FINAL
	GROUP BY CLIENT_SORT		
			, CLIENT_TYPE	
			, CATEGORY_SORT	
			, CATEGORY		
			, service_year	

-- Update Scanned Percentage
UPDATE	A
SET A.PCT = (A.QUEST_CT * 1.0) / B.QUEST_CT
FROM @TBL_FINAL A
	inner JOIN 
		(
			SELECT	CLIENT_SORT
					, service_year
					, service_period
					, SUM(QUEST_CT) AS QUEST_CT
			FROM @TBL_FINAL 
			GROUP BY CLIENT_SORT
					, service_year
					, service_period
		) B  ON B.CLIENT_SORT = A.CLIENT_SORT
			AND B.service_year = A.service_year
			AND B.service_period = A.service_period
WHERE A.CATEGORY_SORT = 1

-- Update Online Percentage
UPDATE	A
SET A.PCT = (A.QUEST_CT * 1.0) / B.QUEST_CT
FROM @TBL_FINAL A
	inner JOIN 
		(
			SELECT	CLIENT_SORT
					, service_year
					, service_period
					, SUM(QUEST_CT) AS QUEST_CT
			FROM @TBL_FINAL 
			GROUP BY CLIENT_SORT
					, service_year
					, service_period
		) B  ON B.CLIENT_SORT = A.CLIENT_SORT
			AND B.service_year = A.service_year
			AND B.service_period = A.service_period
WHERE A.CATEGORY_SORT = 2

SELECT *
FROM @TBL_FINAL
ORDER BY CLIENT_SORT
		, service_year
		, service_period
		, CATEGORY_SORT
