SELECT	YR
		, MON
		, Service_Type
		, COUNT(DISTINCT WO_NO) AS WO_CT
		, SUM(TEST_CT) AS TEST_CT
FROM
(
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'BLOODSAMPLE' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.BLOODSAMPLE X
			INNER JOIN dbo.BATCH B 
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'CLEARANCE' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.EXM_Clearance X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
			AND B.Source_Type <> 'ONLINE'
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.VISIT_DATE) AS YR
				, MONTH(X.VISIT_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'CVISIT' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.CVISIT X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.VISIT_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.VISIT_DATE)
				, MONTH(X.VISIT_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'ECG' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.ECG X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'ILOX' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.ILOX X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.APPLY_DATE) AS YR
				, MONTH(X.APPLY_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'QUESTIONNAIRE' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.QUESTIONNAIRE X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.APPLY_DATE) BETWEEN 2022 and 2033
			AND B.Source_Type <> 'ONLINE'
		GROUP BY YEAR(X.APPLY_DATE)
				, MONTH(X.APPLY_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.START_DATE) AS YR
				, MONTH(X.START_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'RESPFIT' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.RESPFIT X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.START_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.START_DATE)
				, MONTH(X.START_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'SPIROMETRY' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.SPIROMETRY X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'URINESAMPLE' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.URINESAMPLE X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'VISION' AS Test_Category
				, B.WO_NO
				, COUNT(X.EMPLOYEE_ID) TEST_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.VISION X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YEAR(X.TEST_DATE) AS YR
				, MONTH(X.TEST_DATE) AS MON
				, WOH.service_type AS Service_Type
				, 'XRAY' AS Test_Category
				, B.WO_NO
				, COUNT(DISTINCT WO_NO) AS WO_CT
				--, SUM(CASE WHEN B.Source_Type IN ('CLIENT','3RD_PARTY','CLINIC') AND B.Historical <> 1 THEN 1 ELSE 0 END) AS CLIENT
				--, SUM(CASE WHEN B.Historical = 1			THEN 1 ELSE 0 END) AS HISTORICAL
		FROM dbo.XRAY X
			INNER JOIN dbo.BATCH B 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
				ON B.BATCH_ID = X.BATCH_ID
		WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		GROUP BY YEAR(X.TEST_DATE)
				, MONTH(X.TEST_DATE)
				, WOH.service_type
				, B.WO_NO

		UNION ALL
		SELECT	YR
				, MON
				, Service_Type
				, Test_Category
				, WO_NO
				, COUNT(EMPLOYEE_ID) TEST_CT
		FROM
		(
			SELECT	YEAR(X.TEST_DATE)	AS YR
					, MONTH(X.TEST_DATE) AS MON
					, CASE WHEN (CHARINDEX('DCP02090', ID.CreatedByHostName) > 0 OR CHARINDEX('[LJ]', P.Tech) > 0)
							OR  (CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 AND CHARINDEX('SALUX', COALESCE(X.T0, '')) = 0)
							OR	(X.TEST_DATE > '9/1/2022' AND CHARINDEX('SALUX', X.T0) > 0) THEN 'KEYED' ELSE WOH.service_type END AS Service_Type
					, 'HEARING' AS Test_Category
					, B.WO_NO
					, X.EMPLOYEE_ID
			FROM dbo.HEARING X
				INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = X.EMPLOYEE_ID
												AND ID.Record_Date = X.TEST_DATE
												AND ID.Record_Time = X.TEST_TIME
				INNER JOIN dbo.BATCH B
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH on woh.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																		AND WOH.service_type = 'AUDIO'
					LEFT OUTER JOIN dbo.EXM_FDI_Import P ON P.WorkOrder = B.WO_No
													AND P.BatchId = B.BATCH_ID
				ON B.BATCH_ID = X.BATCH_ID
			WHERE YEAR(X.TEST_DATE) BETWEEN 2022 and 2033
		) T
		GROUP BY T.YR
				, T.MON
				, T.Service_Type
				, T.Test_Category
				, T.WO_NO
) Z
GROUP BY YR
		, MON
		, Service_Type