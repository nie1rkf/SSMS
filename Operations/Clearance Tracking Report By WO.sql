DECLARE @PARM_EVENTID VARCHAR(20)
SET @PARM_EVENTID = '731227'
-- 731227
-- 727513

SELECT	CON.[Company No_]		AS ORG2_ID
		, CON.[Company Name]	AS ORG2_NAME
		, WOC.[Customer No_]	AS ORG9_ID
		, WOC.[Customer Name]	AS ORG9_NAME
		, P.EMPLOYEE_ID		AS EMPLOYEE_ID
		, SECOND_ID		AS EID
		, P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
		, P.BIRTH_DATE		AS DOB
		, CONVERT(VARCHAR(2), MONTH(P.BIRTH_DATE)) + '/' + CONVERT(VARCHAR(2), DAY(P.BIRTH_DATE)) + '/' + CONVERT(VARCHAR(2), LEFT(YEAR(P.BIRTH_DATE), 2)) + 'XX' AS REDACTED_DOB
		, P.GENDER		AS GENDER
		, CASE WHEN B.Source_Type = 'UNIT' THEN 'PAPER' ELSE B.Source_Type END AS Source
		, C.Test_Date		AS TEST_DATE
		--, c.Target_Minimum_Level_ID
		, C.Level_ID		AS Level_ID
		, CASE WHEN C.Level_ID IN (8, 102) THEN 'Admin Def' ELSE CL.Title END AS Title
		, CASE	WHEN C.Level_ID IN (4, 97) AND GETDATE() + 1 <= DATEADD(YEAR, 1, C.Date_Completed)
					OR C.Level_ID IN (5, 6, 98, 99, 100) AND GETDATE() + 1 <= DATEADD(YEAR, 3, C.Date_Completed) THEN 'Cleared' 
				ELSE 'Not Cleared' END AS Clearance_Level
		, C.Date_Completed AS Review_Date
		, C.Client_Oriented_Comments
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = WOC.[Customer No_]
	INNER JOIN dbo.EXM_Clearance C 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Level_ID
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
			ON P.EMPLOYEE_ID = C.Employee_ID
				AND P.EMPLOYMENT_STATUS = 'Active'
		INNER JOIN
			(
				SELECT	Employee_ID
						, MAX(Test_Date) AS MAX_Test_Date
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
			) M ON M.Employee_ID = C.Employee_ID
				AND M.MAX_Test_Date = C.Test_Date
		INNER JOIN
			(
				SELECT	Employee_ID
						, Test_Date
						, MAX(Date_Completed) AS MAX_Date_Completed
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
						, Test_Date
			) DC ON DC.Employee_ID = C.Employee_ID
				AND DC.MAX_Date_Completed = C.Date_Completed
	ON C.Org9_ID = WOC.[Customer No_] COLLATE Latin1_General_100_CI_AS
		AND C.Review_Category_ID = 2
WHERE WOC.[Work Order No_] = @PARM_EVENTID
ORDER BY P.LAST_NAME + ', ' + P.FIRST_NAME