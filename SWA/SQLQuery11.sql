IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Panel_No		VARCHAR(1)
	, Panel_Name	VARCHAR(100)
)

INSERT INTO #TBL_TEMP 	 
VALUES ('A', 'Confined')
, ('B', 'Standard Resp')
, ('C', 'Hex Chrome Standard')
, ('D', 'Hex Chrome Confined')
, ('E', 'Upgrade to Confined')
, ('F', 'Upgrade to Standard Resp')
, ('G', 'New/Renewal Hex Chrome')
, ('H', 'New/Renewal Hex Chrome Confined')
, ('I', 'New/Renewal Standard Resp')
, ('J', 'New/Renewal Confined Space')
, ('K', 'Audio Only - Quick Base Unknown')

--SELECT * FROM #TBL_TEMP

--SELECT	A.EMPLOYEE_ID
--		, A.SECOND_ID
--		, A.LAST_NAME
--		, A.FIRST_NAME
--		, B.[Last Name]
--		, B.[First Name]
select distinct
		'Initially Assigned Panel ' + B.Panel + ' (' + T1.Panel_Name + ')'	
			+ ' To ' + A.PANEL_No + ' (' + T.Panel_Name + ')'	
			AS Employee_To_Panel
		, count(*) as CT
FROM dbo.SWA_DialyLogs A
	INNER JOIN #TBL_TEMP T ON T.Panel_No = A.PANEL_No
	INNER JOIN dbo.SWA_Employee_To_Panel B 
			INNER JOIN #TBL_TEMP T1 ON T1.Panel_No = B.Panel
		ON B.XID = A.EMPLOYEE_ID
WHERE A.PANEL_No <> B.Panel
GROUP BY A.PANEL_No
		, T.Panel_Name
		, B.Panel
		, T1.Panel_Name
-- 1931 from SWA_DialyLogs
-- 11 that were not in the SWA_Employee_To_Panel
-- 476 Panels are different on the SWA_DialyLogs from the original SWA_Employee_To_Panel
-- 36 Distinct Changes of panels