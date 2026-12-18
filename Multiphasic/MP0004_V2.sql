--SELECT * FROM dbo.EXM_Clearance WHERE Employee_ID = '19382217'

DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_GROUP			VARCHAR(20)

SET @PARM_CLIENTID		= '100692'
--SET @PARM_FACILITYID	= '245881'
SET @PARM_START			= '1/1/2023'
SET @PARM_STOP			= '12/31/2023'
SET @PARM_GROUP			= 'FACILITY'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID	VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
	, TEST_TYPE	VARCHAR(20)
	, TEST_DATE	DATETIME
	, Panel_ID	VARCHAR(20)
	, External_Panel_Code	VARCHAR(50)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, TEST_CATEGORY	VARCHAR(20)
	, TEST_DATE		DATETIME
	, TEST_RESULTS	NVARCHAR(800)
	, Panel_ID		VARCHAR(20)
	, External_Panel_Code	VARCHAR(50)
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT EMPLOYEE_ID, ORG2_ID, ORG9_ID, TEST_TYPE, TEST_DATE, Panel_ID, External_Panel_Code
	FROM
	(
		SELECT	P.EMPLOYEE_ID, P.ORG2_ID, P.ORG9_ID, P1.WO_No, P1.BATCH_ID, P1.TEST_TYPE, P1.TEST_DATE, EE.Panel_ID, PID.External_Panel_Code
		FROM dbo.PERSONNEL P
			INNER JOIN
				(
					SELECT	'BLOOD' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.BLOODSAMPLE X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'CLEARANCE 'AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.EXM_Clearance X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE Status <> 'CLOSED'

					--UNION ALL
					--SELECT	'CVISIT' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.VISIT_DATE AS TEST_DATE
					--FROM dbo.CVISIT X 
					--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	CASE	EO.option_id
									WHEN '1200' THEN 'VMC_2363'
									WHEN '1201' THEN 'VMC_1957' 
									ELSE 'CVISIT' END AS TEST_TYPE
							, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.VISIT_DATE AS TEST_DATE
					FROM dbo.CVISIT X 
						LEFT OUTER JOIN EXM_OptionsXref EO ON EO.EMPLOYEE_ID = X.EMPLOYEE_ID
													AND EO.TEST_DATE = X.VISIT_DATE
													AND EO.TEST_TIME = X.VISIT_TIME
													AND EO.option_type = 'QCS_CVISIT'
													AND EO.option_id IN ('1200', '1201')
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID


					UNION ALL
					SELECT	'ECG' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.ECG X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'HEARING' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.HEARING X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'ILOX' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.ILOX X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'IMMUNIZATION' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.IMMUNIZATION_DATE AS TEST_DATE
					FROM dbo.IMMUNIZATION X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'QUESTIONNAIRE' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.APPLY_DATE AS TEST_DATE
					FROM dbo.QUESTIONNAIRE X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE CHARINDEX('OnClear', B.Source_Detail) = 0

					UNION ALL
					SELECT	'RESPFIT' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.START_DATE AS TEST_DATE
					FROM dbo.RESPFIT X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
						INNER JOIN dbo.PPE ON PPE.PPE_ID = X.PPE_ID

					UNION ALL
					SELECT	'SPIROMETRY' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.SPIROMETRY X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'URINE' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.URINESAMPLE X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'VISION' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.VISION X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	'XRAY' AS TEST_TYPE, X.EMPLOYEE_ID, X.ORG2_ID, X.ORG9_ID, B.WO_No, X.BATCH_ID, X.TEST_DATE
					FROM dbo.XRAY X 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				) P1 ON P1.EMPLOYEE_ID = P.EMPLOYEE_ID
			LEFT OUTER JOIN dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = P1.EMPLOYEE_ID
													AND EE.Event_ID = P1.WO_No
			LEFT OUTER JOIN dbo.EXM_PanelIDs PID ON PID.Nav_Panel_No = EE.Panel_ID COLLATE SQL_Latin1_General_CP1_CI_AS
													AND PID.Org2_ID = P1.ORG2_ID

	) T
	WHERE T.ORG2_ID = @PARM_CLIENTID
		--AND T.ORG9_ID IN (@PARM_FACILITYID)
		AND (@PARM_BATCHID IS NULL OR T.BATCH_ID = @PARM_BATCHID)
		AND (@PARM_EVENTID IS NULL OR COALESCE(WO_No, 'B' + BATCH_ID) = @PARM_EVENTID)
		AND T.TEST_DATE BETWEEN COALESCE(@PARM_START, '1/1/1900') AND COALESCE(@PARM_STOP, GETDATE())
	--GROUP BY EMPLOYEE_ID, ORG2_ID, ORG9_ID, TEST_TYPE, Panel_ID, External_Panel_Code

	--SELECT * FROM #TBL_TEMP WHERE EMPLOYEE_ID = '19445049'

INSERT INTO #TBL_FINAL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE, NULL AS TEST_RESULTS, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
	WHERE T.TEST_TYPE IN ('BLOOD', 'CVISIT', 'ECG', 'HEARING', 'URINE', 'VISION', 'XRAY','VMC_2363', 'VMC_1957')
	
	--====================================================================================================================================
	-- CLEARANCE
	--====================================================================================================================================
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, LEFT(EO.description, 4) + ' (' + COALESCE(CASE	WHEN X.Review_Category_ID = 2 AND X.Level_ID <> 8 THEN RIGHT(CL.Title, 1) 
																WHEN CHARINDEX('Cleared', CL.Title) > 0 THEN 'Clr' 
																WHEN CHARINDEX('Deferred', CL.Title) > 0 THEN 'Def' ELSE CL.Title END, 'NA') + ')' AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
		INNER JOIN dbo.EXM_Clearance X 
			INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'MED_RVW_CATEGORIES' 
										AND EO.option_id = X.Review_Category_ID
			LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = X.Review_Category_ID
										AND CL.Level_ID = X.Level_ID
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.Test_Date = T.TEST_DATE
	WHERE T.TEST_TYPE = 'CLEARANCE'

	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, 'CLEARANCE' AS TEST_CATEGORY, C.TEST_DATE
			, LEFT(EO.description, 4) + ' (' + COALESCE(CASE	WHEN C.Review_Category_ID = 2 AND C.Level_ID <> 8 THEN RIGHT(CL.Title, 1) 
																WHEN CHARINDEX('Cleared', CL.Title) > 0 THEN 'Clr' 
																WHEN CHARINDEX('Deferred', CL.Title) > 0 THEN 'Def' ELSE CL.Title END, 'NA') + ')' 
											+ CASE WHEN B.Source_Type = 'ONLINE' AND CHARINDEX('OnClear', B.Source_Detail) > 0 THEN ' (OnClear)' ELSE '' END AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM 
	(
		SELECT DISTINCT EMPLOYEE_ID, ORG2_ID, ORG9_ID, Panel_ID, External_Panel_Code
		FROM #TBL_TEMP
		WHERE EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_TEMP WHERE TEST_TYPE = 'CLEARANCE')
	) T 
		INNER JOIN	dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				INNER JOIN
					(
						SELECT EMPLOYEE_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
						FROM dbo.EXM_Clearance
						GROUP BY Employee_ID
					) M ON M.Employee_ID = C.Employee_ID
						AND M.MAX_TEST_DATE = C.Test_Date
				INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'MED_RVW_CATEGORIES' 
											AND EO.option_id = C.Review_Category_ID
				LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
			ON C.EMPLOYEE_ID = T.Employee_ID
				AND C.Review_Category_ID = 2

	
	--====================================================================================================================================
	-- ILOX
	--====================================================================================================================================
	UNION ALL	
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, CASE WHEN EO.EMPLOYEE_ID IS NOT NULL THEN '(TNP)' END AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
		INNER JOIN dbo.ILOX X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EO ON EO.EMPLOYEE_ID = X.EMPLOYEE_ID
													AND EO.TEST_DATE = X.TEST_DATE
													AND EO.TEST_TIME = X.TEST_TIME
													AND EO.table_ref = 'ILOX'
													AND EO.option_id IN ('993', '995', '1107', '1182', '1248', '1254')
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.Test_Date = T.TEST_DATE
	WHERE T.TEST_TYPE = 'ILOX'

	--====================================================================================================================================
	-- IMMUNIZATION
	--====================================================================================================================================
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, EX.DESCRIPTION + ' (' + x.RESULT + ')' AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
			INNER JOIN dbo.IMMUNIZATION X
				LEFT OUTER JOIN dbo.EXM_IMMUNIZATIONLOT EX ON EX.IMMUNIZATION_ID = X.IMMUNIZATION_ID
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.IMMUNIZATION_DATE = T.TEST_DATE
	WHERE T.TEST_TYPE = 'IMMUNIZATION'


	--====================================================================================================================================
	-- RESPFIT
	--====================================================================================================================================
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, '(' + LEFT(X.QUESTIONNAIRE_ID, 1) + ')' AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
		INNER JOIN dbo.QUESTIONNAIRE X ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.APPLY_DATE = T.TEST_DATE
	WHERE T.TEST_TYPE = 'QUESTIONNAIRE'

	--====================================================================================================================================
	-- RESPFIT
	--====================================================================================================================================
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, LEFT(PPE.T0, 3) + '|' + LEFT(PPE.T1, 4) + '|' + PPE.T2 + '|' + PPE.L0 AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
		INNER JOIN dbo.RESPFIT X
				INNER JOIN dbo.PPE ON PPE.PPE_ID = X.PPE_ID
			ON X.Employee_ID = T.EMPLOYEE_ID
				AND X.START_DATE = T.TEST_DATE
	WHERE T.TEST_TYPE = 'RESPFIT'
			
	--====================================================================================================================================
	-- SPIROMETRY
	--====================================================================================================================================
	UNION ALL
	SELECT	T.EMPLOYEE_ID, T.ORG2_ID, T.ORG9_ID, T.TEST_TYPE AS TEST_CATEGORY, T.TEST_DATE
			, '(' + CASE WHEN X1.FEV_TEST_RESULT >= .55 AND X1.FVC_TEST_RESULT >= .5 AND  X1.QCT_CT = 0 THEN 'P' ELSE 
						CASE WHEN X1.QCT_CT > 0 THEN 'F*' ELSE 'F' END END + ')' AS TEST_RESULTS
			, Panel_ID, External_Panel_Code
	FROM #TBL_TEMP T 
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
				AND X.TEST_DATE = T.TEST_DATE
	WHERE T.TEST_TYPE = 'SPIROMETRY'

--	SELECT * FROM #TBL_FINAL WHERE EMPLOYEE_ID = '15154986'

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
		, O9.ClientCode AS WorkGroupCode
		, TD.DESCRIPTION AS DEPARTMENT
		--, X.Panel_ID
		, X.External_Panel_Code
		, X.[BLOOD]
		, X.[CLEARANCE]
		, X.[CVISIT]
		, X.[ECG]
		, X.[HEARING]
		, X.[ILOX]
		, X.[IMMUNIZATION]
		, X.[QUESTIONNAIRE]
		, X.[RESPFIT]
		, X.[SPIROMETRY]
		, X.[URINE]
		, X.[VISION]
		, X.[XRAY]
		, X.[VMC_2363]
		, X.[VMC_1957]
FROM
(
	SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			--, Panel_ID
			, External_Panel_Code
			, [BLOOD]
			, [CLEARANCE]
			, [CVISIT]
			, [ECG]
			, [HEARING]
			, [ILOX]
			, [IMMUNIZATION]
			, [QUESTIONNAIRE]
			, [RESPFIT]
			, [SPIROMETRY]
			, [URINE]
			, [VISION]
			, [XRAY]
			, [VMC_2363]
			, [VMC_1957]
	FROM
	(		
		SELECT	F.EMPLOYEE_ID
				, F.ORG2_ID
				, F.ORG9_ID
				, F.TEST_CATEGORY
				, STUFF((	SELECT DISTINCT CHAR(10) + CONVERT(VARCHAR(10), TEST_DATE, 101) 
								+ CASE WHEN TEST_RESULTS IS NULL THEN '' ELSE CHAR(10) + TEST_RESULTS END
							FROM #TBL_FINAL 
							WHERE EMPLOYEE_ID = F.EMPLOYEE_ID
									AND TEST_CATEGORY = F.TEST_CATEGORY
								FOR XML PATH('')),1,1,'') AS TEST_RESULTS
				--, MAX(F.Panel_ID) AS Panel_ID
				, MAX(F.External_Panel_Code) AS External_Panel_Code
		FROM #TBL_FINAL F
		GROUP BY F.EMPLOYEE_ID
				, F.ORG2_ID
				, F.ORG9_ID
				, F.TEST_CATEGORY
	) T1
		PIVOT
			(
				MAX(TEST_RESULTS) FOR TEST_CATEGORY IN ([BLOOD], [CLEARANCE], [CVISIT], [ECG], [HEARING], [ILOX], [IMMUNIZATION], [QUESTIONNAIRE], [RESPFIT], [SPIROMETRY], [URINE], [VISION], [XRAY], [VMC_2363], [VMC_1957])
			) P
) X
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = X.ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = X.ORG9_ID
	LEFT JOIN dbo.PERSTASK PT 
			LEFT JOIN dbo.TASKDEF AS TD ON TD.TASK_ID = PT.TASK_ID
		ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
			AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
				OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)
--WHERE X.EMPLOYEE_ID = '19506956'
ORDER BY P.LAST_NAME + COALESCE(', ' + P.FIRST_NAME, '') + COALESCE(' ' + P.NICKNAME, '')


