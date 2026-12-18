DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID = '112936'
SET @PARM_START		= '1/1/2017'
SET @PARM_STOP		= '4/1/2018'

SELECT	F.ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, F.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, X.EMPLOYEE_ID	AS XID
		, P.SECOND_ID AS EID
		, P.LAST_NAME + ', ' + FIRST_NAME AS LNF_NAME
		, F.EVENT_ID
		, F.BATCH_ID
		, F.TEST_DATE + F.TEST_TIME AS TEST_DATETIME
		, F.TEST_ITEM
		, CASE F.TEST_ITEM
			WHEN 'C_2A_PARE_ABNORMAL'	THEN '2A. Parenchymal Abnormalities'
			WHEN 'C_2B_PRI_Q' 			THEN '2B. Small Opacities - Primary Q'
			WHEN 'C_2B_PRI_T' 			THEN '2B. Small Opacities - Primary T'
			WHEN 'C_2B_PRI_R' 			THEN '2B. Small Opacities - Primary R'
			WHEN 'C_2B_PRI_U' 			THEN '2B. Small Opacities - Primary U'
			WHEN 'C_2B_SEC_Q' 			THEN '2B. Small Opacities - Secondary Q'
			WHEN 'C_2B_SEC_T' 			THEN '2B. Small Opacities - Secondary T'
			WHEN 'C_2B_SEC_R' 			THEN '2B. Small Opacities - Secondary R'
			WHEN 'C_2B_SEC_U' 			THEN '2B. Small Opacities - Secondary U'
			WHEN 'C_2B_PROF_10' 		THEN '2B. Small Opacities - Profusion 1/0'
			WHEN 'C_2B_PROF_11' 		THEN '2B. Small Opacities - Profusion 1/1'
			WHEN 'C_2B_PROF_12' 		THEN '2B. Small Opacities - Profusion 1/2'
			WHEN 'C_2B_PROF_21' 		THEN '2B. Small Opacities - Profusion 2/1'
			WHEN 'C_2B_PROF_22' 		THEN '2B. Small Opacities - Profusion 2/2'
			WHEN 'C_2B_PROF_23' 		THEN '2B. Small Opacities - Profusion 2/3'
			WHEN 'C_2B_PROF_32' 		THEN '2B. Small Opacities - Profusion 3/1'
			WHEN 'C_2B_PROF_33' 		THEN '2B. Small Opacities - Profusion 3/2'
			WHEN 'C_2B_PROF_3P' 		THEN '2B. Small Opacities - Profusion 3/+'
			WHEN 'C_3A_PLEURAL_ABNORMAL'THEN '3A. Parenchymal Abnormalities' END AS FINDING_DESCRIPTION
		, F.VALUE_DESCRIPTION
		, X.REVIEW_DATE
FROM dbo.ILOX X
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
	INNER JOIN dbo.uf_EXM_ILOX_Findings() F ON F.EMPLOYEE_ID = X.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = X.ORG2_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = X.ORG9_ID
WHERE X.ORG2_ID = @PARM_CLIENTID
	AND X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	AND (X.C_2A_PARE_ABNORMAL = 'T'
		OR X.C_2B_PRI_Q = 'T'
		OR X.C_2B_PRI_T = 'T'
		OR X.C_2B_PRI_R = 'T'
		OR X.C_2B_PRI_U = 'T'
		OR X.C_2B_SEC_Q = 'T'
		OR X.C_2B_SEC_T = 'T'
		OR X.C_2B_SEC_R = 'T'
		OR X.C_2B_SEC_U = 'T'
		OR X.C_2B_PROF_10 = 'T'
		OR X.C_2B_PROF_11 = 'T'
		OR X.C_2B_PROF_12 = 'T'
		OR X.C_2B_PROF_21 = 'T'
		OR X.C_2B_PROF_22 = 'T'
		OR X.C_2B_PROF_23 = 'T'
		OR X.C_2B_PROF_32 = 'T'
		OR X.C_2B_PROF_33 = 'T'
		OR X.C_2B_PROF_3P = 'T'
		OR X.C_3A_PLEURAL_ABNORMAL = 'T')
	AND F.TEST_ITEM IN (
		'C_2A_PARE_ABNORMAL'
		, 'C_2B_PRI_Q' 
		, 'C_2B_PRI_T' 
		, 'C_2B_PRI_R' 
		, 'C_2B_PRI_U' 
		, 'C_2B_SEC_Q' 
		, 'C_2B_SEC_T' 
		, 'C_2B_SEC_R' 
		, 'C_2B_SEC_U' 
		, 'C_2B_PROF_10' 
		, 'C_2B_PROF_11' 
		, 'C_2B_PROF_12' 
		, 'C_2B_PROF_21' 
		, 'C_2B_PROF_22' 
		, 'C_2B_PROF_23' 
		, 'C_2B_PROF_32' 
		, 'C_2B_PROF_33' 
		, 'C_2B_PROF_3P' 
		, 'C_3A_PLEURAL_ABNORMAL'
	)
ORDER BY P.LAST_NAME + ', ' + FIRST_NAME

----SELECT *
----FROM dbo.EXM_ILOX
----WHERE ORG2_ID = @PARM_CLIENTID
----	AND TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
----	AND TEST_ID LIKE 'C_2A%'
