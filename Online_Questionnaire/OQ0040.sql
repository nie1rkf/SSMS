DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_CLIENTID	= '110390'
SET @PARM_START		= '12/28/2014'
SET @PARM_STOP		= '12/26/2015'

DECLARE @PARM_PREVIOUS_YEAR DATETIME

SET @PARM_PREVIOUS_YEAR = (	SELECT	period_stop
							FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
							WHERE period_name = 'Period 12 ' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) - 1))

DECLARE @Existing_Clients TABLE
(
	ORG2_ID	VARCHAR(12)
)

DECLARE @TBL_TEMP TABLE
(
	ORG2_ID				VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, CATEGORY			VARCHAR(20)
	, PERIOD			INT
	, YR				INT
	, Source_Type		VARCHAR(20)
	, QUESTIONNAIRE_CT	INT
	, NEW_EXISTING		INT
)

DECLARE @TBL_FINAL TABLE
(
	ORG2_ID				VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, CATEGORY			VARCHAR(20)
	, PERIOD			INT
	, YR				INT
	, Source_Type		VARCHAR(20)
	, QUESTIONNAIRE_CT	INT
	, NEW_EXISTING		INT
)

-- Did Client have RespFit Clearances the previous year
INSERT INTO @Existing_Clients
	SELECT	DISTINCT Q.ORG2_ID
	FROM dbo.QUESTIONNAIRE Q
		INNER JOIN dbo.EXM_Options EO ON EO.option_id = Q.QUESTIONNAIRE_ID
									AND EO.option_type = 'CLEAR_QUESTIONNAIRE'
	WHERE APPLY_DATE <= @PARM_PREVIOUS_YEAR
		AND ORG2_ID NOT IN ('100000','100001','100754','111307')
		AND (ORG2_ID = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)

--SELECT * FROM @Existing_Clients

--NEW Counts of Questionnaire by Type
INSERT INTO @TBL_TEMP
	SELECT	Q.ORG2_ID
			, O.ORG_NAME AS ORG2_NAME
			, CASE EO.use_owner
					WHEN 0 THEN 'Scanned'
					WHEN 1 THEN 'Online' END AS CATEGORY
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Q.APPLY_DATE) AS PERIOD
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(Q.APPLY_DATE) AS YR
			, B.Source_Type
			, COUNT(Q.EMPLOYEE_ID) AS QUESTIONNAIRE_CT
			, 0 AS NEW_EXISTING -- 0 = NEW, 1 = EXISTING
	FROM dbo.QUESTIONNAIRE Q
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = Q.ORG2_ID
		INNER JOIN dbo.EXM_Options EO ON EO.option_id = Q.QUESTIONNAIRE_ID
									AND EO.option_type = 'CLEAR_QUESTIONNAIRE'
	WHERE Q.APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND Q.ORG2_ID NOT IN ('100000','100001','100754','111307')
		AND (ORG2_ID = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
	GROUP BY Q.ORG2_ID
			, O.ORG_NAME
			, EO.use_owner
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Q.APPLY_DATE)
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(Q.APPLY_DATE)
			, B.Source_Type

--SELECT * FROM @TBL_TEMP

UPDATE T
SET NEW_EXISTING = 1
FROM @TBL_TEMP T
	INNER JOIN @Existing_Clients E ON E.ORG2_ID = T.ORG2_ID

--SELECT * FROM @TBL_TEMP

-- Append any Categories showing 0 Questionnaires that are not included in the above query within the date range
INSERT INTO @TBL_TEMP
	SELECT	F.ORG2_ID
			, F.ORG2_NAME			
			, F.CATEGORY
			, F.PERIOD
			, F.YR
			, F.Source_Type
			, F.QUESTIONNAIRE_CT	
			, F.NEW_EXISTING
	FROM
	(
		SELECT	T.ORG2_ID
				, T.ORG2_NAME			
				, 'Scanned' AS CATEGORY
				, T.PERIOD
				, T.YR
				, T.Source_Type
				, 0 AS QUESTIONNAIRE_CT	
				, T.NEW_EXISTING
		FROM @TBL_TEMP T
			LEFT OUTER JOIN
				( 
					SELECT	DISTINCT ORG2_ID
							, CATEGORY
							, PERIOD
							, YR
							, Source_Type
					FROM @TBL_TEMP
					WHERE CATEGORY = 'Scanned'
				) T1 ON T1.ORG2_ID = T.ORG2_ID
					AND T1.CATEGORY = T.CATEGORY
					AND T1.PERIOD = T.PERIOD
					AND T1.YR = T.YR
					AND T1.Source_Type = T.Source_Type
		WHERE T1.CATEGORY IS NULL

		UNION ALL
		SELECT	T.ORG2_ID
				, T.ORG2_NAME			
				, 'Online' AS CATEGORY
				, T.PERIOD
				, T.YR
				, T.Source_Type
				, 0 AS QUESTIONNAIRE_CT	
				, T.NEW_EXISTING
		FROM @TBL_TEMP T
			LEFT OUTER JOIN
				( 
					SELECT	DISTINCT ORG2_ID
							, CATEGORY
							, PERIOD
							, YR
							, Source_Type
					FROM @TBL_TEMP
					WHERE CATEGORY = 'Online'
				) T1 ON T1.ORG2_ID = T.ORG2_ID
					AND T1.CATEGORY = T.CATEGORY
					AND T1.PERIOD = T.PERIOD
					AND T1.YR = T.YR
					AND T1.Source_Type = T.Source_Type
		WHERE T1.CATEGORY IS NULL
	) F

--select * from @TBL_TEMP --where PERIOD = 1 order by ORG2_ID, QUESTIONNAIRE_CT

-- Create table for all Periods within the date range selected
INSERT INTO @TBL_FINAL
	SELECT	DISTINCT T.ORG2_ID
			, T.ORG2_NAME
			, T.CATEGORY			
			, C.Period_No AS C_PERIOD
			, T.YR
			, T.Source_Type
			, 0 AS QUESTIONNAIRE_CT	
			, T.NEW_EXISTING
	FROM @TBL_TEMP T
		CROSS JOIN
			(
				SELECT	Period_No
				FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
				WHERE period_start >= @PARM_START AND period_stop <= @PARM_STOP
			) C 

-- Update Questionnaire numbers from @TBL_FINAL table
UPDATE T
SET T.QUESTIONNAIRE_CT = A.QUESTIONNAIRE_CT
FROM @TBL_FINAL T
	INNER JOIN @TBL_TEMP A ON A.ORG2_ID = T.ORG2_ID
						AND A.CATEGORY = T.CATEGORY
						AND A.PERIOD = T.PERIOD
						AND A.YR = T.YR
						AND A.Source_Type = T.Source_Type

-- select * from @TBL_FINAL where PERIOD = 1 order by ORG2_ID, QUESTIONNAIRE_CT


INSERT INTO @TBL_FINAL
	SELECT	ORG2_ID				
			, ORG2_NAME			
			, CATEGORY			
			, 13 AS PERIOD
			, YR
			, Source_Type
			, SUM(QUESTIONNAIRE_CT) AS QUESTIONNAIRE_CT
			, NEW_EXISTING		
	FROM @TBL_FINAL
	GROUP BY ORG2_ID				
			, ORG2_NAME			
			, CATEGORY			
			, YR
			, Source_Type
			, NEW_EXISTING

SELECT * FROM @TBL_FINAL ORDER BY ORG2_ID

