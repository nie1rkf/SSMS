/*
SELECT	X1.SITE
		, SUM(X1.SHIFTS) AS [# SHIFTS]
		, SUM(X1.EMP_CT) AS [# PARTICIPANTS]
		, CONVERT(INT,  ROUND(SUM(X1.EMP_CT) * 1.0 /  SUM(X1.SHIFTS), 1)) AS [Flow Rate Per Shift]
FROM
(
	SELECT	X.SITE
			, X.WO_No
			, X.SHIFTS--) AS [# SHIFTS]
			, H1.EMP_CT
			--, COUNT(DISTINCT H1.EMPLOYEE_ID) AS [# PARTICIPANTS]
			--, CONVERT(INT,  ROUND(COUNT(DISTINCT H1.EMPLOYEE_ID) * 1.0 /  SUM(X.SHIFTS), 1)) AS [Flow Rate Per Shift]
	FROM
	(
		SELECT C.Client_Code AS SITE
				, WOH.No_ as WO_No
				, RSE.SHIFTS
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_] 
			INNER JOIN
				(
					SELECT [Work Order No_] AS WO_No
							, COUNT(No_) AS SHIFTS
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE Type = 1
						AND Purpose = 'SHIFT'
					GROUP BY [Work Order No_]
				) RSE ON RSE.WO_No = WOH.No_
		WHERE C.[Company No_] = '113020'
			AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
			AND woh.[Service Start Date] between '1/1/2024' and '12/31/2024'
			AND C.Client_Code IS NOT NULL
			--and c.Client_Code = 'AGS1'
			--AND WOH.No_ = '727017'
	) X
		INNER JOIN
			(
				SELECT B.WO_No
						, COUNT(DISTINCT H.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.HEARING H
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				GROUP BY B.WO_No
			) H1 ON H1.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS
) X1
	GROUP BY X1.SITE
			--, X.SHIFTS
	ORDER BY X1.SITE
*/

	SELECT  SITE
			, X.[Date] 
			--, CONVERT(TIME, Clean_Screening_Start) AS Screening_Start
			--, CONVERT(TIME, Clean_Screening_Stop)  AS Screening_Stop
			, COUNT(DISTINCT Clean_Start) AS Shifts
			--, H1.TEST_TYPE
			, SUM(CASE WHEN H1.TEST_DATEIME BETWEEN X.Clean_Start AND Clean_Screening_Stop THEN 1 ELSE 0 END) AS TESTS
			, SUM(CASE WHEN H1.TEST_DATEIME BETWEEN X.Clean_Start AND Clean_Screening_Stop THEN 1 ELSE 0 END) / COUNT(DISTINCT Clean_Start) AS TEST_PER_SHIFT
	FROM
	(
		SELECT C.Client_Code AS SITE
				, WOH.No_ as WO_No
				, RSE.Tech_Name
				, RSE.[Date]
				, RSE.Clean_Start
				, RSE.Clean_Screening_Start
				, RSE.Clean_Screening_Stop
				, RSE.Clean_Stop
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_] 
			INNER JOIN
				(
					SELECT [Work Order No_] AS WO_No
							, Description AS Tech_Name
							, [Date]
							, [Date] + MIS_Reports.[dbo].[uf_NAV_TimeClean]([Start Time]) AS Clean_Start
							, CASE WHEN MIS_Reports.[dbo].[uf_NAV_TimeClean]([Stop Time]) <  MIS_Reports.[dbo].[uf_NAV_TimeClean]([Start Time]) 
									THEN DATEADD(DAY, 1, [Date]) + MIS_Reports.[dbo].[uf_NAV_TimeClean]([Stop Time]) 
									ELSE [Date] + MIS_Reports.[dbo].[uf_NAV_TimeClean]([Stop Time])  END AS Clean_Stop

							, [Date] + MIS_Reports.[dbo].[uf_NAV_TimeClean]([screening_start]) AS Clean_Screening_Start

							, CASE WHEN MIS_Reports.[dbo].[uf_NAV_TimeClean]([screening_stop]) <  MIS_Reports.[dbo].[uf_NAV_TimeClean]([screening_start]) 
									THEN DATEADD(DAY, 1, [Date]) + MIS_Reports.[dbo].[uf_NAV_TimeClean]([screening_stop]) 
									ELSE [Date] + MIS_Reports.[dbo].[uf_NAV_TimeClean]([screening_stop])  END AS Clean_Screening_Stop
							
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE Type = 1
						AND Purpose = 'SHIFT'
				) RSE ON RSE.WO_No = WOH.No_
		WHERE C.[Company No_] = '113020'
			AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
			AND woh.[Service Start Date] between '1/1/2025' and '12/31/2025'
			AND C.Client_Code IS NOT NULL
			--and c.Client_Code = 'ATL2'
			--AND WOH.No_ = '727017'
	) X
		INNER JOIN
			(
				SELECT B.WO_No
						, H.EMPLOYEE_ID
						, H.TEST_TYPE
						, H.TEST_DATE + H.TEST_TIME AS TEST_DATEIME
				FROM dbo.HEARING H
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			) H1 ON H1.WO_No = X.WO_No COLLATE Latin1_General_100_CI_AS
				AND H1.TEST_DATEIME >= X.Clean_Start
				AND H1.TEST_DATEIME < X.Clean_Screening_Stop
--WHERE X.SITE = 'ATL2'
GROUP BY  X.SITE
			, X.[Date] 
			--, CONVERT(TIME, Clean_Screening_Start)
			--, CONVERT(TIME, Clean_Screening_Stop)
			--, H1.TEST_TYPE

ORDER BY X.SITE
		, [Date]
		--, CONVERT(TIME, Clean_Screening_Start)
