DECLARE @PARM_YR	INT
SET @PARM_YR	= 5

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = DATEADD(MONTH, 3, DATEADD(YEAR, -@PARM_YR, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)))
SET @PARM_STOP	= DATEADD(D, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))

DECLARE @TBL_TEMP TABLE
(
	ID					INT
	, YR				INT	
	, MTH_NO			INT
	, MTH_NAME			VARCHAR(5)
	, FORECAST			INT
	, CATEGORY_SORT		INT
	, CATEGORY			VARCHAR(25)
	, SOURCE_TYPE_SORT	INT
	, SOURCE_TYPE		VARCHAR(25)
	, BATCH_CT			INT
	, TEST_CT1			DEC(38, 10)
	, TEST_CT2			DEC(38, 10)
	, TEST_CT3			DEC(38, 10)
	, LINE_COLOR		VARCHAR(20)
)

INSERT INTO @TBL_TEMP
	SELECT	ID
			, YR
			, MTH_NO
			, MTH_NAME
			, FORECAST
			, CATEGORY_SORT
			, CATEGORY
			, SOURCE_TYPE_SORT
			, SOURCE_TYPE
			, BATCH_CT
			, TEST_CT1
			, TEST_CT2
			, TEST_CT3
			, LINE_COLOR
	FROM
	(
		SELECT	0 AS ID
				, YEAR(H.TEST_DATE)							AS YR
				, MONTH(H.TEST_DATE)						AS MTH_NO
				, LEFT(DATENAME(MONTH, H.TEST_DATE), 3)		AS MTH_NAME
				, 0											AS FORECAST
				, 1											AS CATEGORY_SORT
				, 'Non-Historical'							AS CATEGORY
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 3
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 2
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 3
						WHEN B.Source_Type IN ('UNIT') THEN 1
						ELSE 0 END							AS SOURCE_TYPE_SORT
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 'Other'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 'XM Capture'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 'Other'
						WHEN B.Source_Type IN ('UNIT') THEN 'Unit' 
						ELSE B.Source_Type END				AS SOURCE_TYPE
				, COUNT(DISTINCT B.BATCH_ID)				AS BATCH_CT
				, COUNT(H.EMPLOYEE_ID)						AS TEST_CT1
				, NULL										AS TEST_CT2
				, NULL										AS TEST_CT3
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 'Orange'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 'Blue'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 'Orange' 
						WHEN B.Source_Type IN ('UNIT') THEN 'Green' END AS LINE_COLOR
		FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND B.Historical = 0
		GROUP BY YEAR(H.TEST_DATE)
				, MONTH(H.TEST_DATE)
				, LEFT(DATENAME(MONTH, H.TEST_DATE), 3)
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 3
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 2
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 3
						WHEN B.Source_Type IN ('UNIT') THEN 1
						ELSE 0 END
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 'Other'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 'XM Capture'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 'Other'
						WHEN B.Source_Type IN ('UNIT') THEN 'Unit' 
						ELSE B.Source_Type END
				, CASE	WHEN B.Source_Type IN ('3RD_PARTY', 'CLINIC', 'OTHER', 'EXAMINETICS') OR B.Source_Type IS NULL THEN 'Orange'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND CHARINDEX('XMPORTAL', B.Source_Detail) > 0 THEN 'Blue'
						WHEN B.Source_Type IN ('CLIENT', 'CLNT', 'ONLINE') AND (CHARINDEX('XMPORTAL', B.Source_Detail) = 0 OR B.Source_Detail IS NULL) THEN 'Orange'
						WHEN B.Source_Type IN ('UNIT') THEN 'Green' END

		UNION ALL
		SELECT	0 AS ID
				, YEAR(B.Start)									AS YR
				, MONTH(B.Start)								AS MTH_NO
				, LEFT(DATENAME(MONTH, B.Start), 3)				AS MTH_NAME
				, 0												AS FORECAST
				, 2												AS CATEGORY_SORT
				, 'Historical'									AS CATEGORY
				, 4												AS SOURCE_TYPE_SORT
				, 'Total'										AS SOURCE_TYPE
				, COUNT(DISTINCT B.BATCH_ID)					AS BATCH_CT
				, NULL											AS TEST_CT1
				, SUM(COALESCE(B.Hearing_Tests_Imported, 0.0))	AS TEST_CT2
				, SUM(COALESCE(B.Hearing_Tests_Keyed, 0.0))		AS TEST_CT3
				, 'Green' AS LINE_COLOR
		FROM dbo.BATCH B
		WHERE B.Start BETWEEN @PARM_START AND @PARM_STOP
			AND B.Historical = 1
		GROUP BY YEAR(B.Start)
				, MONTH(B.Start)
				, LEFT(DATENAME(MONTH, B.Start), 3)
	) X

INSERT INTO @TBL_TEMP
	SELECT	ROW_NUMBER() OVER (ORDER BY YR, MTH_NO) AS ROWNO
			, YR
			, MTH_NO
			, MTH_NAME
			, FORECAST
			, CATEGORY_SORT
			, CATEGORY
			, SOURCE_TYPE_SORT
			, SOURCE_TYPE
			, BATCH_CT
			, TEST_CT1
			, TEST_CT2
			, TEST_CT3
			, LINE_COLOR
	FROM
	(
		SELECT	YR
				, MTH_NO
				, MTH_NAME
				, FORECAST
				, CATEGORY_SORT
				, CATEGORY
				, 4				AS SOURCE_TYPE_SORT
				, 'Total'		AS SOURCE_TYPE
				, SUM(BATCH_CT)	AS BATCH_CT
				, SUM(TEST_CT1)	AS TEST_CT1
				, NULL			AS TEST_CT2
				, NULL			AS TEST_CT3
				, 'Red'			AS LINE_COLOR
		FROM @TBL_TEMP
		WHERE CATEGORY_SORT = 1
		GROUP BY YR
				, MTH_NO
				, MTH_NAME
				, FORECAST
				, CATEGORY_SORT
				, CATEGORY

	-- INSERT Forecasted Date for the next 90 days
		UNION ALL
		SELECT	YEAR(S.Service_Date)							AS YR
				, MONTH(S.Service_Date)							AS MTH_NO
				, LEFT(DATENAME(MONTH, S.Service_Date), 3)		AS MTH_NAME
				, 1												AS FORECAST
				, 1												AS CATEGORY_SORT
				, 'Non-Historical'								AS CATEGORY
				, 4												AS SOURCE_TYPE_SORT
				, 'Total'										AS SOURCE_TYPE
				, COUNT(WOH.No_)								AS BATCH_CT
				, SUM(No_Scheduled) 							AS TEST_CT1
				, NULL											AS TEST_CT2
				, NULL											AS TEST_CT3
				, 'Red'											AS LINE_COLOR
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	WO_No
							, SUM(No_Scheduled) AS No_Scheduled
					FROM
					(
						SELECT	W.[Work Order No_]	AS WO_No
								, W.[No_ Scheduled]	AS No_Scheduled
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE W.[No_ Scheduled] > 0
							AND TYPE IN ('PANEL')
							AND T.dp_table = 'HEARING'

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, W.[No_ Scheduled]	AS No_Scheduled
						FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0
							AND TYPE IN ('TEST')
							AND T.dp_table = 'HEARING'
					) A
					GROUP BY WO_No
				) WOL ON WOL.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN DATEADD(d, 1, @PARM_STOP) AND DATEADD(MONTH, 3, @PARM_STOP)
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type = 'AUDIO'
		GROUP BY YEAR(S.Service_Date)						
				 , MONTH(S.Service_Date)						
				 , LEFT(DATENAME(MONTH, S.Service_Date), 3)	
	) X

INSERT INTO @TBL_TEMP
	SELECT	T.ID					
			, T.YR				
			, T.MTH_NO			
			, T.MTH_NAME
			, T.FORECAST	
			, T.CATEGORY_SORT		
			, T.CATEGORY			
			, 5 AS SOURCE_TYPE_SORT	
			, 'Trend' AS SOURCE_TYPE		
			, NULL AS BATCH_CT			
			, (C.SLOPE * T.ID) + C.INTERCEPT AS TEST_CT1			
			, NULL	AS TEST_CT2
			, NULL	AS TEST_CT3
			, 'Black'			AS LINE_COLOR
	FROM @TBL_TEMP T
		CROSS JOIN
			(
				SELECT	SLOPE
						, (SumY - (SLOPE * SumX)) / SampleSize	AS INTERCEPT
				FROM
				(
					SELECT (SampleSize * SumXY - SumX * SumY) / (SampleSize * SumXX - POWER(SumX,2)) AS SLOPE
							, SampleSize
							, SumX
							, SumY
					FROM
					(
						SELECT	COUNT(*)				AS SampleSize
								, SUM(ROWNO)			AS SumX
								, SUM(TEST_CT1)			AS SumY
								, SUM(ROWNO * ROWNO)	AS SumXX
								, SUM(TEST_CT1 * TEST_CT1)	AS SumYY
								, SUM(ROWNO * TEST_CT1)		AS SumXY
						FROM
						(
							SELECT	ROW_NUMBER() OVER (ORDER BY YR, MTH_NO) AS ROWNO
									, YR
									, MTH_NO
									, TEST_CT1
							FROM @TBL_TEMP
							WHERE CATEGORY_SORT = 1
								AND SOURCE_TYPE_SORT = 4
						) X
					) S
				) I
			) C

	WHERE T.CATEGORY_SORT = 1
		AND T.SOURCE_TYPE_SORT = 4

SELECT *
FROM @TBL_TEMP
ORDER BY YR	DESC
		, MTH_NO DESC
		, CATEGORY_SORT
		, SOURCE_TYPE_SORT
