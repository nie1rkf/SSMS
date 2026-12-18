IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	OHS_ID			VARCHAR(20)
	, OHS_NAME		VARCHAR(50)
	, TEST_NAME		VARCHAR(250)
	, TEST_NO		VARCHAR(5)
	, TEST_CATEGORY	VARCHAR(250)
	, TEST_TYPE		VARCHAR(250)
	, dp_table		VARCHAR(50)
	, SERVICE_DATE	DATETIME
	, TEST_NUM		INT
)

INSERT INTO #TBL_TEMP
	SELECT	OHS_ID
			, OHS_NAME
			, T1.TEST_NAME
			, T1.TEST_NO
			, CASE WHEN CHARINDEX(':', T1.TEST_NAME) > 1 THEN LEFT(TEST_NAME, CHARINDEX(':', T1.TEST_NAME) - 1) ELSE T1.TEST_NAME END AS TEST_CATEGORY
			, CASE WHEN CHARINDEX(':', T1.TEST_NAME) > 1 THEN SUBSTRING(TEST_NAME, CHARINDEX(':', T1.TEST_NAME) + 2, LEN(T1.TEST_NAME) - CHARINDEX(':', T1.TEST_NAME)) ELSE NULL END AS TEST_TYPE
			, T1.dp_table
			, SERVICE_DATE
			, TEST_NUM
	FROM
	(
		SELECT	DISTINCT RSE.[No_] AS OHS_ID
				--, WOH.No_
				, R.Name AS OHS_NAME
				, RSE.[Type] AS RSE_TYPE
				, WOH.[Service Start Date] AS SERVICE_DATE
				, PL.test_no AS TEST_NO
				, T.name AS TEST_NAME
				, T.dp_table
				, T.service_type AS SERVICE_TYPE
				, COALESCE(NULLIF(WOL.[No_ Serviced], 0), WOL.[No_ Scheduled]) AS TEST_NUM
		FROM	dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.[No_]
				INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOL.[Work Order No_]
				INNER JOIN dbo.Examinetics$Resource R ON R.[No_] = RSE.[No_]
													AND R.placeholder = 0
				INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = WOL.No_
				INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
		WHERE WOL.Type IN ('PANEL')
			AND COALESCE(NULLIF(WOL.[No_ Serviced], 0), WOL.[No_ Scheduled]) > 0

		UNION ALL
		SELECT	DISTINCT RSE.[No_] AS OHS_ID
				, R.Name AS OHS_NAME
				, RSE.[Type] AS RSE_TYPE
				, WOH.[Service Start Date] AS SERVICE_DATE
				, T.test_no AS TEST_NO
				, T.name AS TEST_NAME
				, T.dp_table
				, T.service_type AS SERVICE_TYPE
				, COALESCE(NULLIF(WOL.[No_ Serviced], 0), WOL.[No_ Scheduled]) AS TEST_NUM
		FROM	dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.[No_]
				INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOL.[Work Order No_]
				INNER JOIN dbo.Examinetics$Resource R ON R.[No_] = RSE.[No_]
													AND R.placeholder = 0
				INNER JOIN  dbo.Examinetics$test T ON T.test_no = WOL.No_
		WHERE WOL.Type IN ('TEST')
			AND COALESCE(NULLIF(WOL.[No_ Serviced], 0), WOL.[No_ Scheduled]) > 0
	) T1
	WHERE SERVICE_TYPE IN ('AUDIO', 'MMP', 'XRAY')
		AND SERVICE_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		AND RSE_TYPE = 1
		AND OHS_ID <> ''

SELECT	A.OHS_ID
		, A.OHS_NAME
		, A.TEST_NO
		, LTRIM(RTRIM(COALESCE(NULLIF(
							CASE WHEN A.TEST_TYPE IS NULL THEN
								CASE A.dp_table
									WHEN 'BLOODRESULT'		THEN 'Blood' 
									WHEN 'CVISIT'			THEN 'Vitals' 
									WHEN 'EXM_Clearance'	THEN 'Clearance' 
									WHEN 'HEARING'			THEN 'Audiometry' 
									WHEN 'URINERESULT'		THEN 'Urinalysis'
									WHEN 'VISION'			THEN 'Vision'
									WHEN 'SPIROMETRY'		THEN 'PFT'
									WHEN 'XRAY'				THEN 'X-Ray'
									WHEN 'ILOX'				THEN 'X-Ray'
									END 
									ELSE A.TEST_CATEGORY END
						, 0)
					, A.TEST_CATEGORY))) AS TEST_CATEGORY
		, CASE WHEN A.TEST_TYPE IS NULL THEN A.TEST_CATEGORY ELSE TEST_TYPE END AS TEST_NAME
		, CONVERT(VARCHAR(8), A.SERVICE_DATE, 1) + ' (' + CONVERT(VARCHAR(10), A.TEST_NUM) + ')' AS SERVICE_DATE
FROM #TBL_TEMP A
	INNER JOIN
		(
			SELECT	OHS_ID			
					, TEST_NO		
					, MAX(SERVICE_DATE) AS MAX_SERVICE_DATE
			FROM #TBL_TEMP
			GROUP BY OHS_ID			
					, TEST_NO		
		) B ON B.OHS_ID = A.OHS_ID
			AND B.TEST_NO = A.TEST_NO
			AND B.MAX_SERVICE_DATE = A.SERVICE_DATE
ORDER BY A.OHS_NAME, TEST_CATEGORY, TEST_NAME

