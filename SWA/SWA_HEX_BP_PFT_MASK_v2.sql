DECLARE @PARM_YR INT
SET @PARM_YR = 2017

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

IF OBJECT_ID('tempdb..#TBL_TESTS') IS NOT NULL
	DROP TABLE #TBL_TESTS

CREATE TABLE #TBL_TESTS
(
	TEST_CATEGORY	VARCHAR(25)
	, DP_TABLE		VARCHAR(25)
	, EMPLOYEE_ID	VARCHAR(25)
	, WO_No			VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
)

INSERT INTO #TBL_TESTS
	SELECT	DISTINCT 'BP' AS TEST_CATEGORY
			, 'CVISIT' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.CVISIT A 
		INNER JOIN dbo.EXM_CVisit V ON V.EMPLOYEE_ID = A.EMPLOYEE_ID
									AND V.VISIT_DATE = A.VISIT_DATE
									AND V.VISIT_TIME = A.VISIT_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE CONVERT(VARCHAR(10), V.Systolic_Calculated) + '/' + CONVERT(VARCHAR(10), V.Diastolic_Calculated) IS NOT NULL
		AND YEAR(A.VISIT_DATE) = @PARM_YR
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'PFT' AS TEST_CATEGORY
			, 'SPIROMETRY' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.SPIROMETRY A 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.TEST_DATE) = @PARM_YR
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'HEX' AS TEST_CATEGORY
			, 'EXM_Clearance' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.EXM_Clearance A 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.TEST_DATE) = @PARM_YR
		AND A.Review_Category_ID = 13
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'CLR' AS TEST_CATEGORY
			, 'EXM_Clearance' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.EXM_Clearance A 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.TEST_DATE) = @PARM_YR
		AND A.Review_Category_ID = 2
		AND B.Source_Type <> 'ONLINE'
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	'ON_CLR' AS TEST_CATEGORY
			, 'EXM_Clearance' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.EXM_Clearance A
		INNER JOIN dbo.QUESTIONNAIRE Q ON Q.APPLY_DATE + Q.APPLY_TIME = A.Questionnaire_Date_Time
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.TEST_DATE) = 2017
		AND A.Review_Category_ID = 2
		AND B.Source_Type = 'ONLINE'
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'MASK' AS TEST_CATEGORY
			, 'RESPFIT' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.RESPFIT A 
		INNER JOIN dbo.PPE ON PPE.PPE_ID = A.PPE_ID
						AND PPE.T2 = 'F'
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.START_DATE) = @PARM_YR
		AND A.ORG2_ID = '111225'

	UNION ALL
	SELECT	DISTINCT 'QUEST' AS TEST_CATEGORY
			, 'QUESTIONNAIRE' AS DP_TABLE
			, A.EMPLOYEE_ID
			, B.WO_No
			, A.BATCH_ID
	FROM dbo.QUESTIONNAIRE A 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
							AND B.Source_Type <> 'CLINIC'
	WHERE YEAR(A.APPLY_DATE) = @PARM_YR
		AND A.ORG2_ID = '111225'
		AND A.QUESTIONNAIRE_ID LIKE 'RESPCLR%'

--SELECT * FROM #TBL_TESTS WHERE EMPLOYEE_ID = '2188093'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TEST_CATEGORY	VARCHAR(25)
	, DP_TABLE		VARCHAR(25)
	, EMPLOYEE_ID	VARCHAR(25)
	, WO_No			VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, Description	VARCHAR(100)
	, Invoice_No	VARCHAR(20)
	, Price			DEC(10,2)
)

INSERT INTO #TBL_TEMP
	SELECT	T.TEST_CATEGORY	
			, T.DP_TABLE		
			, T.EMPLOYEE_ID	
			, T.WO_No			
			, T.BATCH_ID		
			, CASE WHEN T.TEST_CATEGORY	= 'CLR' THEN 'RespFit Clearance' ELSE EX.Description END AS Description
			, EX.Invoice_No
			, CASE WHEN T.TEST_CATEGORY	= 'CLR' THEN 10 ELSE EX.Price END AS Price
	FROM #TBL_TESTS T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WO_No
						, Description
						, Panel_No
						, Price
						, Invoice_No
						, dp_table
				FROM
				(
					SELECT	WOL.[Work Order No_] AS WO_No
							, WOL.Description
							, WOL.No_ AS Panel_No
							, WOL.Price
							, WOL.[Invoice No_] AS Invoice_No
							, T.dp_table
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel] P ON P.panel_no = WOL.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel_line] PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = PL.test_no
					WHERE WOL.[Invoice No_] <>''
						AND T.dp_table <> ''
						AND WOL.Type = 'PANEL'
			
					UNION ALL
					SELECT	WOL.[Work Order No_] AS WO_No
							, WOL.Description
							, WOL.No_ AS panel_no
							, WOL.Price
							, WOL.[Invoice No_]
							, T.dp_table
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = WOL.No_
					WHERE WOL.[Invoice No_] <>''
						AND T.dp_table <> ''
						AND WOL.Type = 'TEST'
				) X
			) EX ON EX.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND EX.dp_table = T.DP_TABLE COLLATE SQL_Latin1_General_CP1_CI_AS

	SELECT	P.EMPLOYEE_ID AS XID
			, COALESCE(P.SECOND_ID, '') AS EID
			, P.LAST_NAME
			, P.FIRST_NAME
			, COALESCE(O9.ORG_NAME, '') AS FACILITY
			, CASE	WHEN C.Level_ID = 4 AND R.BP = 'Y' AND R.HEX IS NULL THEN 'Had Level A' END AS LEVEL4_With_BP
			, CASE	WHEN R.BP IS NULL AND R.PFT = 'Y' THEN 'No BP' END AS PFT_NO_BP
			, CASE	WHEN R.BP = 'Y' AND R.QUEST IS NULL THEN 'No Quest' END AS NO_QUEST
			, CASE  WHEN R.HEX = 'Y' AND (R.BP IS NULL OR R.PFT IS NULL) THEN 'Hex No BP_PFT' END AS HEX_NO_BP_PFT
			, CASE  WHEN R.ON_CLR = 'Y' AND R.CLR = 'Y' THEN 'ON_CLR and CLR' END AS ON_CLR_CLR_Charge
			, R.BP
			, R.BP_WO_No
			, R.BP_Invoice_No
			, R.BP_Price
			, R.PFT
			, R.PFT_WO_No
			, R.PFT_Invoice_No
			, R.PFT_Price
			, R.QUEST
			, R.ON_CLR
			, C.Clearance_Level
			, R.ON_CLR_WO_No
			, R.ON_CLR_Invoice_No
			, R.ON_CLR_Price
			, R.CLR
			, R.CLR_WO_No
			, R.CLR_Invoice_No
			, R.CLR_Price
			, CASE WHEN R.ON_CLR = 'Y' AND R.CLR = 'Y' THEN 'Y' END AS CLR_EXCEPTION
			, R.HEX
			, R.HEX_WO_No
			, R.HEX_Invoice_No
			, R.HEX_Price
			, R.MASK
			, R.MASK_WO_No
			, R.MASK_Invoice_No
			, R.MASK_Price
	INTO #TBL_FINAL
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, MAX(BP)				AS BP
						, MAX(BP_WO_No)			AS BP_WO_No
						, MAX(BP_Invoice_No)	AS BP_Invoice_No
						, MAX(BP_Price)			AS BP_Price
						, MAX(PFT)				AS PFT
						, CASE WHEN MAX(PFT_WO_No) <> MAX(BP_WO_No) OR MAX(BP_WO_No) IS NULL THEN MAX(PFT_WO_No) END AS PFT_WO_No
						, CASE WHEN MAX(PFT_Invoice_No) <> MAX(BP_Invoice_No) OR MAX(BP_Invoice_No) IS NULL THEN MAX(PFT_Invoice_No) END AS PFT_Invoice_No
						, CASE WHEN MAX(PFT_Price) <> MAX(BP_Price) OR MAX(BP_Price) IS NULL THEN MAX(PFT_Price) END AS PFT_Price
						, MAX(QUEST)			AS QUEST
						, MAX(ON_CLR)			AS ON_CLR
						, MAX(ON_CLR_WO_No)		AS ON_CLR_WO_No
						, MAX(ON_CLR_Invoice_No) AS ON_CLR_Invoice_No
						, MAX(ON_CLR_Price)		AS ON_CLR_Price
						, MAX(CLR)				AS CLR
						, MAX(CLR_WO_No)		AS CLR_WO_No
						, MAX(CLR_Invoice_No)	AS CLR_Invoice_No
						, MAX(CLR_Price)		AS CLR_Price
						, MAX(HEX)				AS HEX
						, MAX(HEX_WO_No)		AS HEX_WO_No
						, MAX(HEX_Invoice_No)	AS HEX_Invoice_No
						, MAX(HEX_Price)		AS HEX_Price
						, MAX(MASK)				AS MASK
						, MAX(MASK_WO_No)		AS MASK_WO_No
						, MAX(MASK_Invoice_No)	AS MASK_Invoice_No
						, MAX(MASK_Price)		AS MASK_Price
				FROM
				(
					SELECT	DISTINCT EMPLOYEE_ID
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN 'Y' END AS BP
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN WO_No END AS BP_WO_No
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN Invoice_No END AS BP_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'BP'	THEN Price END AS BP_Price
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN 'Y' END AS PFT
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN WO_No END AS PFT_WO_No
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN Invoice_No END AS PFT_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'PFT'	THEN Price END AS PFT_Price
							, CASE WHEN TEST_CATEGORY = 'QUEST'	THEN 'Y' END AS QUEST
							, CASE WHEN TEST_CATEGORY = 'ON_CLR' THEN 'Y' END AS ON_CLR
							, CASE WHEN TEST_CATEGORY = 'ON_CLR' THEN WO_No END AS ON_CLR_WO_No
							, CASE WHEN TEST_CATEGORY = 'ON_CLR' THEN Invoice_No END AS ON_CLR_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'ON_CLR' THEN Price END AS ON_CLR_Price
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN 'Y' END AS CLR
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN WO_No END AS CLR_WO_No
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN Invoice_No END AS CLR_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'CLR'	THEN Price END AS CLR_Price
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN 'Y' END AS HEX
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN WO_No END AS HEX_WO_No
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN Invoice_No END AS HEX_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'HEX'	THEN Price END AS HEX_Price
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN 'Y' END AS MASK
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN WO_No END AS MASK_WO_No
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN Invoice_No END AS MASK_Invoice_No
							, CASE WHEN TEST_CATEGORY = 'MASK'	THEN Price END AS MASK_Price
					FROM #TBL_TEMP A
				) X
		--WHERE EMPLOYEE_ID = '2188093'
				GROUP BY EMPLOYEE_ID
	) R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID 
		LEFT OUTER JOIN
			(
				SELECT T.EMPLOYEE_ID
						, C.Level_ID
						, CL.Title AS Clearance_Level
				FROM #TBL_TEMP T
					INNER JOIN dbo.EXM_Clearance C 
						INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
															AND CL.Level_ID = C.Level_ID
							ON C.Employee_ID = T.EMPLOYEE_ID
							AND C.Batch_ID = T.BATCH_ID
							AND C.Review_Category_ID = 2
				WHERE T.TEST_CATEGORY = 'ON_CLR'
			) C ON C.EMPLOYEE_ID = P.EMPLOYEE_ID


SELECT	COALESCE(LEVEL4_With_BP + ';','') 
		+ COALESCE(PFT_NO_BP + ';', '') 
		+ COALESCE(NO_QUEST + ';', '')
		+ COALESCE(HEX_NO_BP_PFT + ';', '')
		+ COALESCE(ON_CLR_CLR_Charge, '') AS Comments
		, *
FROM #TBL_FINAL
ORDER BY FACILITY, LAST_NAME, FIRST_NAME

