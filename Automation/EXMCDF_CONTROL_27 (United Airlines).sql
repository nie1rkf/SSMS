	DECLARE @ControlID			INT			; SET @ControlID = 27
	DECLARE @DestinationID		INT	
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)
	DECLARE @PARM_CLIENTID		VARCHAR(12)	; SET @PARM_CLIENTID = '102427'
	DECLARE @PARM_YEAR			INT			; SET @PARM_YEAR = YEAR(DATEADD(DAY, -30, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))

	SELECT	@DestinationID = Destination_ID
	FROM dbo.EXMCDF_Control
	WHERE ID = @ControlID
	--=========================================================================================================================================================================
	-- Create #TMP_CDF_CURRENT table of all records to be exported
	--=========================================================================================================================================================================
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
	DROP TABLE #TMP_CDF_CURRENT;

	--SELECT	COALESCE(DIVISION_ID, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR, TEST_YEAR), '') + ','
	--		+ COALESCE(EMPLOYEE_ID, '') + ','
	--		+ COALESCE(EMPLOYEE_LASTNAME, '') + ','
	--		+ COALESCE(EMPLOYEE_FIRSTNAME, '') + ','
	--		+ COALESCE(EMPLOYEE_MIDDLENAME, '') + ','
	--		+ COALESCE(EMPLOYEE_NO, '') + ','
	--		+ COALESCE(DEPARTMENT_NAME, '') + ','
	--		+ COALESCE(DEPARTMENT_NO, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR(10), DATE_OF_HIRE, 101), '') + ','
	--		+ COALESCE(JOB_NAME, '') + ','
	--		+ COALESCE(NOISE_ID, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR, LAST_TEST_DATE, 20), '') + ','
	--		+ COALESCE(LAST_TEST_TYPE, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR, ANNUAL_TEST_DATE, 20), '') + ','
	--		+ COALESCE(ANNUAL_TEST_TYPE, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR, LAST_RETEST_DATE, 20), '') + ','
	--		+ COALESCE(LAST_RETEST_TYPE, '') + ','
	--		+ COALESCE(CONVERT(VARCHAR, NUMBER_OF_RETESTS), '') + ','
	--		+ COALESCE(IMMINENT_STS_OR_RHS_LEFT, '') + ','
	--		+ COALESCE(IMMINENT_STS_OR_RHS_RIGHT, '') + ','
	--		+ COALESCE(STS_LEFT_EAR, '') + ','
	--		+ COALESCE(STS_RIGHT_EAR, '') + ','
	--		+ COALESCE(RHS_LEFT_EAR, '') + ','
	--		+ COALESCE(RHS_RIGHT_EAR, '') + ','
	--		+ COALESCE(WORK_RELATED_DETERMINATION, '') + ','
	--		+ COALESCE(NOT_WORK_RELATED_DETERMINATION, '') AS LINE
	--INTO #TMP_CDF_CURRENT
	--FROM
	--(
		SELECT	DISTINCT P.EMPLOYEE_ID	AS XID
				, O9.ClientCode			AS DIVISION_ID
				, O9.ORG_ID
				, YEAR(H1.TEST_DATE)	AS TEST_YEAR
				, P.FIRST_NAME +  '0' + P.LAST_NAME 
					+ CONVERT(VARCHAR(4), YEAR(P.BIRTH_DATE)) 
					+ CONVERT(VARCHAR(2), MONTH(P.BIRTH_DATE))
					+ CONVERT(VARCHAR(2), DAY(P.BIRTH_DATE))	AS EMPLOYEE_ID
				, P.LAST_NAME			AS EMPLOYEE_LASTNAME
				, P.FIRST_NAME			AS EMPLOYEE_FIRSTNAME
				, P.MIDDLE_NAME			AS EMPLOYEE_MIDDLENAME
				, P.SECOND_ID			AS EMPLOYEE_NO
				, P.BIRTH_DATE
				, NULL					AS DEPARTMENT_NAME
				, CASE WHEN O9.ClientCode = '001' THEN NULL ELSE H1.DEPARTMENT_NO END AS DEPARTMENT_NO
				, P.FIRST_START_DATE	AS DATE_OF_HIRE
				, NULL					AS JOB_NAME
				, CASE H1.SOURCE_TYPE
					WHEN 'CLIENT' THEN 'X'
					WHEN 'CLINIC' THEN 'D'							
					ELSE 'C' END		AS NOISE_ID
				, H1.LAST_TEST_DATE
				, H1.LAST_TEST_TYPE
				, H1.ANNUAL_TEST_DATE
				, H1.ANNUAL_TEST_TYPE
				, H1.LAST_RETEST_DATE
				, H1.LAST_RETEST_TYPE
				, H1.NUMBER_OF_RETESTS
				, H1.IMMINENT_STS_OR_RHS_LEFT
				, H1.IMMINENT_STS_OR_RHS_RIGHT
				, H1.STS_LEFT_EAR
				, H1.STS_RIGHT_EAR
				, H1.RHS_LEFT_EAR
				, H1.RHS_RIGHT_EAR
				, H1.WORK_RELATED_DETERMINATION
				, H1.NOT_WORK_RELATED_DETERMINATION
				, CASE WHEN H1.TEST_ID IS NULL THEN NULL ELSE ROW_NUMBER() OVER (PARTITION BY H1.EMPLOYEE_ID ORDER BY H1.TEST_ID) END AS TEST_ID
		FROM dbo.PERSONNEL P 
			INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			LEFT OUTER JOIN
				(
					SELECT	H.EMPLOYEE_ID
							, B.Source_Type		AS SOURCE_TYPE
							, TD.DESCRIPTION	AS DEPARTMENT_NO
							, H.TEST_DATE + H.TEST_TIME	AS TEST_DATE
							, L.LAST_TEST_DATE
							, L.LAST_TEST_TYPE
							, A.ANNUAL_TEST_DATE
							, A.ANNUAL_TEST_TYPE
							, R.LAST_RETEST_DATE
							, R.LAST_RETEST_TYPE
							, C.NUMBER_OF_RETESTS
							, CASE WHEN (((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) AND H.TEST_TYPE = 'A' THEN 'STS'
									WHEN (((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									WHEN (((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) THEN 'RHS'
									ELSE 'ELIM' END AS IMMINENT_STS_OR_RHS_LEFT


							, CASE WHEN (((Right_Mid_Range_Avg >= 0 AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Right_Mid_Range_Avg >= 0 AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) AND H.TEST_TYPE = 'A' THEN 'STS'
									WHEN (((Right_Mid_Range_Avg >= 0 AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Right_Mid_Range_Avg >= 0 AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									WHEN (((Right_Mid_Range_Avg >= 25 AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr, 2) < 10)
											AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))
										OR ((Right_Mid_Range_Avg >= 25 AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change, 2) < 10)
											AND Profile_State IN ('OR', 'WA'))) THEN 'RHS'
									ELSE 'ELIM' END AS IMMINENT_STS_OR_RHS_RIGHT

							, CASE	WHEN (EH.Left_STS <> 0 AND EH.Left_PR = 0) AND H.TEST_TYPE = 'A' THEN 'STS'
									WHEN (EH.Left_STS <> 0 AND EH.Left_PR = 0) AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									ELSE 'ELIM' END AS STS_LEFT_EAR
							, CASE	WHEN (EH.Right_STS <> 0 AND EH.Right_PR = 0) AND H.TEST_TYPE = 'A' THEN 'STS'
									WHEN (EH.Right_STS <> 0 AND EH.Right_PR = 0) AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									ELSE 'ELIM' END AS STS_RIGHT_EAR
							, CASE	WHEN EH.Left_PR <> 0 AND H.TEST_TYPE = 'A' THEN 'RHS'
									WHEN EH.Left_PR <> 0 AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									ELSE 'ELIM' END AS RHS_LEFT_EAR
							, CASE	WHEN EH.Right_PR <> 0 AND H.TEST_TYPE = 'A' THEN 'RHS'
									WHEN EH.Right_PR <> 0 AND H.TEST_TYPE IN ('V', 'R') THEN 'CONF'
									ELSE 'ELIM' END AS RHS_RIGHT_EAR
							, CASE WHEN F.Review_Type_ID NOT IN (32, 34, 39, 47) THEN 'Y' ELSE 'N' END AS WORK_RELATED_DETERMINATION
							, CASE WHEN F.Review_Type_ID IN (32, 34, 39, 47) THEN 'Y' ELSE 'N' END AS NOT_WORK_RELATED_DETERMINATION
							, ID.ID AS TEST_ID
					FROM dbo.HEARING H
						INNER JOIN dbo.EXM_HEARING EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
													AND EH.TEST_DATE = H.TEST_DATE
													AND EH.TEST_TIME = H.TEST_TIME
						INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND ID.Record_Date = H.TEST_DATE
															AND ID.Record_Time = H.TEST_TIME
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
						-- LAST_TEST_DATE
						INNER JOIN
							(
								SELECT	H.EMPLOYEE_ID
										, H.TEST_DATE + H.TEST_TIME AS LAST_TEST_DATE
										, H.TEST_TYPE AS LAST_TEST_TYPE
								FROM dbo.HEARING H
									INNER JOIN
										(
											SELECT	EMPLOYEE_ID
													, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
											FROM dbo.HEARING
											GROUP BY EMPLOYEE_ID
										) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND M.MAX_TEST_DATETIME = H.TEST_DATE + H.TEST_TIME
							) L ON L.EMPLOYEE_ID = H.EMPLOYEE_ID
								AND L.LAST_TEST_DATE = H.TEST_DATE + H.TEST_TIME
						-- ANNUAL_TEST_DATE
						LEFT OUTER JOIN
							(
								SELECT	H.EMPLOYEE_ID
										, H.TEST_DATE + H.TEST_TIME AS ANNUAL_TEST_DATE
										, H.TEST_TYPE AS ANNUAL_TEST_TYPE
								FROM dbo.HEARING H
									INNER JOIN
										(
											SELECT	EMPLOYEE_ID
													, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
											FROM dbo.HEARING
											WHERE TEST_TYPE = 'A'
											GROUP BY EMPLOYEE_ID
										) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND M.MAX_TEST_DATETIME = H.TEST_DATE + H.TEST_TIME
							) A ON A.EMPLOYEE_ID = H.EMPLOYEE_ID
						-- LAST_RETEST_DATE
						LEFT OUTER JOIN
							(
								SELECT	H.EMPLOYEE_ID
										, H.TEST_DATE + H.TEST_TIME AS LAST_RETEST_DATE
										, H.TEST_TYPE AS LAST_RETEST_TYPE
								FROM dbo.HEARING H
									INNER JOIN
										(
											SELECT	EMPLOYEE_ID
													, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
											FROM dbo.HEARING
											WHERE TEST_TYPE IN ('V', 'R')
											GROUP BY EMPLOYEE_ID
										) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND M.MAX_TEST_DATETIME = H.TEST_DATE + H.TEST_TIME
							) R ON R.EMPLOYEE_ID = H.EMPLOYEE_ID
						-- NUMBER_OF_RETESTS
						LEFT OUTER JOIN
							(
								SELECT	H.EMPLOYEE_ID
										, COUNT(H.EMPLOYEE_ID) AS NUMBER_OF_RETESTS
								FROM dbo.HEARING H
								WHERE TEST_TYPE IN ('V', 'R')
									AND YEAR(TEST_DATE) = 2019
								GROUP BY H.EMPLOYEE_ID
							) C ON C.EMPLOYEE_ID = H.EMPLOYEE_ID
						LEFT OUTER JOIN
							(
								SELECT  MR.EMPLOYEE_ID
										, MR.TEST_DATE AS MR_TEST_DATE
										, MR.TEST_TIME AS MR_TEST_TIME
										, MR.Type_ID AS Review_Type_ID
										, MRT.Review_Type_Name
								FROM dbo.EXM_MedicalReviewIssues MR
									INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
									INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
								WHERE MR.review_category_id = 15
										AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 57, 58, 59, 60, 61) 
										AND MF.REVIEW_ACTION = 2 
										AND MF.REVIEW_STATUS = 2
							) F ON (F.Employee_ID = A.EMPLOYEE_ID AND F.MR_TEST_DATE + F.MR_TEST_TIME = A.ANNUAL_TEST_DATE)
								OR (F.Employee_ID = H.EMPLOYEE_ID AND F.MR_TEST_DATE + F.MR_TEST_TIME = H.TEST_DATE + H.TEST_TIME)
						LEFT JOIN dbo.PERSTASK PT
							LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
							ON PT.EMPLOYEE_ID = H.EMPLOYEE_ID
								AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
									OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)
					WHERE YEAR(H.TEST_DATE) = @PARM_YEAR
				) H1 ON H1.EMPLOYEE_ID = P.EMPLOYEE_ID
		WHERE P.ORG2_ID = @PARM_CLIENTID
			-- DEN, EWR, GUM, HOU, IAD, IAH, LAX, ORD, SFO, SFOMB Only
			AND P.ORG9_ID IN (SELECT DISTINCT ORG9_ID FROM dbo.EXM_EMPLOYEE_FEED_102427)
			AND P.EMPLOYMENT_STATUS = 'Active'
			AND (P.SECOND_ID IS NULL OR H1.DEPARTMENT_NO IS NULL)
	--) X
	--ORDER BY DIVISION_ID
	--		, EMPLOYEE_LASTNAME
	--		, EMPLOYEE_FIRSTNAME
	--		, TEST_ID