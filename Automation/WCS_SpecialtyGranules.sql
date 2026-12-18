/*
SELECT woh.*
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	inner join EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
													AND C.[Company No_] = '111688'
WHERE YEAR(WOH.[Service Start Date]) = 2018
	--AND WOH.service_type in ('audio', 'mmp')
	and S.WO_Status NOT IN ('LOST', 'CANCELLED')
	and woh.[Customer No_] = '233115'
ORDER BY WOH.[Service Start Date] DESC
*/
--481056
--select top 100 *
--from dbo.BATCH
--WHERE Company_No = '111688'
--and BATCH_ID = '4559715'
--ORDER BY Start DESC

--SELECT *
--FROM PERSONNEL
--WHERE ORG2_ID = '111688'
--	AND SECOND_ID = '14939'
--SELECT * FROM dbo.EXM_ORGINFO WHERE ORG_ID = '233116'
--SELECT BATCH_ID, * FROM dbo.CVISIT WHERE EMPLOYEE_ID = '14426006'

DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '440388'		-- FOR 233115
--SET @PARM_WO = '404555'	-- FOR 233117


SELECT	O.ORG_NAME				AS 'Company'
		--, P.ORG9_ID
		--, p.EMPLOYEE_ID
		, ''					AS 'Partner ID'
		, ''					AS 'Client ID'
		, ''					AS 'Insurer ID'
		, P.SECOND_ID			AS 'DisplayID'
		, P.LAST_NAME			AS 'LastName'
		, P.NICKNAME			AS 'Suffix'
		, P.FIRST_NAME			AS 'FirstName'
		, P.MIDDLE_NAME			AS 'MiddleName'
		, P.BIRTH_DATE			AS 'DateOfBirth'
		, P.GENDER				AS 'Gender'
		, 'Employee'			AS 'Relation'
		, ''					AS 'Email'
		, 'Onsite Screening'	AS 'ScreeningType'
		, C.ScreeningDate		AS 'ScreeningDate'
		, ''					AS 'ScreeningLocation'
		, C.FastingState			AS 'FastingState'
		, C.HeightFeet			AS 'HeightFeet'
		, C.HeightInches		AS 'HeightInches'
		, C.Weight				AS 'Weight'
		, ''					AS 'BodyFat'
		, C.BMI					AS 'BMI'
		, C.WaistInches			AS 'WaistInches'
		, ''					AS 'Hip'
		, ''					AS 'Waist:Hip Ratio'
		, C.TotalCholesterol	AS 'TotalCholesterol'
		, C.HDL					AS 'HDL'
		, C.LDL					AS 'LDL'
		, C.Triglycerides		AS 'Triglycerides'
		, C.TotalHDLRatio		AS 'TotalHDLRatio'
		, C.Glucose				AS 'Glucose'
		, ''					AS 'HbA1c'
		, C.BPSystolic			AS 'BPSystolic'
		, C.BPDiastolic			AS 'BPDiastolic'
		, C.HeartRate			AS 'Heart Rate'
		, C.PSA					AS 'PSA'
		, ''					AS 'Tobacco Test Type'
		, ''					AS 'TobaccoTestMethod'
		, ''					AS 'Tobacco Test Value'
		, ''					AS 'Tobacco Test Outcome'
		, ''					AS 'Smoking Affadavit Result'
		, ''					AS 'Notes'
FROM dbo.PERSONNEL P
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG2_ID
	LEFT OUTER JOIN
		(
			SELECT	COALESCE(A.EMPLOYEE_ID, B.EMPLOYEE_ID) AS EMPLOYEE_ID
					, COALESCE(A.ScreeningDate, B.ScreeningDate) AS ScreeningDate
					, HEIGHT
					, HeightFeet
					, HeightInches
					, Weight
					, BMI
					, WaistInches
					, BPSystolic
					, BPDiastolic
					, HeartRate
					, FastingState
					, TotalCholesterol
					, HDL
					, LDL
					, Triglycerides
					, TotalHDLRatio
					, Glucose
					, PSA
			FROM
			(
				SELECT	C.EMPLOYEE_ID
						, B.WO_No
						, C.VISIT_DATE AS ScreeningDate
						, C.HEIGHT
						, CONVERT(INT, C.HEIGHT/12) AS HeightFeet
						, CONVERT(INT, C.HEIGHT - (CONVERT(INT, C.HEIGHT/12) * 12)) AS HeightInches
						, CONVERT(INT, C.WEIGHT) AS Weight
						, C.BMI	AS BMI
						, C.T2 AS WaistInches
						, CV.Systolic_Calculated AS BPSystolic
						, CV.Diastolic_Calculated AS BPDiastolic
						, CV.Pulse_Calculated AS HeartRate
				FROM dbo.CVISIT C
					INNER JOIN dbo.EXM_CVisit CV ON CV.EMPLOYEE_ID = C.EMPLOYEE_ID
												AND CV.VISIT_DATE = C.VISIT_DATE
												AND CV.VISIT_TIME = C.VISIT_TIME
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
												AND B.WO_No IN ('481056', '467238', '440388')
			) A
			FULL OUTER JOIN
				(
					SELECT	EMPLOYEE_ID
							, WO_No
							, ScreeningDate
							, CASE WHEN [1482] IS NULL THEN 'Non-Fasting' ELSE 'Fasting' END AS FastingState
							, CONVERT(INT, [6015])			AS TotalCholesterol
							, CONVERT(INT, [6023])			AS HDL
							, CONVERT(INT, [6029])			AS LDL
							, CONVERT(INT, [6053])			AS Triglycerides
							, CONVERT(DEC(10,2), [6068])	AS TotalHDLRatio
							, CONVERT(INT, [6022])			AS Glucose
							, CONVERT(DEC(10,1), [6045])	AS PSA
					FROM
					(
						SELECT BS.EMPLOYEE_ID
								, B.WO_No
								, BS.TEST_DATE AS ScreeningDate
								, CASE WHEN LT.Key2 <> '' THEN LT.Key2 ELSE LT.Key1 END AS TEST_ID
								--, CASE WHEN LT.Key2 <> '' THEN LT.Text2 ELSE LT.Text1 END AS TEST_NAME
								, BR.TEST_RESULT
						FROM dbo.BLOODSAMPLE BS
							INNER JOIN dbo.BLOODRESULT BR
								INNER JOIN dbo.EXM_LanguageTranslations LT ON LT.Table_Name = 'BLOODMAPPING'
																	AND (LT.Key2 = BR.TEST_ID OR LT.Key1 = BR.TEST_ID)
									ON BR.EMPLOYEE_ID = BS.EMPLOYEE_ID
									AND BR.TEST_DATE = BS.TEST_DATE
									AND BR.TEST_TIME = BS.TEST_TIME
							INNER JOIN dbo.BATCH B ON B.BATCH_ID = BS.BATCH_ID
												AND B.WO_No IN ('481056', '467238', '440388')
						WHERE BR.TEST_ID IN ('1482', '6015', '6023', '6029', '6053', '6068', '6022', '6045')
					) X
					PIVOT
					(
						MAX(TEST_RESULT) FOR TEST_ID IN ([1482], [6015], [6023], [6029], [6053], [6068], [6022], [6045])
					) PV
		) B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
			--AND B.WO_No = A.WO_No
	) C ON C.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE P.ORG2_ID = '111688'
	AND P.ORG9_ID = '233115'
	AND YEAR(C.ScreeningDate) = 2018
	AND C.ScreeningDate IS NOT NULL
	--AND P.EMPLOYEE_ID = '14421859'
	--AND 
--and SECOND_ID = '469'
ORDER BY P.LAST_NAME
		, P.FIRST_NAME


/*
1482 - Fasting time
6015 - Cholesterol, Total
6023 - HDL Cholesterol
6029 - LDL Cholesterol
6053 - Triglycerides
6068 - Cholesterol/HDL ratio
6022 - Glucose, Serum
6045 - PSA
*/

--SELECT *
--FROM dbo.BLOODTEST
--ORDER BY TEST_NAME

/*

			SELECT	C.EMPLOYEE_ID
					, B.WO_No
					, C.BATCH_ID
					, C.VISIT_DATE AS ScreeningDate
					, C.HEIGHT
					, CONVERT(INT, C.HEIGHT/12) AS HeightFeet
					, CONVERT(INT, C.HEIGHT - (CONVERT(INT, C.HEIGHT/12) * 12)) AS HeightInches
					, CONVERT(INT, C.WEIGHT) AS Weight
					, C.BMI	AS BMI
					, C.T2 AS WaistInches
					, CV.Systolic_Calculated AS BPSystolic
					, CV.Diastolic_Calculated AS BPDiastolic
					, CV.Pulse_Calculated AS HeartRate
			FROM dbo.CVISIT C
				INNER JOIN dbo.EXM_CVisit CV ON CV.EMPLOYEE_ID = C.EMPLOYEE_ID
											AND CV.VISIT_DATE = C.VISIT_DATE
											AND CV.VISIT_TIME = C.VISIT_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
			where c.EMPLOYEE_ID = '14421859'
			AND B.WO_No = '404555'

			SELECT	EMPLOYEE_ID
				, BATCH_ID
				, ScreeningDate
				, TEST_NAME
				, CASE WHEN [1482] IS NULL THEN 'Non-Fasting' ELSE 'Fasting' END AS FastingState
				, CONVERT(INT, [6015])			AS TotalCholesterol
				, CONVERT(INT, [6023])			AS HDL
				, CONVERT(INT, [6029])			AS LDL
				, CONVERT(INT, [6053])			AS Triglycerides
				, CONVERT(DEC(10,2), [6068])	AS TotalHDLRatio
				, CONVERT(INT, [6022])			AS Glucose
				, CONVERT(DEC(10,1), [6045])	AS PSA
			FROM
			(
				SELECT BS.EMPLOYEE_ID
						, BS.BATCH_ID
						, BS.TEST_DATE AS ScreeningDate
						, CASE WHEN LT.Key2 <> '' THEN LT.Key2 ELSE LT.Key1 END AS TEST_ID
						, CASE WHEN LT.Key2 <> '' THEN LT.Text2 ELSE LT.Text1 END AS TEST_NAME
						, BR.TEST_RESULT
				FROM dbo.BLOODSAMPLE BS
					INNER JOIN dbo.BLOODRESULT BR
						INNER JOIN dbo.EXM_LanguageTranslations LT ON LT.Table_Name = 'BLOODMAPPING'
															AND (LT.Key2 = BR.TEST_ID OR LT.Key1 = BR.TEST_ID)
							ON BR.EMPLOYEE_ID = BS.EMPLOYEE_ID
							AND BR.TEST_DATE = BS.TEST_DATE
							AND BR.TEST_TIME = BS.TEST_TIME
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = BS.BATCH_ID
										AND B.WO_No = @PARM_WO
				WHERE BR.TEST_ID IN ('1482', '6015', '6023', '6029', '6053', '6068', '6022', '6045')
			) X
			PIVOT
			(
				MAX(TEST_RESULT) FOR TEST_ID IN ([1482], [6015], [6023], [6029], [6053], [6068], [6022], [6045])
			) PV
			WHERE EMPLOYEE_ID = '14421859'

				SELECT BS.EMPLOYEE_ID
						, BS.BATCH_ID
						, BS.TEST_DATE AS ScreeningDate
						, CASE WHEN LT.Key2 <> '' THEN LT.Key2 ELSE LT.Key1 END AS TEST_ID
						, CASE WHEN LT.Key2 <> '' THEN LT.Text2 ELSE LT.Text1 END AS TEST_NAME
						, BR.TEST_RESULT
				FROM dbo.BLOODSAMPLE BS
					INNER JOIN dbo.BLOODRESULT BR
						INNER JOIN dbo.EXM_LanguageTranslations LT ON LT.Table_Name = 'BLOODMAPPING'
															AND (LT.Key2 = BR.TEST_ID OR LT.Key1 = BR.TEST_ID)
							ON BR.EMPLOYEE_ID = BS.EMPLOYEE_ID
							AND BR.TEST_DATE = BS.TEST_DATE
							AND BR.TEST_TIME = BS.TEST_TIME
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = BS.BATCH_ID
										AND B.WO_No = @PARM_WO
				WHERE BS.EMPLOYEE_ID = '14421859'

*/