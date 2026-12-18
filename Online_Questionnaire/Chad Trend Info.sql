DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '1/1/2014'
SET @PARM_STOP	= '12/31/2016'

DECLARE @PARM_PREVIOUS_YEAR DATETIME

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	service_year		INT
	, service_period	INT
	, QUEST_CT			INT
	, CLIENTS_CT		INT
)

INSERT INTO #TBL_FINAL
	SELECT	 service_year
			, service_period
			--, Questionnaire_ID
			, COUNT(EMPLOYEE_ID) 		AS QUEST_CT
			, COUNT(DISTINCT ORG2_ID)	AS CLIENTS_CT
	FROM
	(
		SELECT	CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 'Scanned'
					WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_010', 'RESPCLR_011') THEN 'Online' END AS CATEGORY
				, Questionnaire_ID
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(APPLY_DATE)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(APPLY_DATE)		AS service_period
				, EMPLOYEE_ID
				, ORG2_ID
		FROM dbo.QUESTIONNAIRE
		WHERE APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ORG2_ID NOT IN ('100000','100001','100754','111307')
			AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004', 'RESPCLR_010', 'RESPCLR_011', 'RESPCLR_012')
	) T
	where CATEGORY = 'Scanned'
	GROUP BY service_year
			, service_period
			--, Questionnaire_ID
	order by service_year
			, service_period
			--, Questionnaire_ID

SELECT	service_year
		, service_period
		, sum(QUEST_CT)		as 	QUEST_CT
		, sum(CLIENTS_CT)	as CLIENTS_CT

FROM #TBL_FINAL
group by service_year
		, service_period
ORDER BY service_year
		, service_period



SELECT	service_year	
		, sum(QUEST_CT)		as 	QUEST_CT
		, sum(CLIENTS_CT)	as CLIENTS_CT

FROM #TBL_FINAL
group by service_year
ORDER BY service_year


	SELECT	 Client
			, service_year
			, COUNT(EMPLOYEE_ID) 		AS QUEST_CT
	FROM
	(
		SELECT	O.ORG_NAME AS Client
				, CASE WHEN Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004', 'RESPCLR_012') THEN 'Scanned'
					WHEN Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009', 'RESPCLR_010', 'RESPCLR_011') THEN 'Online' END AS CATEGORY
				, Questionnaire_ID
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(APPLY_DATE)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(APPLY_DATE)		AS service_period
				, EMPLOYEE_ID
				
		FROM dbo.QUESTIONNAIRE Q
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = Q.ORG2_ID
		WHERE APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ORG2_ID NOT IN ('100000','100001','100754','111307')
			AND Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004', 'RESPCLR_010', 'RESPCLR_011', 'RESPCLR_012')
	) T
	where CATEGORY = 'Scanned'
	GROUP BY Client
			, service_year
	order by service_year
			, COUNT(EMPLOYEE_ID) desc
