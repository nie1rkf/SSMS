/*
DECLARE @PARM_CLIENTID	VARCHAR(20)
DECLARE @PARM_PERIOD	INT
SET @PARM_CLIENTID	= '110827'
SET @PARM_PERIOD	= 9
*/

SELECT	ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_No
		, CASE WHEN TEST_CT_GROUP = 1 THEN 1 ELSE 2 END AS TEST_CT_SORT
		, CASE WHEN TEST_CT_GROUP = 1 THEN 'First Clearance' ELSE 'More Than 1 Clearance' END AS TEST_CT_GROUP
		, COUNT(Employee_ID) AS EMPLOYEE_CT
FROM
(
	SELECT	A.ORG2_ID				AS ORG2_ID
			, O2.ORG_NAME			AS ORG2_NAME
			, A.Org9_ID				AS ORG9_ID
			, O9.ORG_NAME			AS ORG9_NAME
			, B.WO_No				AS WO_No
			, A.Employee_ID			AS Employee_ID
			, COUNT(A.Employee_ID)	AS TEST_CT_GROUP
	FROM dbo.EXM_Clearance A
		INNER JOIN
			(
				SELECT	DISTINCT B.WO_No
						, C.Employee_ID
				FROM dbo.EXM_Clearance C
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				WHERE B.WO_No IN (	SELECT	WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
									FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
										INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
										INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
									WHERE C.[Company No_] IN (@PARM_CLIENTID)
										AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
										AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
									)
			) B ON B.Employee_ID = A.Employee_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = A.Org2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = A.Org9_ID
	GROUP BY A.ORG2_ID
			, O2.ORG_NAME
			, A.Org9_ID	
			, O9.ORG_NAME
			, B.WO_No
			, A.Employee_ID
) C
GROUP BY ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_No
		, CASE WHEN TEST_CT_GROUP = 1 THEN 1 ELSE 2 END
		, CASE WHEN TEST_CT_GROUP = 1 THEN 'First Clearance' ELSE 'More Than 1 Clearance' END
ORDER BY ORG2_NAME
		, ORG9_NAME
		, WO_No