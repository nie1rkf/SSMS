		SELECT	EID.IDCode		AS SECOND_ID
				, E.Govmt_id		AS SOCIAL_ID
				, E.LastName		AS LAST_NAME
				, E.FirstName		AS FIRST_NAME
				, E.MI				AS MIDDLE_NAME
				, NULL				AS NICKNAME
				, E.DOB				AS BIRTH_DATE
				, E.Sex				AS GENDER
				, NULL				AS RACE
				, E.Cur_Client_id	AS ORG2_ID
				, E.Cur_Location_id	AS ORG9_ID
				, E.Cur_DOH
		FROM dbo.Employees E
			INNER JOIN dbo.Clients O2 ON O2.Client_id = E.Cur_Client_id
			LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = E.Cur_Location_id 
			LEFT OUTER JOIN 
				(
					SELECT ID.Employee_id
							, ID.IDCode
					FROM dbo.Emp_IDCodes ID
						INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
															AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
				)  EID ON EID.Employee_id = E.Employee_id
		WHERE E.Cur_Client_id = 1801

SELECT	NULL				AS EMPLOYEE_ID
		, EID.IDCode		AS SECOND_ID
		, E.Govmt_id		AS SOCIAL_ID
		, E.LastName		AS LAST_NAME
		, E.FirstName		AS FIRST_NAME
		, E.MI				AS MIDDLE_NAME
		, E.DOB				AS BIRTH_DATE
		, E.Cur_Client_id	AS ORG2_ID
		, E.Cur_Location_id	AS ORG9_ID
		, CONVERT(DATETIME, CONVERT(DATE, H.Test_Date))		AS TEST_DATE
		, CONVERT(TIME, H.Test_Date)		AS TEST_TIME
		, H.Test_Type
		, CASE	WHEN L_500	= 92 THEN 'NT'
				WHEN L_500	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_500) END AS LEFT_500HZ
		, CASE	WHEN L_1K	= 92 THEN 'NT'
				WHEN L_1K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_1K)	END AS LEFT_1KHZ
		, CASE	WHEN L_2K	= 92 THEN 'NT'
				WHEN L_2K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_2K)	END AS LEFT_2KHZ
		, CASE	WHEN L_3K	= 92 THEN 'NT'
				WHEN L_3K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_3K)	END AS LEFT_3KHZ
		, CASE	WHEN L_4K	= 92 THEN 'NT'
				WHEN L_4K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_4K)	END AS LEFT_4KHZ
		, CASE	WHEN L_6K	= 92 THEN 'NT'
				WHEN L_6K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_6K)	END AS LEFT_6KHZ
		, CASE	WHEN L_8K	= 92 THEN 'NT'
				WHEN L_8K	= 99 THEN 'NR' ELSE CONVERT(VARCHAR, L_8K)	END AS LEFT_8KHZ
		, CASE	WHEN R_500 = 92	THEN 'NT'
				WHEN R_500 = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_500)	END AS RIGHT_500HZ
		, CASE	WHEN R_1K = 92	THEN 'NT'
				WHEN R_1K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_1K)	END AS RIGHT_1KHZ
		, CASE	WHEN R_2K = 92	THEN 'NT'
				WHEN R_2K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_2K)	END AS RIGHT_2KHZ
		, CASE	WHEN R_3K = 92	THEN 'NT'
				WHEN R_3K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_3K)	END AS RIGHT_3KHZ
		, CASE	WHEN R_4K = 92	THEN 'NT'
				WHEN R_4K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_4K)	END AS RIGHT_4KHZ
		, CASE	WHEN R_6K = 92	THEN 'NT'
				WHEN R_6K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_6K)	END AS RIGHT_6KHZ
		, CASE	WHEN R_8K = 92	THEN 'NT'
				WHEN R_8K = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R_8K)	END AS RIGHT_8KHZ
		, CASE	WHEN R1Kz = 92	THEN 'NT'
				WHEN R1Kz = 99	THEN 'NR' ELSE CONVERT(VARCHAR, R1Kz)	END AS RIGHT_1KHZRT
		, H.L_Oto AS left_oscope	
		, H.R_Oto AS right_oscope
		, H.TWA	AS noise_exposure

		, H.Aud_Make		AS make
		, H.Aud_Model		AS model
		, H.Aud_SN			AS serial_number
		, H.Aud_Cal_Date	AS calibration_date

		, CONVERT(VARCHAR(25), B.Left_10dB_BL_AGE, 101) AS Left_10dB_BL_AGE
		, CONVERT(VARCHAR(25), B.Left_10dB_BL_NON_AGE, 101) AS Left_10dB_BL_NON_AGE
		--, CONVERT(VARCHAR(25), B.Left_25dB_BL_AGE, 101) AS Left_25dB_BL_AGE
		--, CONVERT(VARCHAR(25), B.Left_25dB_BL_NON_AGE, 101) AS Left_25dB_BL_NON_AGE

		, CONVERT(VARCHAR(25), B.Right_10dB_BL_AGE, 101) AS Right_10dB_BL_AGE
		, CONVERT(VARCHAR(25), B.Right_10dB_BL_NON_AGE, 101) AS Right_10dB_BL_NON_AGE
		--, CONVERT(VARCHAR(25), B.Right_25dB_BL_AGE, 101) AS Right_25dB_BL_AGE
		--, CONVERT(VARCHAR(25), B.Right_25dB_BL_NON_AGE, 101) AS Right_25dB_BL_NON_AGE

	FROM dbo.Aud_Tests H
		INNER JOIN dbo.Employees E ON E.Employee_id = H.Employee_id
		INNER JOIN dbo.Clients O2 ON O2.Client_id = H.Client_id
		LEFT OUTER JOIN dbo.Locations O9 ON O9.Location_id = H.Location_id 
		LEFT OUTER JOIN 
			(
				SELECT ID.Employee_id
						, ID.IDCode
				FROM dbo.Emp_IDCodes ID
					INNER JOIN dbo.Emp_IDCode_Types IDT ON IDT.IDCode_Type_id = ID.IDCode_Type_id
														AND IDT.[Type_Name] IN ('Employee #', 'Employee ID')
			)  EID ON EID.Employee_id = E.Employee_id
		INNER JOIN dbo.Exams X ON X.Exam_id = H.Exam_id
		INNER JOIN
			(
				SELECT	Employee_id
						, MAX(CONVERT(DATETIME, L_RevDate_10dBAged)) AS Left_10dB_BL_AGE
						, MAX(CONVERT(DATETIME, L_RevDate_10dB))	AS Left_10dB_BL_NON_AGE
						, MAX(CONVERT(DATETIME, R_RevDate_10dBAged)) AS Right_10dB_BL_AGE
						, MAX(CONVERT(DATETIME, R_RevDate_10dB)) AS Right_10dB_BL_NON_AGE
						, MAX(CONVERT(DATETIME, L_RevDate_25dBAged)) AS Left_25dB_BL_AGE
						, MAX(CONVERT(DATETIME, L_RevDate_25dB)) AS Left_25dB_BL_NON_AGE
						, MAX(CONVERT(DATETIME, R_RevDate_25dBAged)) AS Right_25dB_BL_AGE
						, MAX(CONVERT(DATETIME, R_RevDate_25dB)) AS Right_25dB_BL_NON_AGE
				FROM [dbo].[Aud_Tests]
				GROUP BY Employee_id
			) B ON B.Employee_id = H.Employee_id

	WHERE O2.Client_id = 1801
