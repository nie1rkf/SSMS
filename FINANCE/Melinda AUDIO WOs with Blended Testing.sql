--SELECT	WO_No
--		, CVISIT
--		, EXM_Clearance
--		, HEARING
--		, RESPFIT
--		, SPIROMETRY
--		, VISION
--FROM
--(


--select * --DISTINCT RM.type 
--from EXM_NAVISION.dbo.Examinetics$region_mgmt RM
--	INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
--where RM.date_start <= GETDATE() 
--	AND (RM.date_stop >= GETDATE() OR NULLIF(RM.date_stop, '17530101') IS NULL)
--	AND RR.type = 'ZIPCODE'




IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No			VARCHAR(20)
	, Region_No		VARCHAR(20)
	, Region_Name	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, Service_State	VARCHAR(10)
	, Service_Date	DATETIME
	, TEST_CATEGORY	VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT WOH.No_ AS WO_No
			, WOH.region_no AS Region_No
			, RM.name AS Region_Name
			--, COALESCE(RM1.region_no, RM2.region_no) AS NEW_Region_No
			--, COALESCE(RM1.name, RM2.name) AS NEW_Region_name
			, WOH.[Customer Name] AS Customer_Name
			, WOH.[Service State]
			, WOH.[Service End Date] AS Service_Date
			, P1.dp_table AS TEST_CATEGORY
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		--LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM1
		--		INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR1 ON RR1.region_no = RM1.region_no
		--	ON RR1.target = WOH.[Service Post Code]
		--		AND RM1.date_start <= GETDATE() 
		--		AND (RM1.date_stop >= GETDATE() OR NULLIF(RM1.date_stop, '17530101') IS NULL)
		--		AND RR1.type = 'ZIPCODE'
		--LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM2
		--		INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR2 ON RR2.region_no = RM2.region_no
		--	ON RR2.target = WOH.[Service State]
		--		AND RM2.date_start <= GETDATE() 
		--		AND (RM2.date_stop >= GETDATE() OR NULLIF(RM2.date_stop, '17530101') IS NULL)
		--		AND RR2.type = 'STATE'
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT DISTINCT A.[Work Order No_] AS WO_No
						, T.dp_table
				FROM dbo.[Examinetics$Work Order Line] A
					INNER JOIN dbo.Examinetics$panel P
							INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
															AND T.dp_table NOT IN  ('', 'QUESTIONNAIRE')
						ON P.panel_no = A.No_
				WHERE A.Type = 'PANEL'
					AND A.[No_ Scheduled] > 0

				UNION ALL
				SELECT DISTINCT A.[Work Order No_] AS WO_No
						, T.dp_table
				FROM dbo.[Examinetics$Work Order Line] A
					INNER JOIN dbo.Examinetics$test T ON T.test_no = A.No_
													AND T.dp_table NOT IN  ('', 'QUESTIONNAIRE')
				WHERE A.Type = 'TEST'
					AND A.[No_ Scheduled] > 0

			) P1 ON P1.WO_No = WOH.No_
	WHERE YEAR([Service Start Date]) = 2019
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

--SELECT DISTINCT WO_No FROM #TBL_TEMP

SELECT	Z.WO_No
		, Z.Region_Name
		, Z.Customer_Name
		, Z.Service_State
		, Z.Service_Date
		, Z.CVISIT
		, Z.Clearance
		, Z.HEARING
		, Z.RESPFIT
		, Z.SPIROMETRY
		, Z.VISION
		, MIS.WOL_OHS_Days AS OHS_Days
		, CASE WHEN HEARING_ONLY = 0 THEN 'X' END AS HEARING_ONLY

FROM
(
	SELECT	WO_No
			, Region_Name
			, Customer_Name
			, Service_State
			, Service_Date
			, COALESCE(CVISIT		, 0) AS CVISIT
			, COALESCE(EXM_Clearance, 0) AS Clearance
			, COALESCE(HEARING		, 0) AS HEARING
			, COALESCE(RESPFIT		, 0) AS RESPFIT
			, COALESCE(SPIROMETRY	, 0) AS SPIROMETRY
			, COALESCE(VISION		, 0) AS VISION
			, COALESCE(CVISIT, 0) + COALESCE(EXM_Clearance, 0) + COALESCE(RESPFIT, 0) + COALESCE(SPIROMETRY, 0) + COALESCE(VISION, 0) AS HEARING_ONLY
	FROM
	(
		SELECT	T1.WO_No
				, T1.Region_Name
				, T1.Customer_Name
				, T1.Service_State
				, T1.Service_Date
				, T1.TEST_CATEGORY
				, T.TEST_CT
		FROM #TBL_TEMP T1
			INNER JOIN 
				(
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'RESPFIT' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.RESPFIT				X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO 
					UNION ALL						   
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'EXM_Clearance' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.EXM_Clearance	X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO 
					UNION ALL						   
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'HEARING' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.HEARING				X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO 
					UNION ALL						   
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'SPIROMETRY' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.SPIROMETRY			X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO 
					UNION ALL						   
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'CVISIT' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.CVISIT					X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO 
					UNION ALL						   
					SELECT B.WO_NO, COUNT(EMPLOYEE_ID) AS TEST_CT, 'VISION' AS TEST_CATEGORY FROM DataPipe_PROD.dbo.VISION					X INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID GROUP BY B.WO_NO
				) T ON T.WO_No = T1.WO_No
					AND T.TEST_CATEGORY = T1.TEST_CATEGORY
	) R
	PIVOT ( SUM(TEST_CT) FOR TEST_CATEGORY IN ([CVISIT], [EXM_Clearance], [HEARING], [RESPFIT], [SPIROMETRY], [VISION])) P
) Z
	INNER JOIN
		(
			SELECT	DISTINCT MIS.WO_No
					, MIS.WOL_OHS_Days 
			FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs MIS
		) MIS ON MIS.WO_No = Z.WO_No

--SELECT * FROM MIS_Reports.dbo.Tableau_NAV_RPR_WOs WHERE WO_No = '465603'