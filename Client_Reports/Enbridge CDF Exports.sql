/*
SELECT	P.SECOND_ID		AS [Enbridge Employee ID]
		, P.LAST_NAME	AS [Employee Last Name]
		, P.FIRST_NAME	AS [Employee First Name]
		, H.TEST_DATE	AS [Test Date]
		, H.TEST_TYPE	AS [Test Type]
		, EH.Left_STS	AS [Standard Threshold Shift (L)]
		, EH.Right_STS	AS [Standard Threshold Shift (R)]
		, EH.Left_PR	AS [Recordable Shift (L)]
		, EH.Right_PR	AS [Recordable Shift (R)]
FROM dbo.PERSONNEL P
	INNER JOIN dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
	ON H.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE P.ORG2_ID = '104320'
	AND H.TEST_DATE >= '10/1/2022'
*/
SELECT	P.SECOND_ID				AS [Enbridge Employee ID]
		, P.LAST_NAME			AS [Employee Last Name]
		, P.FIRST_NAME			AS [Employee First Name]
		, R.START_DATE			AS [Test Date]
		, R.TEST_TYPE			AS [Test Type]
		, PPE.T0				AS [Mask Make]
		, PPE.T1				AS [Mask Model]
		, PPE.L0				AS [Mask Size]
		, R.OVERALL_EVALUATION	AS [Test Result]
FROM dbo.PERSONNEL P
	INNER JOIN dbo.RESPFIT R 
		INNER JOIN dbo.PPE ON PPE.PPE_ID = R.PPE_ID
	ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE P.ORG2_ID = '104320'
	AND R.START_DATE >= '10/1/2022'


SELECT *
FROM dbo.PPE
ORDER BY T0