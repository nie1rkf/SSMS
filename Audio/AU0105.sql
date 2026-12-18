
DECLARE	@PARM_CLIENTID		VARCHAR(12)
DECLARE	@PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE	@PARM_START			DATETIME
DECLARE	@PARM_STOP			DATETIME
DECLARE	@PARM_AGE_CORR		VARCHAR(12)
DECLARE	@PARM_BASELINE		VARCHAR(5)
DECLARE @PARM_REVISION		VARCHAR(12)
DECLARE	@PARM_GROUP			VARCHAR(30)
DECLARE @PARM_EMPLOYSTATUS	VARCHAR(12)

SET	@PARM_CLIENTID		= '110525'
SET @PARM_FACILITYID	= '212666'
SET @PARM_ONE_FACILITY	= '99999'		
SET @PARM_START			= '1/1/2020'
SET @PARM_STOP			= '12/31/2020'
SET	@PARM_AGE_CORR		= 'BYRULE'
SET	@PARM_BASELINE		= '10'
--SET @PARM_REVISION	= 'S'
--SET @PARM_GROUP		= 'FACILITY'
SET @PARM_EMPLOYSTATUS	= 'Active'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID									VARCHAR(25)
	, USE_ID									VARCHAR(20)
	, USE_ID_VALUE								VARCHAR(25)
	, LNF_NAME									VARCHAR(250)
	, ORG2_ID									VARCHAR(12)
	, ORG2_NAME									VARCHAR(50)
	, ORG9_ID									VARCHAR(12)
	, ORG9_NAME									VARCHAR(50)
	, POS_ID									VARCHAR(12)
	, DEPT_ID									VARCHAR(12)
	, CRAFT_ID									VARCHAR(12)
	, POS_DESCRIPTION							VARCHAR(50)
	, TASK_DESCRIPTION							VARCHAR(50)
	, JOB_DESCRIPTION							VARCHAR(50)
	, GROUP_OPTION								VARCHAR(50)
	, START_DATE								DATETIME
	, END_DATE									DATETIME
	, EVENT_ID									VARCHAR(20)
	, BATCH_ID									VARCHAR(20)
	, TEST_DATETIME								DATETIME
	, Left_10dB_BL_Revision_Date				DATETIME
	, Left_10dB_BL_Revision_Date_Age_Corr		DATETIME
	, Left_25dB_BL_Revision_Date				DATETIME
	, Left_25dB_BL_Revision_Date_Age_Corr		DATETIME
	, L_B_Rev_To								DATETIME
	, L_B										VARCHAR(10)
	, L_B_Rev_On								DATETIME
	, L_B_Rev_Reason							VARCHAR(200)
	, L_B_Rev_Name								VARCHAR(50)
	, Right_10dB_BL_Revision_Date				DATETIME
	, Right_10dB_BL_Revision_Date_Age_Corr		DATETIME
	, Right_25dB_BL_Revision_Date				DATETIME
	, Right_25dB_BL_Revision_Date_Age_Corr		DATETIME
	, R_B_Rev_To								DATETIME
	, R_B										VARCHAR(10)
	, R_B_Rev_On								DATETIME
	, R_B_Rev_Reason							VARCHAR(200)
	, R_B_Rev_Name								VARCHAR(50)
	, Age_Correction_Applied					INT
	, Left_10dB_BL_DateTime						DATETIME
	, Left_25dB_BL_DateTime						DATETIME
	, Right_10dB_BL_DateTime					DATETIME
	, Right_25dB_BL_DateTime					DATETIME
	, L_B_Prior									DATETIME
	, R_B_Prior									DATETIME
)

INSERT INTO #TBL_FINAL
	SELECT	T.EMPLOYEE_ID
			, T.USE_ID
			, T.USE_ID_VALUE
			, T.LNF_NAME
			, T.ORG2_ID
			, T.ORG2_NAME
			, T.ORG9_ID
			, T.ORG9_NAME
			, T.POS_ID
			, T.DEPT_ID
			, T.CRAFT_ID
			, PP.DESCRIPTION AS POS_DESCRIPTION
			, PT.DESCRIPTION AS TASK_DESCRIPTION
			, PJ.DESCRIPTION AS JOB_DESCRIPTION
			, CASE WHEN @PARM_GROUP = 'FACILITY' THEN T.ORG9_NAME
				WHEN @PARM_GROUP = 'POSITION' THEN COALESCE(PP.DESCRIPTION, T.POS_ID)
				WHEN @PARM_GROUP = 'DEPARTMENT' THEN COALESCE(PT.DESCRIPTION, T.DEPT_ID)
				WHEN @PARM_GROUP = 'CRAFT' THEN COALESCE(PJ.DESCRIPTION, T.CRAFT_ID) ELSE NULL END AS GROUP_OPTION
			, @PARM_START AS START_DATE
			, @PARM_STOP AS END_DATE
			, T.EVENT_ID
			, T.BATCH_ID
			, T.TEST_DATETIME

			, T.Left_10dB_BL_Revision_Date			
			, T.Left_10dB_BL_Revision_Date_Age_Corr
			, T.Left_25dB_BL_Revision_Date
			, T.Left_25dB_BL_Revision_Date_Age_Corr
			, T.L_B_Rev_To
			, T.L_B
			, T.L_B_Rev_On
			, T.L_B_Rev_Reason
			, T.L_B_Rev_Name

			, T.Right_10dB_BL_Revision_Date
			, T.Right_10dB_BL_Revision_Date_Age_Corr
			, T.Right_25dB_BL_Revision_Date
			, T.Right_25dB_BL_Revision_Date_Age_Corr
			, T.R_B_Rev_To
			, T.R_B
			, T.R_B_Rev_On
			, T.R_B_Rev_Reason
			, T.R_B_Rev_Name

			, T.Age_Correction_Applied

			, Left_10dB_BL_DateTime
			, Left_25dB_BL_DateTime
			, Right_10dB_BL_DateTime
			, Right_25dB_BL_DateTime

			, NULL AS L_B_Prior
			, NULL AS R_B_Prior
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, O2.USE_ID
				, CASE WHEN O2.USE_ID = 'EID' THEN P.SECOND_ID
					WHEN O2.USE_ID = 'GID' THEN P.SOCIAL_ID	
					WHEN O2.USE_ID = 'NONE' THEN ''
					ELSE H.EMPLOYEE_ID END AS USE_ID_VALUE
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, CASE WHEN @PARM_GROUP = 'POSITION' THEN (SELECT POSITION_ID FROM dbo.uf_EXM_ParticipantPosition(H.EMPLOYEE_ID, H.TEST_DATE)) ELSE NULL END AS POS_ID
				, CASE WHEN @PARM_GROUP = 'DEPARTMENT' THEN (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(H.EMPLOYEE_ID, H.TEST_DATE)) ELSE NULL END AS DEPT_ID
				, CASE WHEN @PARM_GROUP = 'CRAFT' THEN (SELECT JOB_ID FROM dbo.uf_EXM_ParticipantCraft(H.EMPLOYEE_ID, H.TEST_DATE)) ELSE NULL END AS CRAFT_ID
				, H.ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, H.ORG9_ID
				, O9.ORG_NAME AS ORG9_NAME
				, COALESCE(B.WO_No, 'B' + H.BATCH_ID) AS EVENT_ID
				, H.BATCH_ID
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
				
				-- LEFT ear values
				, EX.Left_10dB_BL_Revision_Date			
				, EX.Left_10dB_BL_Revision_Date_Age_Corr
				, EX.Left_25dB_BL_Revision_Date
				, EX.Left_25dB_BL_Revision_Date_Age_Corr
				, H.TEST_DATE + H.TEST_TIME AS L_B_Rev_To
				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10db_Baseline_Age_Corr ELSE EX.Left_25db_Baseline_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10db_Baseline ELSE EX.Left_25db_Baseline END END AS L_B
			
				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Date_Age_Corr ELSE EX.Left_25dB_BL_Revision_Date_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Date ELSE EX.Left_25dB_BL_Revision_Date END END AS L_B_Rev_On
			
				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Reason_Age_Corr ELSE EX.Left_25dB_BL_Revision_Reason_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Reason ELSE EX.Left_25dB_BL_Revision_Reason END END AS L_B_Rev_Reason
			
				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Name_Age_Corr ELSE EX.Left_25dB_BL_Revision_Name_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Left_10dB_BL_Revision_Name ELSE EX.Left_25dB_BL_Revision_Name END END AS L_B_Rev_Name

				-- RIGHT ear values
				, EX.Right_10dB_BL_Revision_Date
				, EX.Right_10dB_BL_Revision_Date_Age_Corr
				, EX.Right_25dB_BL_Revision_Date
				, EX.Right_25dB_BL_Revision_Date_Age_Corr
				, H.TEST_DATE + H.TEST_TIME AS R_B_Rev_To
				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10db_Baseline_Age_Corr ELSE EX.Right_25db_Baseline_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10db_Baseline ELSE EX.Right_25db_Baseline END END AS R_B

				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Date_Age_Corr ELSE EX.Right_25dB_BL_Revision_Date_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Date ELSE EX.Right_25dB_BL_Revision_Date END END AS R_B_Rev_On

				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Reason_Age_Corr ELSE EX.Right_25dB_BL_Revision_Reason_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Reason ELSE EX.Right_25dB_BL_Revision_Reason END END AS R_B_Rev_Reason

				, CASE WHEN (COALESCE(EX.Age_Correction_Applied, 0) = 1 AND @PARM_AGE_CORR = 'BYRULE') OR @PARM_AGE_CORR = 'YES' THEN 
					CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Name_Age_Corr ELSE EX.Right_25dB_BL_Revision_Name_Age_Corr END
					ELSE CASE WHEN @PARM_BASELINE = '10' THEN EX.Right_10dB_BL_Revision_Name ELSE EX.Right_25dB_BL_Revision_Name END END AS R_B_Rev_Name

				, COALESCE(EX.Age_Correction_Applied, 0) AS Age_Correction_Applied

				, EX.Left_10dB_BL_DateTime
				, EX.Left_25dB_BL_DateTime
				, EX.Right_10dB_BL_DateTime
				, EX.Right_25dB_BL_DateTime

		FROM dbo.HEARING H
			JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID 
									AND EX.TEST_DATE = H.TEST_DATE 
									AND EX.TEST_TIME = H.TEST_TIME
			JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID

		WHERE H.ORG2_ID = @PARM_CLIENTID
			--AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
			--	OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
			AND H.TEST_TYPE NOT IN ('B', 'P')
			AND ([Left_10dB_BL_Revision_Date]				BETWEEN @PARM_START AND @PARM_STOP
				OR [Left_10dB_BL_Revision_Date_Age_Corr]	BETWEEN @PARM_START AND @PARM_STOP
				OR [Left_25dB_BL_Revision_Date]				BETWEEN @PARM_START AND @PARM_STOP
				OR [Left_25dB_BL_Revision_Date_Age_Corr]	BETWEEN @PARM_START AND @PARM_STOP
				OR [Right_10dB_BL_Revision_Date]			BETWEEN @PARM_START AND @PARM_STOP
				OR [Right_10dB_BL_Revision_Date_Age_Corr]	BETWEEN @PARM_START AND @PARM_STOP
				OR [Right_25dB_BL_Revision_Date]			BETWEEN @PARM_START AND @PARM_STOP
				OR [Right_25dB_BL_Revision_Date_Age_Corr]	BETWEEN @PARM_START AND @PARM_STOP)
			AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYSTATUS OR @PARM_EMPLOYSTATUS IS NULL)
	) T
		LEFT OUTER JOIN dbo.POSITIONDEF PP ON PP.POSITION_ID = T.POS_ID
		LEFT OUTER JOIN dbo.TASKDEF PT ON PT.TASK_ID = T.DEPT_ID
		LEFT OUTER JOIN dbo.JOBDEF PJ ON PP.JOB_ID = T.CRAFT_ID
	WHERE ROWNO = 1
		AND (L_B = 'RB' OR R_B = 'RB')
		AND (@PARM_REVISION IS NULL
			OR (@PARM_REVISION = 'S' AND (R_B_Rev_Name = 'System' OR L_B_Rev_Name = 'System'))
			OR (@PARM_REVISION = 'P' AND ((R_B_Rev_Name <> 'System' OR L_B_Rev_Name <> 'System') OR (R_B_Rev_Reason = 'Manual' OR L_B_Rev_Reason = 'Manual'))))

--SELECT * FROM @TBL_FINAL --WHERE EMPLOYEE_ID = '1023562'


-- Left Baseline Prior Date
UPDATE T
SET T.L_B_Prior = A.L_B_Prior
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	EMPLOYEE_ID
					, MAX(BL_Revision_Date) AS L_B_Prior
			FROM
			(
				SELECT	EMPLOYEE_ID
						, BL_Revision_Date
				FROM
				(
					SELECT	F.EMPLOYEE_ID
							, F.Left_10dB_BL_DateTime
							, F.Left_25dB_BL_DateTime
					FROM #TBL_FINAL F
				) EH
				UNPIVOT
				(
					BL_Revision_Date FOR Revision_Date_Category IN ([Left_10dB_BL_DateTime], [Left_25dB_BL_DateTime])
				) P
			) H
			GROUP BY H.EMPLOYEE_ID
		) A ON A.EMPLOYEE_ID = T.EMPLOYEE_ID
WHERE L_B = 'RB'		

-- Right Baseline Prior Date
UPDATE T
SET T.R_B_Prior = A.R_B_Prior
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	EMPLOYEE_ID
					, MAX(BL_Revision_Date) AS R_B_Prior
			FROM
			(
				SELECT	EMPLOYEE_ID
						, BL_Revision_Date
				FROM
				(
					SELECT	F.EMPLOYEE_ID
							, F.Right_10dB_BL_DateTime
							, F.Right_25dB_BL_DateTime
					FROM #TBL_FINAL F
				) EH
				UNPIVOT
				(
					BL_Revision_Date FOR Revision_Date_Category IN ([Right_10dB_BL_DateTime], [Right_25dB_BL_DateTime])
				) P
			) H
			GROUP BY H.EMPLOYEE_ID
		) A ON A.EMPLOYEE_ID = T.EMPLOYEE_ID
WHERE R_B = 'RB'		

SELECT * 
FROM #TBL_FINAL
--WHERE EMPLOYEE_ID = '14726430'
ORDER BY LNF_NAME