--SELECT * FROM dbo.EXM_Clearance WHERE Employee_ID = '19382217'

DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_GROUP			VARCHAR(20)

SET @PARM_CLIENTID		= '163095'
SET @PARM_FACILITYID	= '273871'
SET @PARM_START			= '1/1/2022'
SET @PARM_STOP			= '7/1/2022'
SET @PARM_GROUP			= 'FACILITY'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TESTS'))
DROP TABLE #TBL_TESTS;

CREATE TABLE #TBL_TESTS
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, TEST_TYPE		VARCHAR(20)
	, TEST_DATE		DATETIME
	, TEST_DATETIME	DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, TEST_CATEGORY	VARCHAR(20)
	, TEST_DATE		DATETIME
	, TEST_DATETIME	DATETIME
	, TEST_RESULTS	NVARCHAR(800)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, USE_ID			VARCHAR(10)
	, USE_ID_VALUE		VARCHAR(25)
	, LNF_NAME			VARCHAR(250)
	, ORG2_ID			VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, JOB				VARCHAR(50)
	, [CLEARANCE]		VARCHAR(250)
	, [CLEARANCE_RESULTS]		VARCHAR(250)
	, [CVISIT]					VARCHAR(250)
	, [RESPFIT]					VARCHAR(250)
	, [RESPFIT_RESULTS]			VARCHAR(250)
	, [SPIROMETRY]				VARCHAR(250)
	, [SPIROMETRY_RESULTS]		VARCHAR(250)
	, [QUESTIONNAIRE]			VARCHAR(250)
	, [HEARING]					VARCHAR(250)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_INITIAL'))
DROP TABLE #TBL_INITIAL;

CREATE TABLE #TBL_INITIAL
(
	MARKER			VARCHAR(5)
	, EMPLOYEE_ID	VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
	, TEST_DATE		DATETIME
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
	, INT_SOURCE	VARCHAR(20)
	, TWA			DEC(5, 1)
	, L_10dB		VARCHAR(10)
	, L_10dB_Age	VARCHAR(10)
	, L_25dB		VARCHAR(10)
	, L_25dB_Age	VARCHAR(10)
	, R_10dB		VARCHAR(10)
	, R_10dB_Age	VARCHAR(10)
	, R_25dB		VARCHAR(10)
	, R_25dB_Age	VARCHAR(10)
	, Age_Corr		BIT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CODE54'))
DROP TABLE #TBL_CODE54;

CREATE TABLE #TBL_CODE54
(
	EMPLOYEE_ID	VARCHAR(25)
)

IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
	DROP TABLE #TBL_ANNUALS

CREATE TABLE #TBL_ANNUALS
(
	EMPLOYEE_ID		VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
	, TEST_DATE		DATETIME
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
	, INT_SOURCE	VARCHAR(20)
	, TWA			DEC(5, 1)
	, L_10dB		VARCHAR(10)
	, L_10dB_Age	VARCHAR(10)
	, L_25dB		VARCHAR(10)
	, L_25dB_Age	VARCHAR(10)
	, R_10dB		VARCHAR(10)
	, R_10dB_Age	VARCHAR(10)
	, R_25dB		VARCHAR(10)
	, R_25dB_Age	VARCHAR(10)
	, Age_Corr		BIT
)

IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
	DROP TABLE #TBL_VAL

CREATE TABLE #TBL_VAL
(
	EMPLOYEE_ID		VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
	, INT_TEST_DT	DATETIME
	, VT_TEST_DT	DATETIME  
	, VT_TEST_TYPE	VARCHAR(10)
	, VT_L_STS		BIT
	, VT_R_STS		BIT
	, VT_L_PR		BIT
	, VT_R_PR		BIT
	, VT_SOURCE		VARCHAR(20)
	, TWA			DEC(5, 1)
	, L_10dB		VARCHAR(10)
	, L_10dB_Age	VARCHAR(10)
	, L_25dB		VARCHAR(10)
	, L_25dB_Age	VARCHAR(10)
	, R_10dB		VARCHAR(10)
	, R_10dB_Age	VARCHAR(10)
	, R_25dB		VARCHAR(10)
	, R_25dB_Age	VARCHAR(10)
	, Age_Corr		BIT
)

IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
	DROP TABLE #TBL_RETEST

CREATE TABLE #TBL_RETEST
(
	EMPLOYEE_ID		VARCHAR(25)
	, INT_TEST_DT	DATETIME
	, RT_TEST_DT	DATETIME  
	, RT_TEST_TYPE	VARCHAR(10)
	, RT_L_STS		BIT
	, RT_R_STS		BIT
	, RT_L_PR		BIT
	, RT_R_PR		BIT
	, RT_SOURCE		VARCHAR(20)
	, TWA			DEC(5, 1)
)

IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
	DROP TABLE #TBL_FINDINGS

CREATE TABLE #TBL_FINDINGS
(
	EMPLOYEE_ID				VARCHAR(25)
	, INT_TEST_DT			DATETIME
	, MRI_TEST_DT			DATETIME
	, Type_ID				INT
	, Review_Name			VARCHAR(100)
	, Hearing_Ears_Affected	VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
	DROP TABLE #TBL_RB_FLAG

CREATE TABLE #TBL_RB_FLAG
(
	EMPLOYEE_ID	VARCHAR(25)
	, RB_FLAG		INT
	, RB_FLAG_BOTH	INT
	, RB_FLAG_LEFT	INT
	, RB_FLAG_RIGHT	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_SFUR'))
DROP TABLE #TBL_SFUR;

CREATE TABLE #TBL_SFUR
(
	EMPLOYEE_ID				VARCHAR(25)
	, TEST_DATES			VARCHAR(50)
	, FINAL_REVIEW_STATUS	VARCHAR(350)
)

--==================================================================================================================================
-- MP0004 TESTS
--==================================================================================================================================
INSERT INTO #TBL_TESTS
	SELECT	EMPLOYEE_ID, ORG2_ID, ORG9_ID, TEST_TYPE, MAX(TEST_DATE) AS TEST_DATE, MAX(TEST_DATETIME) AS TEST_DATETIME
	FROM
	(
		SELECT	P.EMPLOYEE_ID, P.ORG2_ID, P.ORG9_ID, P1.WO_No, P1.BATCH_ID, P1.TEST_TYPE, P1.TEST_DATE, P1.TEST_DATETIME
		FROM dbo.PERSONNEL P
			INNER JOIN
				(
					SELECT	'CLEARANCE' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE, X.TEST_DATE + X.TEST_TIME AS TEST_DATETIME
					FROM dbo.EXM_Clearance X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE Status <> 'CLOSED'

					UNION ALL
					SELECT	'CVISIT' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.VISIT_DATE, X.VISIT_DATE + X.VISIT_TIME AS TEST_DATETIME
					FROM dbo.CVISIT X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'HEARING' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE, X.TEST_DATE + X.TEST_TIME AS TEST_DATETIME
					FROM dbo.HEARING X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'QUESTIONNAIRE' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.APPLY_DATE, X.APPLY_DATE + X.APPLY_TIME AS TEST_DATETIME
					FROM dbo.QUESTIONNAIRE X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE CHARINDEX('OnClear', B.Source_Detail) = 0

					UNION ALL
					SELECT	'RESPFIT' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.START_DATE, X.START_DATE + X.START_TIME AS TEST_DATETIME
					FROM dbo.RESPFIT X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
						INNER JOIN dbo.PPE ON PPE.PPE_ID = X.PPE_ID

					UNION ALL
					SELECT	'SPIROMETRY' AS TEST_TYPE, X.EMPLOYEE_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE, X.TEST_DATE + X.TEST_TIME AS TEST_DATETIME
					FROM dbo.SPIROMETRY X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				) P1 ON P1.EMPLOYEE_ID = P.EMPLOYEE_ID

	) T
	WHERE T.ORG2_ID = @PARM_CLIENTID
	--	AND ORG9_ID IN (@PARM_FACILITYID)
		AND T.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY EMPLOYEE_ID, ORG2_ID, ORG9_ID, TEST_TYPE

	 --	SELECT * FROM #TBL_TESTS --WHERE EMPLOYEE_ID = '18156036'

INSERT INTO #TBL_TEMP
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE, T.TEST_DATETIME, NULL AS TEST_RESULTS
	FROM #TBL_TESTS T 
	WHERE T.TEST_TYPE IN ('CVISIT', 'HEARING', 'QUESTIONNAIRE')

	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE, T.TEST_DATETIME
			, LEFT(EO.description, 4) + ' (' + COALESCE(CASE	WHEN X.Review_Category_ID = 2 AND X.Level_ID <> 8 THEN RIGHT(CL.Title, 1) 
																WHEN CHARINDEX('Cleared', CL.Title) > 0 THEN 'Clr' 
																WHEN CHARINDEX('Deferred', CL.Title) > 0 THEN 'Def' ELSE CL.Title END, 'NA') + ')' AS TEST_RESULTS
	FROM #TBL_TESTS T 
		INNER JOIN dbo.EXM_Clearance X 
			--INNER JOIN
			--	(
			--		SELECT EMPLOYEE_ID
			--				, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
			--		FROM dbo.EXM_Clearance
			--		GROUP BY Employee_ID
			--	) M ON M.Employee_ID = X.Employee_ID
			--		AND M.MAX_TEST_DATETIME = X.Test_Date + X.Test_Time
			INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'MED_RVW_CATEGORIES' 
										AND EO.option_id = X.Review_Category_ID
			LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = X.Review_Category_ID
										AND CL.Level_ID = X.Level_ID
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.Test_Date + X.Test_Time = T.TEST_DATETIME
	WHERE T.TEST_TYPE = 'CLEARANCE'

	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, 'CLEARANCE' AS TEST_CATEGORY, T.TEST_DATE, T.TEST_DATETIME
			, CASE WHEN B.Source_Type = 'ONLINE' AND CHARINDEX('OnClear', B.Source_Detail) > 0 THEN 'OnClear' + CHAR(10) ELSE '' END
				+ LEFT(EO.description, 4) + ' (' + COALESCE(CASE	WHEN C.Review_Category_ID = 2 AND C.Level_ID <> 8 THEN RIGHT(CL.Title, 1) 
																WHEN CHARINDEX('Cleared', CL.Title) > 0 THEN 'Clr' 
																WHEN CHARINDEX('Deferred', CL.Title) > 0 THEN 'Def' ELSE CL.Title END, 'NA') + ')' AS TEST_RESULTS
	FROM 
	(
		SELECT DISTINCT EMPLOYEE_ID, ORG2_ID, ORG9_ID, TEST_DATE, TEST_DATETIME
		FROM #TBL_TESTS
		WHERE EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_TESTS WHERE TEST_TYPE = 'CLEARANCE')
	) T 
		INNER JOIN	dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				--INNER JOIN
				--	(
				--		SELECT EMPLOYEE_ID
				--				, MAX(TEST_DATE) AS MAX_TEST_DATE
				--		FROM dbo.EXM_Clearance
				--		GROUP BY Employee_ID
				--	) M ON M.Employee_ID = C.Employee_ID
				--		AND M.MAX_TEST_DATE = C.Test_Date
				INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'MED_RVW_CATEGORIES' 
											AND EO.option_id = C.Review_Category_ID
				LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
			ON C.EMPLOYEE_ID = T.Employee_ID
				AND C.Test_Date + C.Test_Time = T.TEST_DATETIME
				AND C.Review_Category_ID = 2

	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE, T.TEST_DATETIME
			, LEFT(PPE.T0, 3) + '|' + LEFT(PPE.T1, 4) + '|' + PPE.T2 + '|' + PPE.L0 AS TEST_RESULTS
	FROM #TBL_TESTS T 
		INNER JOIN dbo.RESPFIT X
				INNER JOIN dbo.PPE ON PPE.PPE_ID = X.PPE_ID
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.START_DATE + X.START_TIME = T.TEST_DATETIME
	WHERE T.TEST_TYPE = 'RESPFIT'
			
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE, T.TEST_DATETIME
			, '(' + CASE WHEN X1.FEV_TEST_RESULT >= .55 AND X1.FVC_TEST_RESULT >= .5 AND  X1.QCT_CT = 0 THEN 'Pass' ELSE 
						CASE WHEN X1.QCT_CT > 0 THEN 'Failed*' ELSE 'Failed' END END + ')' AS TEST_RESULTS
	FROM #TBL_TESTS T 
		INNER JOIN dbo.SPIROMETRY X
				--INNER JOIN
				--	(
				--		SELECT EMPLOYEE_ID
				--				, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
				--		FROM dbo.SPIROMETRY
				--		GROUP BY EMPLOYEE_ID
				--	) M ON M.EMPLOYEE_ID = X.EMPLOYEE_ID
				--		AND M.MAX_TEST_DATETIME = X.TEST_DATE + X.TEST_TIME
				INNER JOIN
					(
						SELECT	S.EMPLOYEE_ID
								, S.TEST_DATE + S.TEST_TIME AS TEST_DATETIME
								-- FEV_1_PercentPredicted
								, CONVERT(DEC(10,4), ROUND(SS.FEV_1 / SP.FEV_1, 4)) AS FEV_TEST_RESULT
								-- FVC_PercentPredicted
								, CONVERT(DEC(10,4), ROUND(SS.FVC / SP.FVC, 4))	AS FVC_TEST_RESULT
								, COALESCE(QCT_CT, 0) AS QCT_CT
						FROM dbo.SPIROMETRY S
							LEFT OUTER JOIN dbo.SPIROEFFORT SP	ON SP.EMPLOYEE_ID = S.EMPLOYEE_ID
																AND SP.TEST_DATE = S.TEST_DATE
																AND SP.TEST_TIME = S.TEST_TIME
																AND SP.EFFORT_NUM = 'P'
							LEFT OUTER JOIN dbo.SPIROEFFORT SS	ON SS.EMPLOYEE_ID = S.EMPLOYEE_ID
																AND SS.TEST_DATE = S.TEST_DATE
																AND SS.TEST_TIME = S.TEST_TIME
																AND SS.EFFORT_NUM = 'S'
							LEFT OUTER JOIN 
								(
									SELECT	EMPLOYEE_ID
											, TEST_DATE
											, TEST_TIME
											, COUNT(*) AS QCT_CT
									FROM dbo.EXM_OptionsXref
									WHERE table_ref = 'SPIROMETRY'
										AND option_id NOT IN ('1142', '1243', '1271', '1272', '1273', '1274', '1277', '1278')  -- QCS Codes to Exclude
										/*
										1142 - Does Not Meet NIOSH Criteria
										1243 - Spirometry efforts do not meet NIOSH criteria
										1271 - Unable to obtain more than 1 valid effort
										1272 - Unable to obtain more than 2 valid efforts
										1273 - Unable to obtain more than 3 valid efforts, standards not met
										1274 - Unable to obtain more than 4 valid efforts, standards not met
										1277 - Unable to obtain more than 5 valid efforts, standards not met
										1278 - Unable to obtain more than 6 valid efforts, standards not met
										*/
									GROUP BY EMPLOYEE_ID
											, TEST_DATE
											, TEST_TIME
								) EO ON EO.EMPLOYEE_ID = S.EMPLOYEE_ID
									AND EO.TEST_DATE = S.TEST_DATE
									AND EO.TEST_TIME = S.TEST_TIME
				) X1 ON X1.EMPLOYEE_ID = X.EMPLOYEE_ID
					AND X1.TEST_DATETIME = X.TEST_DATE + X.TEST_TIME
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.TEST_DATE + X.TEST_TIME = T.TEST_DATETIME
	WHERE T.TEST_TYPE = 'SPIROMETRY'

--	SELECT * FROM #TBL_TEMP WHERE employee_id = '18032047'

INSERT INTO #TBL_FINAL
	SELECT	X.EMPLOYEE_ID
			, O2.USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN P.SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN P.SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE X.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.LAST_NAME + COALESCE(', ' + P.FIRST_NAME, '') + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, X.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, X.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, PD.DESCRIPTION AS JOB
			, X.[CLEARANCE]
			, X.[CLEARANCE_RESULTS]
			, X.[CVISIT]
			, X.[RESPFIT]
			, X.[RESPFIT_RESULTS]
			, X.[SPIROMETRY]
			, X.[SPIROMETRY_RESULTS]
			, X.[QUESTIONNAIRE]
			, X.[HEARING]
	FROM
	(
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, [CLEARANCE]
				, [CLEARANCE_RESULTS]
				, [CVISIT]
				, [RESPFIT]
				, [RESPFIT_RESULTS]
				, [SPIROMETRY]
				, [SPIROMETRY_RESULTS]
				, [QUESTIONNAIRE]
				, [HEARING]
		FROM
		(		
			SELECT	DISTINCT F.EMPLOYEE_ID
					, F.ORG2_ID
					, F.ORG9_ID
					, F.TEST_CATEGORY
					, CONVERT(VARCHAR(10), TEST_DATE, 101) AS TEST_RESULTS
			FROM #TBL_TEMP F

			UNION ALL
			SELECT	DISTINCT F.EMPLOYEE_ID
					, F.ORG2_ID
					, F.ORG9_ID
					, F.TEST_CATEGORY + '_RESULTS' AS TEST_CATEGORY
					, TEST_RESULTS
			FROM #TBL_TEMP F
			WHERE TEST_RESULTS IS NOT NULL
		) T1
			PIVOT
				(
					MAX(TEST_RESULTS) FOR TEST_CATEGORY IN ([CLEARANCE], [CLEARANCE_RESULTS], [CVISIT], [RESPFIT], [RESPFIT_RESULTS], [SPIROMETRY], [SPIROMETRY_RESULTS], [QUESTIONNAIRE], [HEARING])
				) P
	) X
		INNER JOIN dbo.PERSONNEL P 
				LEFT JOIN dbo.PERSPOSITION AS PP ON PP.EMPLOYEE_ID = P.EMPLOYEE_ID
												AND (GETDATE() BETWEEN PP.FROM_DATE AND PP.TO_DATE
													OR GETDATE() >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
				LEFT JOIN dbo.POSITIONDEF AS PD ON PD.POSITION_ID = PP.POSITION_ID
			ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = X.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = X.ORG9_ID

	--	SELECT * FROM #TBL_FINAL where EMPLOYEE_ID = '17803668'  ORDER BY LNF_NAME

--==================================================================================================================================
-- SFUR
--==================================================================================================================================
-- Get the most recent ANNUAL tests first.  A situation of an employee that had more than one ANNUAL test within a 12 month period
INSERT INTO #TBL_INITIAL 
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
			, REG_AGENCY
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
			, Left_10dB_Baseline
			, Left_10dB_Baseline_Age_Corr
			, Left_25dB_Baseline
			, Left_25dB_Baseline_Age_Corr
			, Right_10dB_Baseline
			, Right_10dB_Baseline_Age_Corr
			, Right_25dB_Baseline
			, Right_25dB_Baseline_Age_Corr
			, Age_Correction_Applied
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
				, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
				, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
				, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, H.NOISE_EXPOSURE AS TWA
				, EH.Left_10dB_Baseline
				, EH.Left_10dB_Baseline_Age_Corr		
				, EH.Left_25dB_Baseline
				, EH.Left_25dB_Baseline_Age_Corr
				, EH.Right_10dB_Baseline
				, EH.Right_10dB_Baseline_Age_Corr
				, EH.Right_25dB_Baseline
				, EH.Right_25dB_Baseline_Age_Corr
				, EH.Age_Correction_Applied
	FROM dbo.HEARING H
		INNER JOIN (SELECT DISTINCT EMPLOYEE_ID	FROM #TBL_FINAL) T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
		INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
			OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
		AND TEST_TYPE ='A'
	) T
	WHERE ROWNO = 1

	-- Get the remaining most recent test that were not initially queried
	INSERT INTO #TBL_INITIAL 
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
					, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
					, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
					, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, H.NOISE_EXPOSURE AS TWA
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN (SELECT DISTINCT EMPLOYEE_ID	FROM #TBL_FINAL) T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			AND TEST_TYPE IN ('B','P','H','T','O','R')
			AND H.EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_INITIAL)
		) T
		WHERE ROWNO = 1

	-- Get the remaining employees that had no shift in the INITIAL query but that a review message of "Recordable Shift Repealed by Baseline Revision" (54)
	INSERT INTO #TBL_CODE54	
		SELECT DISTINCT H.EMPLOYEE_ID
		FROM dbo.HEARING H
			INNER JOIN (SELECT DISTINCT EMPLOYEE_ID	FROM #TBL_FINAL) T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.Employee_ID = H.EMPLOYEE_ID
													AND	MRI.TEST_DATE = H.TEST_DATE
													AND MRI.TEST_TIME = H.TEST_TIME
													AND MRI.Type_ID = 54
			LEFT OUTER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND I.EMPLOYEE_ID IS NULL

	-- select * from #TBL_CODE54

	INSERT INTO #TBL_INITIAL 
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
					, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
					, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
					, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, H.NOISE_EXPOSURE AS TWA
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN (SELECT DISTINCT EMPLOYEE_ID	FROM #TBL_FINAL) T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN #TBL_CODE54 C ON C.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_INITIAL --WHERE employee_id = @PARM_INTERNALID
--=============================================================================================================================================================================================
-- If there are any TEST_TYPE = 'R' in the Initial Tests, delete any future tests within the date range where TEST_TYPE IN (B, P, A, H, T, O) that show NO STS
DELETE 
FROM #TBL_INITIAL
WHERE EMPLOYEE_ID IN (
	SELECT	DISTINCT EMPLOYEE_ID
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND V.INT_TEST_TYPE IN ('R')
		WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE + H.TEST_TIME <= (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')
			AND (Left_STS = 0 AND Right_STS = 0)
	) T
	WHERE ROWNO = 1)

 	--SELECT * FROM #TBL_INITIAL WHERE employee_id = '14736478'

-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
INSERT INTO #TBL_ANNUALS
	SELECT	EMPLOYEE_ID
			, REG_AGENCY
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
			, Left_10dB_Baseline
			, Left_10dB_Baseline_Age_Corr
			, Left_25dB_Baseline
			, Left_25dB_Baseline_Age_Corr
			, Right_10dB_Baseline
			, Right_10dB_Baseline_Age_Corr
			, Right_25dB_Baseline
			, Right_25dB_Baseline_Age_Corr
			, Age_Correction_Applied
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.REG_AGENCY
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, Left_STS AS INT_L_STS		
				, Right_STS AS INT_R_STS		
				, Left_PR AS INT_L_PR		
				, Right_PR AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, NOISE_EXPOSURE AS TWA
				, EH.Left_10dB_Baseline
				, EH.Left_10dB_Baseline_Age_Corr		
				, EH.Left_25dB_Baseline
				, EH.Left_25dB_Baseline_Age_Corr
				, EH.Right_10dB_Baseline
				, EH.Right_10dB_Baseline_Age_Corr
				, EH.Right_25dB_Baseline
				, EH.Right_25dB_Baseline_Age_Corr
				, EH.Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND I.INT_TEST_TYPE IN ('R')
		WHERE H.TEST_TYPE IN ('B','P','A','H','T','O')
			AND H.TEST_DATE + H.TEST_TIME < I.INT_TEST_DT
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '1061035'

INSERT INTO #TBL_RETEST
	SELECT	I.EMPLOYEE_ID
			, A.INT_TEST_DT	
			, I.INT_TEST_DT		AS RT_TEST_DT
			, I.INT_TEST_TYPE	AS RT_TEST_TYPE
			, I.INT_L_STS		AS RT_L_STS
			, I.INT_R_STS		AS RT_R_STS
			, I.INT_L_PR		AS RT_L_PR
			, I.INT_R_PR		AS RT_R_PR
			, I.INT_SOURCE		AS RT_SOURCE
			, I.TWA
	FROM #TBL_INITIAL I
		INNER JOIN #TBL_ANNUALS A ON A.EMPLOYEE_ID = I.EMPLOYEE_ID
		INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
	WHERE I.INT_TEST_TYPE = 'R'
		AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND H.TEST_TYPE IN ('B','P','A','H','T','O')

DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

INSERT INTO #TBL_INITIAL
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
			, REG_AGENCY
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
			, L_10dB
			, L_10dB_Age
			, L_25dB
			, L_25dB_Age
			, R_10dB
			, R_10dB_Age
			, R_25dB
			, R_25dB_Age
			, Age_Corr
	FROM #TBL_ANNUALS

--	Ticket 64392 
--	If any TEST_TYPE = 'R' in #TBL_INITIAL, then look forward to find the next annual test date to insert into #TBL_INITIAL.
--	In the case there is another SHIFT in future testing within that date range 
--	This may cause multiple line entries for the individual.
INSERT INTO #TBL_INITIAL
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
			, REG_AGENCY
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
			, Left_10dB_Baseline
			, Left_10dB_Baseline_Age_Corr
			, Left_25dB_Baseline
			, Left_25dB_Baseline_Age_Corr
			, Right_10dB_Baseline
			, Right_10dB_Baseline_Age_Corr
			, Right_25dB_Baseline
			, Right_25dB_Baseline_Age_Corr
			, Age_Correction_Applied
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.REG_AGENCY
				--, COALESCE(WO_No, 'B' + B.BATCH_ID) AS EVENT_ID	
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, Left_STS AS INT_L_STS		
				, Right_STS AS INT_R_STS		
				, Left_PR AS INT_L_PR		
				, Right_PR AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, NOISE_EXPOSURE AS TWA
				, EH.Left_10dB_Baseline
				, EH.Left_10dB_Baseline_Age_Corr		
				, EH.Left_25dB_Baseline
				, EH.Left_25dB_Baseline_Age_Corr
				, EH.Right_10dB_Baseline
				, EH.Right_10dB_Baseline_Age_Corr
				, EH.Right_25dB_Baseline
				, EH.Right_25dB_Baseline_Age_Corr
				, EH.Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
									AND I.INT_TEST_TYPE = 'R'
		WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PARM_START AND @PARM_STOP
			AND (Left_STS = 1 OR Right_STS = 1)
			AND TEST_TYPE IN ('B','P','A','H','T','O')
	) T
	WHERE ROWNO = 1

-- Update record to show it already has a Retest associated with it and will not need to find one later
UPDATE I
SET MARKER = '*'
FROM #TBL_INITIAL I
	INNER JOIN #TBL_RETEST R ON R.EMPLOYEE_ID = I.EMPLOYEE_ID
						AND R.INT_TEST_DT = I.INT_TEST_DT

--SELECT * FROM #TBL_INITIAL --WHERE EMPLOYEE_ID = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- Get Validation test after the initial test
-- Validation Test are only counted if within 24 hrs of the Initial Test
INSERT INTO #TBL_VAL
	SELECT	EMPLOYEE_ID
			, REG_AGENCY
			, INT_TEST_DT
			, VT_TEST_DT
			, VT_TEST_TYPE
			, VT_L_STS
			, VT_R_STS
			, VT_L_PR
			, VT_R_PR
			, VT_SOURCE
			, TWA
			, L_10dB	
			, L_10dB_Age
			, L_25dB	
			, L_25dB_Age
			, R_10dB	
			, R_10dB_Age
			, R_25dB	
			, R_25dB_Age
			, Age_Corr	
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, I.REG_AGENCY
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.INT_TEST_DT						AS INT_TEST_DT
				, H.TEST_DATE + H.TEST_TIME			AS VT_TEST_DT
				, H.TEST_TYPE						AS VT_TEST_TYPE
				, EXM.Left_STS						AS VT_L_STS
				, EXM.Right_STS						AS VT_R_STS
				, EXM.Left_PR						AS VT_L_PR
				, EXM.Right_PR						AS VT_R_PR
				, B.Source_Type						AS VT_SOURCE
				, H.NOISE_EXPOSURE					AS TWA
				, EXM.Left_10dB_Baseline			AS L_10dB
				, EXM.Left_10dB_Baseline_Age_Corr	AS L_10dB_Age
				, EXM.Left_25dB_Baseline			AS L_25dB
				, EXM.Left_25dB_Baseline_Age_Corr	AS L_25dB_Age
				, EXM.Right_10dB_Baseline			AS R_10dB
				, EXM.Right_10dB_Baseline_Age_Corr	AS R_10dB_Age
				, EXM.Right_25dB_Baseline			AS R_25dB
				, EXM.Right_25dB_Baseline_Age_Corr	AS R_25dB_Age
				, EXM.Age_Correction_Applied		AS Age_Corr
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE	H.TEST_TYPE IN ('V')
			AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HH, 24, I.INT_TEST_DT)
	) T
	WHERE ROWNO = 1

	--SELECT * FROM #TBL_VAL --WHERE employee_id = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- If Test Type = 'R' does not exist
-- Get Retest after the Validation test, even if the TEST_TYPE <> 'R' but as least 13 months out
-- Always look at the last test in the date range (other than B or X) 
INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, INT_TEST_DT
			, RT_TEST_DT
			, RT_TEST_TYPE
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, RT_SOURCE
			, TWA
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.INT_TEST_DT
				, V.VT_TEST_DT
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, H.TEST_TYPE AS RT_TEST_TYPE
				, EXM.Left_STS AS RT_L_STS
				, EXM.Right_STS AS RT_R_STS
				, EXM.Left_PR AS RT_L_PR
				, EXM.Right_PR AS RT_R_PR
				, B.Source_Type AS RT_SOURCE
				, H.NOISE_EXPOSURE AS TWA
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
									AND V.INT_TEST_DT = I.INT_TEST_DT
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TEST_DATE <= @PARM_STOP
--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
			AND H.TEST_TYPE NOT IN ('B', 'X', 'BCM') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
			AND I.MARKER IS NULL
	) T
	WHERE ROWNO = 1

 --select * from #TBL_RETEST where EMPLOYEE_ID = @PARM_INTERNALID

-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, INT_TEST_DT
			, RT_TEST_DT
			, RT_TEST_TYPE
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, RT_SOURCE
			, TWA
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.INT_TEST_DT
				, INT_RB_FLAG
				, VT_RB_FLAG
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, H.TEST_TYPE AS RT_TEST_TYPE
				, Left_STS AS RT_L_STS
				, Right_STS AS RT_R_STS
				, Left_PR AS RT_L_PR
				, Right_PR AS RT_R_PR
				, Source_Type AS RT_SOURCE
				, NOISE_EXPOSURE AS TWA
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, INT_TEST_DT
							, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
									OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
								THEN 1 END AS INT_RB_FLAG
							, MARKER
					FROM #TBL_INITIAL
				) I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
			LEFT OUTER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, VT_TEST_DT
							, VT_L_STS
							, VT_R_STS
							, VT_L_PR
							, VT_R_PR
							, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
									OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
								THEN 1 END AS VT_RB_FLAG
					FROM #TBL_VAL
				) V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TEST_DATE + H.TEST_TIME <= COALESCE(DATEADD(MONTH, 13, V.VT_TEST_DT), DATEADD(MONTH, 13, I.INT_TEST_DT))
			AND H.TEST_TYPE NOT IN ('X', 'BCM') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
			AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
				OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)	-- 2/23/2016 - Per Cassie - If the employee does have a Validation test but there are no Shifts look for RB's in the Initial and Validation tests 
															-- to query for other tests up to 13 months out from the COALESCE(Validation, Initial) dates
			AND I.MARKER IS NULL
	) T
	WHERE ROWNO = 1
		AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

 	--select * from #TBL_RETEST --WHERE employee_id = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- Get MAX Medical Review Findings
/*
32 - Not Recordable/Reportable based on Examinetics determination
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift
47 - Not Recordable/Reportable due to audiogram configuration
48 - Work relatedness cannot be ruled out
49 - Recordable/reportable pending additional information
53 - Work relatedness was not ruled out (outside source) 
54 - Recordable Shift Repealed by Baseline Revision
55 - Standard Threshold Shift (STS) Repealed by Baseline Revision
57 - Recordable/reportable pending receipt of retest
58 - Recordable/reportable pending receipt of valid retest
59 - Recordable/reportable pending receipt of workplace noise exposure levels for this employee
60 - Recordable/reportable pending earwax removal and retest for this employee
61 - Recordable/reportable pending receipt of historical hearing test data for this employee
62 - Recordable Shift - Logged
63 - Recordable Shift - Did Not Log
*/
INSERT INTO #TBL_FINDINGS
	SELECT  MR.EMPLOYEE_ID
			, RF.INT_TEST_DT
			, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
			, MR.Type_ID
			, MRT.Review_Type_Name
			, MIN(MR.Hearing_Ears_Affected) AS Hearing_Ears_Affected
	FROM dbo.EXM_MedicalReviewIssues MR
		INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
		INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
		INNER JOIN
			(
				SELECT	 EMPLOYEE_ID	
						, INT_TEST_DT
						, MIN(TEST_DT) AS MIN_TEST_DT
						, MAX(TEST_DT) AS MAX_TEST_DT
				FROM
				(
					SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, INT_TEST_DT AS TEST_DT
					FROM #TBL_INITIAL
					UNION ALL
					SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, VT_TEST_DT AS TEST_DT
					FROM #TBL_VAL
					UNION ALL
					SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, RT_TEST_DT AS TEST_DT
					FROM #TBL_RETEST
				) T
				GROUP BY EMPLOYEE_ID
						, INT_TEST_DT
			) RF ON MR.EMPLOYEE_ID = RF.EMPLOYEE_ID
				AND MR.TEST_DATE + MR.TEST_TIME >= RF.MIN_TEST_DT
				AND MR.TEST_DATE + MR.TEST_TIME <= RF.MAX_TEST_DT
	WHERE MR.review_category_id = 15
		AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 54, 57, 58, 59, 60, 61, 62, 63) 
		AND MF.REVIEW_ACTION = 2 
		AND MF.REVIEW_STATUS = 2
	GROUP BY MR.EMPLOYEE_ID
			, RF.INT_TEST_DT
			, MR.Type_ID
			, MRT.Review_Type_Name

	--SELECT * FROM #TBL_FINDINGS --where employee_id = '3870217'-- @PARM_INTERNALID

DELETE
FROM #TBL_FINDINGS
WHERE Type_ID IN (54, 55)
	AND EMPLOYEE_ID IN (SELECT A.EMPLOYEE_ID
						FROM #TBL_FINDINGS A
							LEFT OUTER JOIN
								(
									SELECT	EMPLOYEE_ID
											, MRI_TEST_DT
											, COUNT(*) CT
									FROM #TBL_FINDINGS
									GROUP BY EMPLOYEE_ID
											, MRI_TEST_DT
									HAVING COUNT(*) > 1
								) B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
									AND B.MRI_TEST_DT = A.MRI_TEST_DT
							LEFT OUTER JOIN
								(
									SELECT	EMPLOYEE_ID
											, MRI_TEST_DT
									FROM #TBL_FINDINGS
									WHERE Type_ID IN (54, 55)
								) C ON C.EMPLOYEE_ID = A.EMPLOYEE_ID
									AND C.MRI_TEST_DT = A.MRI_TEST_DT
							LEFT OUTER JOIN
								(
									SELECT	EMPLOYEE_ID
											, MRI_TEST_DT
									FROM #TBL_FINDINGS
									WHERE Type_ID NOT IN (54, 55)
								) D ON D.EMPLOYEE_ID = A.EMPLOYEE_ID
									AND D.MRI_TEST_DT = A.MRI_TEST_DT
						WHERE COALESCE(B.CT, 0) > 1
							AND C.EMPLOYEE_ID IS NOT NULL
							AND D.EMPLOYEE_ID IS NOT NULL)


-- If there are any tests where Medical Review_Type_ID IN (55) on the same ear as the shift, delete tests and not show on report
DELETE 
FROM #TBL_INITIAL
WHERE EMPLOYEE_ID IN 
	(
		SELECT T.EMPLOYEE_ID
		FROM #TBL_FINDINGS T
			INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = T.EMPLOYEE_ID
														AND MRI.TEST_DATE + MRI.TEST_TIME = T.MRI_TEST_DT
														AND MRI.Hearing_Ears_Affected = T.Hearing_Ears_Affected
			INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
		WHERE MRI.Review_Category_ID = 15
			AND MRI.TYPE_ID = 55
			AND MRF.REVIEW_ACTION = 2 
			AND MRF.REVIEW_STATUS = 2
	)

--=============================================================================================================================================================================================
-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
INSERT INTO #TBL_RB_FLAG
	SELECT	RB.EMPLOYEE_ID
			, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA') 
							OR (RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
					OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA') 
							OR (RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG
			, SUM(CASE WHEN ((((RB.Left_10dB_Baseline = 'RB'  AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
					AND ((((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
						OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
				THEN 1 ELSE 0 END) AS RB_FLAG_BOTH
			, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
					OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG_LEFT
			, SUM(CASE WHEN (((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
					OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG_RIGHT
	FROM
	(
		SELECT	EH.EMPLOYEE_ID
				, EH.TEST_DATE + EH.TEST_TIME AS TEST_DATE_TIME
				, EH.Left_10dB_Baseline
				, EH.Left_10dB_Baseline_Age_Corr
				, EH.Left_25dB_Baseline
				, EH.Left_25dB_Baseline_Age_Corr
				, EH.Right_10dB_Baseline
				, EH.Right_10dB_Baseline_Age_Corr
				, EH.Right_25dB_Baseline
				, EH.Right_25dB_Baseline_Age_Corr
				, EH.Age_Correction_Applied
				, S.MIN_TEST_DATE_TIME
				, S.MAX_TEST_DATE_TIME
		FROM dbo.EXM_HEARING EH
			INNER JOIN
				(
					SELECT	EMPLOYEE_ID
							, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
							, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
					FROM
					(
						SELECT	EMPLOYEE_ID		
								, INT_TEST_DT AS TEST_DATE_TIME
						FROM #TBL_INITIAL
						UNION ALL 
						SELECT	EMPLOYEE_ID		
								, VT_TEST_DT  AS TEST_DATE_TIME
						FROM #TBL_VAL
						UNION ALL 
						SELECT	EMPLOYEE_ID		
								, RT_TEST_DT AS TEST_DATE_TIME
						FROM #TBL_RETEST
					) T
					GROUP BY EMPLOYEE_ID
				) S ON S.EMPLOYEE_ID = EH.EMPLOYEE_ID
		WHERE (EH.TEST_DATE + EH.TEST_TIME >= S.MIN_TEST_DATE_TIME
			AND EH.TEST_DATE + EH.TEST_TIME <= S.MAX_TEST_DATE_TIME)
			AND (EH.Left_10dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Left_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Left_25dB_BL_Revision_Reason 	= 'SHIFT'
				OR EH.Left_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Right_10dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Right_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Right_25dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Right_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT')
	) RB
		INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
	GROUP BY RB.EMPLOYEE_ID

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = @PARM_INTERNALID
--=============================================================================================================================================================================================
-- Build data for report
--=============================================================================================================================================================================================
/*
	1 =	Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relatedness Evaluation (WRE)
	2 = Enter/Keep On OSHA Log - Recordable Pending Retest
	3 = Enter/Keep On OSHA Log - Recordable Pending Additional Information
	4 = Retest recommended (best practice) - STS Only
*/

INSERT INTO #TBL_SFUR
	SELECT	EMPLOYEE_ID
			, INT_TEST_DT
				+ CASE	WHEN VT_TEST_DT IS NOT NULL THEN CHAR(10) + VT_TEST_DT ELSE '' END
				+ CASE	WHEN RT_TEST_DT IS NOT NULL THEN CHAR(10) + RT_TEST_DT ELSE '' END AS TEST_DATES
			, REPLACE(REPLACE(CASE WHEN (Type_ID = 54 AND (RT_RESULT_SHORT <> 'REC' OR RT_RESULT_SHORT IS NULL))
					OR (Type_ID NOT IN (0, 54) AND (RT_RESULT_SHORT = 'REC' OR RT_RESULT_SHORT IS NULL))
					OR ((Type_ID IN (49, 57, 58, 59, 60, 61) AND RT_RESULT_SHORT = 'REC_REP') AND CONVERT(DATE, RT_TEST_DT) = CONVERT(DATE, MRI_TEST_DT)) THEN REVIEW_STATUS
				WHEN RT_TEST_DT IS NULL OR RT_TEST_DT = 'N/A' THEN VT_STATUS
				ELSE RT_STATUS END, CHAR(10), ''), CHAR(13), '') AS FINAL_REVIEW_STATUS
	FROM
	(
		SELECT	DISTINCT EMPLOYEE_ID
				, CONVERT(VARCHAR(10), INT_TEST_DT, 101) + ' (I)' AS INT_TEST_DT
				, CONVERT(VARCHAR(10), VT_TEST_DT, 101) + ' (V)'	AS VT_TEST_DT
				, CONVERT(VARCHAR(10), RT_TEST_DT, 101) + ' (R)'	AS RT_TEST_DT
				, MRI_TEST_DT
				--=========================================================================================================================
				-- Validation Tests
				--=========================================================================================================================
				-- STS Only
				, CASE	WHEN VT_RESULT_SHORT = 'STS_REP'	-- New Simplify Shift Followup Verbiage
						THEN 'STS Only - Repealed By Validation' + CHAR(10) + CHAR(13) + '*All Actions Completed'	
			
					WHEN VT_RESULT_SHORT = 'STS' -- New Simplify Shift Followup Verbiage
						THEN 'Retest recommended (best practice) - STS Only - ' +
							CASE WHEN (VT_L_STS = 1 AND VT_L_PR = 0 AND VT_R_STS = 1 AND VT_R_PR = 0) 
									OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL)
									OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
									THEN 'Both Ears'
								WHEN (VT_L_STS = 1 AND VT_L_PR = 0) 
									OR (INT_L_STS = 1 AND INT_L_PR = 0 AND VT_TEST_DT IS NULL) 
									OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
									THEN 'Left Ear' 
								WHEN (VT_R_STS = 1 AND VT_R_PR = 0) 
									OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL) 
									OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
									THEN 'Right Ear' 
							END
						--+ Char(13) + Char(10) + '*Retest Using Form - Retest and Makeup Card' 
						--+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'

				-- Recordable
					WHEN VT_RESULT_SHORT = 'REC_REP' THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Repealed Reportable Shift *All Actions Completed' 
							ELSE 'Line-out - Repealed Recordable Shift *All Actions Completed' END

					WHEN VT_RESULT_SHORT = 'REC' THEN -- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Retest Needed - Reportable - ' 
							ELSE 'Enter/Keep On OSHA Log - Recordable Pending Retest - ' END +

							CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL) 
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								THEN 'Both Ears'
								WHEN VT_L_PR = 1
									OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) 
									OR (INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) 
								THEN 'Left Ear' 
								WHEN VT_R_PR = 1
									OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) 
									OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) 
								THEN 'Right Ear' 
							END
						--+ Char(13) + Char(10) + '*Retest using Form - Retest and Makeup Card' 
						--+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'
					END AS VT_STATUS

				--=========================================================================================================================
				, RT_RESULT_SHORT

				--=========================================================================================================================
				-- Retest Tests
				--=========================================================================================================================
				-- STS Only
				, CASE	WHEN RT_RESULT_SHORT = 'STS_REP'	-- New Simplify Shift Followup Verbiage
						THEN 'STS Only - Repealed By Retest *All Actions Completed' 

					WHEN RT_RESULT_SHORT = 'STS'	-- New Simplify Shift Followup Verbiage
						THEN 'STS Only - Confirmed By Retest - ' +
							CASE WHEN ((RT_L_STS = 1 AND RT_L_PR = 0) AND (RT_R_STS = 1 AND RT_R_PR = 0))
									OR (((VT_L_STS = 1 AND VT_L_PR = 0) AND (VT_R_STS = 1 AND VT_R_PR = 0)) AND ((RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
									OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
									OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								THEN 'Both Ears' 
								WHEN (RT_L_STS = 1 AND RT_L_PR = 0)
									OR ((VT_L_STS = 1 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
									OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
									OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								THEN 'Left Ear' 
								WHEN (RT_R_STS = 1 AND RT_R_PR = 0)
									OR ((VT_R_STS = 1 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
									OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
									OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								THEN 'Right Ear' 
							END 
						+ ' *All Actions Completed'

				-- Recordable
					WHEN RT_RESULT_SHORT = 'REC_REP' THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Repealed Reportable Shift *All Actions Completed' 
							ELSE 'Line-out - Repealed Recordable Shift *All Actions Completed' END

					WHEN RT_RESULT_SHORT = 'REC' THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Work Relatedness Evaluation Needed - Reportable Confirmed By Retest - ' 
							ELSE 'Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relatedness Evaluation (WRE) - ' END + 			
						CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
								OR ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_R_PR = 1)
								OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND RT_TEST_DT IS NULL)
								OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND RT_TEST_DT IS NULL)
								OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Both Ears' 
							WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
								OR (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
								OR ((VT_L_PR = 1  ) AND RT_TEST_DT IS NULL)
								OR ((VT_L_PR = 1  ) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_TEST_DT IS NULL)
								OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_PR = 1 ) AND VT_L_PR = 1 AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
							THEN 'Left Ear' 
							WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
								OR (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
								OR ((VT_R_PR = 1  ) AND RT_TEST_DT IS NULL)
								OR ((VT_R_PR = 1  ) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND RT_TEST_DT IS NULL)
								OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_PR = 1 ) AND VT_R_PR = 1 AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Right Ear' 
						END 
				END AS RT_STATUS

				-- Set Type_ID to 0 if 'Recordable - Repealed By Retest' but there is a MRI with Employer Notification set To Complete so report can display the correct status
				, CASE WHEN RT_RESULT_SHORT = 'REC_REP' AND Type_ID NOT IN (54, 57, 58, 59, 60, 61) THEN 0 ELSE COALESCE(Type_ID, 0) END AS Type_ID
				, CASE	WHEN Review_Name IS NOT NULL THEN
					CASE WHEN Type_ID IN (32, 39, 47)	THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Not Work Related - Reportable Shift Determined By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
								ELSE 'Line-out - Recordable Shift Determined Not Work Related By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' END	
				
						WHEN Type_ID IN (34) THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Not Work Related - Reportable Shift Determined By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
								ELSE 'Line-out - Recordable Shift Determined Not Work Related By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

						WHEN Type_ID IN (48, 53) THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Complete MSHA Form 7000-1 - Work Relatedness Could Not Be Ruled Out - ' 
								ELSE 'Enter/Keep On OSHA Log - Work Relatedness Could Not Be Ruled Out - ' END + 
								+ Hearing_Ears_Affected 
								+ CASE WHEN Hearing_Ears_Affected IN ('Right', 'Left') THEN ' Ear' ELSE ' Ears' END
								+ CHAR(10) + CHAR(13) +  '*All Actions Completed'

						WHEN Type_ID IN (49, 57, 58, 59, 60, 61) THEN 
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN Review_Name + ' - ' 
								ELSE 'Enter/Keep On OSHA Log - ' + Review_Name END + ' - ' + Hearing_Ears_Affected 
								+ CASE WHEN Hearing_Ears_Affected IN ('Right', 'Left') THEN ' Ear' ELSE ' Ears' END

						WHEN Type_ID IN (62) THEN 'Enter/Keep on OSHA Log – PLHCP review declined'
								+ CHAR(10) + CHAR(13) + '*All Actions Completed'	

						WHEN Type_ID IN (63) THEN 'Recordable Shift Not Logged – PLHCP review declined.'
								+ CHAR(10) + CHAR(13) + '*All Actions Completed'	
					
						WHEN TYPE_ID = 54 AND (RT_RESULT_SHORT <> 'REC' OR RT_RESULT_SHORT IS NULL) 
								THEN 'Line-out - Recordable Shift Repealed by Baseline Revision - ' + Hearing_Ears_Affected
								+ CHAR(10) + CHAR(13) + '*All Actions Completed'
					END END AS REVIEW_STATUS
				, CASE WHEN (VT_RESULT_SHORT IN ('STS', 'REC') AND RT_RESULT_SHORT IS NULL) AND COALESCE(Type_ID, 0) NOT IN (32, 34, 39, 47, 49, 57, 58, 59, 60, 61, 62, 63) THEN 1 ELSE 0 END AS PENDING_RETEST
				, CASE WHEN RT_RESULT_SHORT = 'REC' AND COALESCE(Type_ID, 0) NOT IN (32, 34, 39, 47, 49, 57, 58, 59, 60, 61, 62, 63) AND QUEST_DATE IS NULL THEN 1 ELSE 0 END AS QUEST_RESULT_CT
				, CASE WHEN COALESCE(Type_ID, 0) IN (49, 57, 58, 59, 60, 61) THEN 1 ELSE 0 END AS ADDITIONAL_RESULT_CT
		FROM
		(
			SELECT	IT.EMPLOYEE_ID
					, IT.REG_AGENCY
					, IT.INT_SOURCE
					, IT.INT_TEST_TYPE
					, IT.INT_TEST_DT	
					, IT.INT_L_STS
					, IT.INT_R_STS
					, IT.INT_L_PR
					, IT.INT_R_PR
					, VT.VT_SOURCE
					, VT.VT_TEST_TYPE
					, VT.VT_TEST_DT
					, VT.VT_L_STS
					, VT.VT_R_STS
					, VT.VT_L_PR
					, VT.VT_R_PR
					, RT.RT_SOURCE
					, RT.RT_TEST_TYPE
					, RT.RT_TEST_DT
					, RT.RT_L_STS
					, RT.RT_R_STS
					, RT.RT_L_PR
					, RT.RT_R_PR
					, F.Type_ID
					, F.Review_Name
					, F.Hearing_Ears_Affected
					, EVAL.QUEST_DATE
					, COALESCE(RB.RB_FLAG, 0) AS RB_FLAG
					, COALESCE(RB.RB_FLAG_BOTH, 0) AS RB_FLAG_BOTH
					, COALESCE(RB.RB_FLAG_LEFT, 0) AS RB_FLAG_LEFT
					, COALESCE(RB.RB_FLAG_RIGHT, 0) AS RB_FLAG_RIGHT

					, CASE -- 'STS Only - Repealed By Validation'
						WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
								AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'STS_REP'

						-- 'STS Only - Confirmed By Validation'
						-- 'STS Only - Test Not Done By Examinetics'
						-- 'STS Only - Validation Not Conducted'
						WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT'))
							THEN 'STS'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'REC_REP'
				
						-- 'Recordable - Confirmed By Validation'
						-- 'Recordable - Test Not Done By Examinetics'
						-- 'Recordable - Validation Not Conducted'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') )
							THEN 'REC'
						END AS VT_RESULT_SHORT

					, CASE --'STS Only - Repealed By Validation'
						WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
								AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'STS Only - Repealed By Validation'

						-- 'STS Only - Confirmed By Validation'
						WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
							THEN 'STS Only - Confirmed By Validation'

						--'STS Only - Test Not Done By Examinetics'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT')
							THEN 'STS Only - Test Not Done By Examinetics'

						-- 'STS Only - Validation Not Conducted'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT')
							THEN 'STS Only - Validation Not Conducted'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'Recordable - Repealed By Validation'
				
						-- 'Recordable - Confirmed By Validation'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Recordable - Confirmed By Validation'

						-- 'Recordable - Test Not Done By Examinetics'
						WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
							THEN 'Recordable - Test Not Done By Examinetics'
	
						-- 'Recordable - Validation Not Conducted'
						WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
							THEN 'Recordable - Validation Not Conducted' 
						END AS VT_RESULT
			
					, CASE -- 'STS Only - Repealed By Retest'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'STS_REP' 

						-- 'STS Only - Confirmed By Retest'
						WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
								OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
							THEN 'STS'

						-- 'Recordable - Repealed By Retest'
						WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
							THEN 'REC_REP'

						-- 'Recordable - Confirmed By Retest'
						WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
								OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
								OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
							THEN 'REC'

						-- 'Not Needed'
						WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'NA'
						END AS RT_RESULT_SHORT

					, CASE -- 'STS Only - Repealed By Retest'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'STS Only - Repealed By Retest' 

						-- 'STS Only - Confirmed By Retest'
						WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
							OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
							THEN 'STS Only - Confirmed By Retest'

					  -- 'Recordable - Repealed By Retest'
						WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
								OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
							THEN 'Recordable - Repealed By Retest'

						-- 'Recordable - Confirmed By Retest'
						WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
								OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
								OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
							THEN 'Recordable - Confirmed By Retest'

						-- 'Not Needed'
						WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							THEN 'Not Needed'
							END AS RT_RESULT

				  , F.MRI_TEST_DT
			  FROM #TBL_INITIAL IT
					LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND VT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND RT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND F.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
					LEFT OUTER JOIN
						(
							SELECT EX.EMPLOYEE_ID
								, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
							FROM dbo.EXM_Hearing EX
								INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
							WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
							GROUP BY EX.EMPLOYEE_ID
						) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
		) FINAL
	) X
	WHERE PENDING_RETEST + QUEST_RESULT_CT + ADDITIONAL_RESULT_CT > 0 
		AND Type_ID NOT IN (48, 53)

SELECT	T.EMPLOYEE_ID			
		, T.USE_ID			
		, T.USE_ID_VALUE		
		, T.LNF_NAME			
		, T.ORG2_ID			
		, T.ORG2_NAME			
		, T.ORG9_ID			
		, T.ORG9_NAME
		, T.JOB
		, T.[CLEARANCE]		
		, T.[CLEARANCE_RESULTS]		
		, T.[CVISIT]			
		, T.[RESPFIT]			
		, T.[RESPFIT_RESULTS]			
		, T.[SPIROMETRY]		
		, T.[SPIROMETRY_RESULTS]		
		, T.[QUESTIONNAIRE]	
		, CASE WHEN S.TEST_DATES IS NOT NULL THEN S.TEST_DATES ELSE T.[HEARING] END AS [HEARING]
		, S.FINAL_REVIEW_STATUS
FROM #TBL_FINAL T
	LEFT OUTER JOIN #TBL_SFUR S ON S.EMPLOYEE_ID = T.EMPLOYEE_ID
