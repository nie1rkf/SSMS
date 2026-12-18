IF OBJECT_ID('tempdb..#TBL_TESTS') IS NOT NULL
	DROP TABLE #TBL_TESTS

CREATE TABLE #TBL_TESTS
(
	TEST_CATEGORY	VARCHAR(25)
	, EMPLOYEE_ID	VARCHAR(25)
	, WO_No			VARCHAR(20)
	, Invoice_No	VARCHAR(20)
	, Description	VARCHAR(200)
)

INSERT INTO #TBL_TESTS
	SELECT	DISTINCT 'BP' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No AS WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.CVISIT A 
		INNER JOIN dbo.EXM_CVisit V ON V.EMPLOYEE_ID = A.EMPLOYEE_ID
									AND V.VISIT_DATE = A.VISIT_DATE
									AND V.VISIT_TIME = A.VISIT_TIME
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE CONVERT(VARCHAR(10), V.Systolic_Calculated) + '/' + CONVERT(VARCHAR(10), V.Diastolic_Calculated) IS NOT NULL
		AND YEAR(A.VISIT_DATE) = 2017
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'PFT' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No AS WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.SPIROMETRY A 
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.TEST_DATE) = 2017
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'HEX' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No AS WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.EXM_Clearance A 
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.TEST_DATE) = 2017
		AND A.Review_Category_ID = 13
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'CLR' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No AS WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.EXM_Clearance A 
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.TEST_DATE) = 2017
		AND A.Review_Category_ID = 2
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'CLR_B' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No AS WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.EXM_Clearance A 
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.TEST_DATE) = 2017
		AND A.Review_Category_ID = 2
		AND A.Level_ID < 5
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'MASK' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.RESPFIT A 
		INNER JOIN dbo.PPE ON PPE.PPE_ID = A.PPE_ID
						AND PPE.T2 = 'F'
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.START_DATE) = 2017
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'QUEST' AS TEST_CATEGORY
			, A.EMPLOYEE_ID
			, B.WO_No
			, WOL.[Invoice No_] AS Invoice_No
			, WOL.Description
	FROM dbo.QUESTIONNAIRE A 
		INNER JOIN dbo.BATCH B 
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND [Invoice No_] <>''
				ON B.BATCH_ID = A.Batch_ID
	WHERE YEAR(A.APPLY_DATE) = 2017
		AND A.ORG2_ID = '111225'
		AND A.QUESTIONNAIRE_ID LIKE 'RESPCLR%'

--select distinct WO_No
--		, Invoice_No
--		, STUFF((	SELECT DISTINCT '; ' + LTRIM(RTRIM(Description))
--					FROM #TBL_TESTS
--					WHERE WO_No = A.WO_No
--						AND Invoice_No = A.Invoice_No
--					FOR XML PATH('')),1,1,'') AS Invoice_Description_List
--from #TBL_TESTS a
--order by WO_No, Invoice_No

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(

	XID						VARCHAR(25)
	, EID					VARCHAR(25)
	, LAST_NAME				VARCHAR(30)
	, FIRST_NAME			VARCHAR(30)
	, FACILITY				VARCHAR(50)
	, BP					VARCHAR(2)
	, BP_WO_No				VARCHAR(20)
	, BP_Invoice_List		VARCHAR(800)
	, PFT					VARCHAR(2)
	, PFT_WO_No				VARCHAR(20)
	, PFT_Invoice_List		VARCHAR(800)
	, HEX					VARCHAR(2)
	, HEX_WO_No				VARCHAR(20)
	, HEX_Invoice_List		VARCHAR(800)
	, CLR					VARCHAR(2)
	, CLR_WO_No				VARCHAR(20)
	, CLR_Invoice_List		VARCHAR(800)
	, CLR_B					VARCHAR(2)
	, CLR_B_WO_No			VARCHAR(20)
	, CLR_B_Invoice_List	VARCHAR(800)
	, MASK					VARCHAR(2)
	, MASK_WO_No			VARCHAR(20)
	, MASK_Invoice_List		VARCHAR(800)
	, QUEST					VARCHAR(2)
)

INSERT INTO #TBL_FINAL
	SELECT	P.EMPLOYEE_ID AS XID
			, COALESCE(P.SECOND_ID, '') AS EID
			, P.LAST_NAME
			, P.FIRST_NAME
			, COALESCE(O9.ORG_NAME, '') AS FACILITY
			, R.BP
			, R.BP_WO_No
			, COALESCE(R.BP_Invoice_List, '') AS BP_Invoice_List
			, R.PFT
			, R.PFT_WO_No
			, COALESCE(R.PFT_Invoice_List, '') AS PFT_Invoice_List
			, R.HEX
			, R.HEX_WO_No
			, COALESCE(R.HEX_Invoice_List, '') AS HEX_Invoice_List
			, R.CLR
			, R.CLR_WO_No
			, COALESCE(R.CLR_Invoice_List, '') AS CLR_Invoice_List
			, R.CLR_B
			, R.CLR_B_WO_No
			, COALESCE(R.CLR_B_Invoice_List, '') AS CLR_B_Invoice_List
			, R.MASK
			, R.MASK_WO_No
			, COALESCE(R.MASK_Invoice_List, '') AS MASK_Invoice_List
			, R.QUEST
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, MAX(BP)				AS BP
						, MAX(BP_WO_No)			AS BP_WO_No
						, MAX(BP_Invoice_List) AS BP_Invoice_List
						, MAX(PFT)				AS PFT
						, MAX(PFT_WO_No)		AS PFT_WO_No
						, MAX(PFT_Invoice_List) AS PFT_Invoice_List
						, MAX(HEX)				AS HEX
						, MAX(HEX_WO_No)		AS HEX_WO_No
						, MAX(HEX_Invoice_List) AS HEX_Invoice_List
						, MAX(CLR)				AS CLR
						, MAX(CLR_WO_No)		AS CLR_WO_No
						, MAX(CLR_Invoice_List) AS CLR_Invoice_List
						, MAX(CLR_B)			AS CLR_B
						, MAX(CLR_B_WO_No)		AS CLR_B_WO_No
						, MAX(CLR_B_Invoice_List) AS CLR_B_Invoice_List
						, MAX(MASK)				AS MASK
						, MAX(MASK_WO_No)		AS MASK_WO_No
						, MAX(MASK_Invoice_List) AS MASK_Invoice_List
						, MAX(QUEST)			AS QUEST
				FROM
				(
					SELECT	DISTINCT EMPLOYEE_ID
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN 'Y' ELSE '' END AS BP
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN WO_No ELSE '' END AS BP_WO_No
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN 'Y' ELSE '' END AS PFT
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN WO_No ELSE '' END AS PFT_WO_No
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN 'Y' ELSE '' END AS HEX
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN WO_No ELSE '' END AS HEX_WO_No
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN 'Y' ELSE '' END AS CLR
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN WO_No ELSE '' END AS CLR_WO_No
							, CASE WHEN TEST_CATEGORY = 'CLR_B' THEN 'Y' ELSE '' END AS CLR_B
							, CASE WHEN TEST_CATEGORY = 'CLR_B' THEN WO_No ELSE '' END AS CLR_B_WO_No
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN 'Y' ELSE '' END AS MASK
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN WO_No ELSE '' END AS MASK_WO_No
							, CASE WHEN TEST_CATEGORY = 'QUEST'	THEN 'Y' ELSE '' END AS QUEST
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'BP'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS BP_Invoice_List
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'PFT'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS PFT_Invoice_List
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'HEX'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS HEX_Invoice_List
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'CLR'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS CLR_Invoice_List
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'CLR_B'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS CLR_B_Invoice_List
							, STUFF((	SELECT DISTINCT '; ' + Invoice_No
										FROM #TBL_TESTS
										WHERE EMPLOYEE_ID = A.EMPLOYEE_ID
											AND TEST_CATEGORY = A.TEST_CATEGORY
											AND TEST_CATEGORY = 'MASK'
											AND WO_No = A.WO_No
										FOR XML PATH('')),1,1,'') AS MASK_Invoice_List
					FROM #TBL_TESTS A
				) X
				GROUP BY EMPLOYEE_ID
			) R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID 
			--WHERE R.BP = 'Y' OR PFT = 'Y'

SELECT *
FROM #TBL_FINAL
-- BP or PFT
--WHERE (BP = 'Y' OR PFT = 'Y')

-- BP or PFT and HEX
--WHERE (BP = 'Y' OR PFT = 'Y') AND HEX = 'Y'

-- BP or PFT and MASK_CLR
--WHERE (BP = 'Y' OR PFT = 'Y') AND CLR = 'Y' AND MASK = 'Y'

-- BP or PFT and CLR<B
--WHERE (BP = 'Y' OR PFT = 'Y') AND CLR_B = 'Y'

-- BP or PFT and ELSE
--WHERE ((BP = 'Y' OR PFT = 'Y') AND HEX <> 'Y' AND CLR_B <> 'Y')
--	AND ((BP = 'Y' OR PFT = 'Y') AND ((CLR = 'Y' AND MASK <> 'Y') OR (CLR <> 'Y' AND MASK = 'Y') OR (CLR <> 'Y' AND MASK <> 'Y')))
		
ORDER BY FACILITY
		, LAST_NAME
		, FIRST_NAME