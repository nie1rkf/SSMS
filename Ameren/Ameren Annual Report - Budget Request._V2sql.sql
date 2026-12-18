--==========================================================================================================================
-- XM_Panels
--==========================================================================================================================
DECLARE @PARM_YEAR	INT
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
SET @PARM_YEAR		= 2024
SET @PARM_START		= '1/1/2024'
SET @PARM_STOP		= '12/31/2024'

IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
    DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	PARENT_ORG_ID	VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	PARENT_ORG_ID			VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, Panel_ID				VARCHAR(20)
	, External_Panel_Code	VARCHAR(50)
	, Description			VARCHAR(200)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, EMPLOYEE_ID			VARCHAR(25)
)

INSERT INTO #TBL_ORG9
	SELECT	NAVISION_PARENT_ORG_ID AS PARENT_ORG_ID
			, ORG_ID
	FROM dbo.EXM_CustomerHierarchy3
	WHERE COMPANY = '100692'
		--AND INACTIVE = 0

SELECT *
FROM dbo.EXM_Clearance C
	INNER JOIN SELECT * FROM dbo.EXM_ClearanceProtocols


/*
select	O.ORG_NAME
		, woh.[Customer No_]
		, WOL.No_
		, CONVERT(INT, SUM(WOL.[No_ Scheduled])) as No_Scheduled
		, CONVERT(INT, SUM(WOL.Amount)) AS Amount
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.Type = 'charge'
												--and CHARINDEX('day', wol.No_) = 0
												--and CHARINDEX('xray', wol.No_) = 0
												and wol.No_ not in ('CANCEL', 'DISCOUNT', 'OTHER')
	inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
where c.[Company No_] = '100692'
	and year(woh.[Service Start Date]) = @PARM_YEAR
GROUP BY O.ORG_NAME
		, WOL.No_
*/
/*
SELECT O.ORG_NAME
		, 'Respirator Clearance, Online' AS Test_Category
		, COUNT(T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.QUESTIONNAIRE T 
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.NAVISION_PARENT_ORG_ID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.Batch_ID
						AND B.Source_Type = 'ONLINE'
						AND CHARINDEX('OnClear', B.Source_Detail) > 0
			
WHERE T.ORG2_ID = '100692' 
	AND T.APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
GROUP BY  O.ORG_NAME
*/
/*
	INSERT INTO #TBL_FINAL
		SELECT	O9.PARENT_ORG_ID
				, P.ORG9_ID
				, EE.Panel_ID
				, PID.External_Panel_Code
				, PL.description
				, T.BATCH_ID
				, T.TEST_DATE
				, T.Employee_ID
		FROM
		(
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.BLOODSAMPLE X 
		
			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.EXM_Clearance X 

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, VISIT_DATE AS TEST_DATE
			FROM dbo.CVISIT X 

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.ECG X 

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.HEARING X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.ILOX X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, START_DATE AS TEST_DATE
			FROM dbo.RESPFIT X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.SPIROMETRY X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.URINESAMPLE X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.VISION X

			UNION ALL
			SELECT EMPLOYEE_ID, BATCH_ID, TEST_DATE AS TEST_DATE
			FROM dbo.XRAY X
		) T
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN #TBL_ORG9 O9 ON O9.ORG9_ID = P.ORG9_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			INNER JOIN dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = P.EMPLOYEE_ID
												AND EE.Event_ID = B.WO_No
			INNER JOIN EXM_NAVISION.dbo.Examinetics$panel PL ON PL.panel_no = EE.Panel_ID COLLATE SQL_Latin1_General_CP1_CI_AS
			LEFT OUTER JOIN dbo.EXM_PanelIDs PID ON PID.Nav_Panel_No = PL.panel_no COLLATE SQL_Latin1_General_CP1_CI_AS
												AND PID.Org2_ID = P.ORG2_ID
			WHERE T.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

SELECT	O.ORG_NAME
		, Panel_ID
		, External_Panel_Code
		, Description
		, COUNT(DISTINCT Employee_ID) AS CT
FROM #TBL_FINAL T
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.PARENT_ORG_ID
GROUP BY O.ORG_NAME
		, Panel_ID
		, External_Panel_Code
		, Description
*/
/*
select	O.ORG_NAME
		, WOL.No_
		, CONVERT(INT, SUM(WOL.[No_ Scheduled])) as No_Scheduled
		, CONVERT(INT, SUM(WOL.Amount)) AS Amount
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.Type = 'charge'
												--and CHARINDEX('day', wol.No_) = 0
												--and CHARINDEX('xray', wol.No_) = 0
												and wol.No_ not in ('CANCEL', 'DISCOUNT', 'OTHER')
	inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
where c.[Company No_] = '100692'
	and year(woh.[Service Start Date]) = @PARM_YEAR
GROUP BY O.ORG_NAME
		, WOL.No_
*/
/*
select	O.ORG_NAME
		, wol.Description
		, sum(wol.[No_ Serviced]) as No_Serviced
		, sum(wol.Amount) AS Amount
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.Type = 'test'
												and wol.[Billing Option] = 'BILLABLE'
												and wol.No_ IN ('5033')
	inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
where c.[Company No_] = '100692'
	and year(woh.[Service Start Date]) = @PARM_YEAR
group by O.ORG_NAME
		, wol.Description

*/
/*
 --=============================================================================================
SELECT O.ORG_NAME
		, 'Blood: Chem/HDL/CBC/Diff' AS Test_Category
		, COUNT(T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.PERSONNEL P
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = P.ORG9_ID
	INNER JOIN dbo.BLOODSAMPLE T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
								AND YEAR(T.TEST_DATE) = @PARM_YEAR
	INNER JOIN dbo.BATCH B on B.BATCH_ID = T.BATCH_ID
	INNER JOIN 
		(
			select	[Work Order No_] as WO_No
					, [No_ Completed] AS No_Completed
					, [No_ Invoiced] as No_Invoiced
			from EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
			where Type = 'TEST'
				and [Billing Option] <> 'CANCELLED'
				and No_ = '1180' -- Blood: Chem/HDL/CBC/Diff
		) WOL on WOL.WO_No = B.WO_No collate Latin1_General_100_CI_AS
GROUP BY O.ORG_NAME

--UNION ALL
SELECT O.ORG_NAME
		, 'Blood: Hemoglobin A1C' AS Test_Category
		, COUNT(DISTINCT T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.PERSONNEL P
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = P.ORG9_ID
	INNER JOIN dbo.EXM_BLOODTESTS T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
								AND YEAR(T.TEST_DATE) = @PARM_YEAR
								AND TEST_ID IN ('2198', '6076')
GROUP BY O.ORG_NAME

UNION ALL	
SELECT O.ORG_NAME
		, 'Blood: Lead,ZPP' AS Test_Category
		, COUNT(T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.PERSONNEL P
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = P.ORG9_ID
	INNER JOIN dbo.EXM_BLOODTESTS T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
								AND YEAR(T.TEST_DATE) = @PARM_YEAR
								AND TEST_ID IN ('1550', '3010', '6030', '6056')
GROUP BY O.ORG_NAME

UNION ALL
SELECT O.ORG_NAME
		, 'Urinalysis: Microanalysis' AS Test_Category
		, COUNT(DISTINCT T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.PERSONNEL P
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = P.ORG9_ID
	INNER JOIN dbo.URINESAMPLE T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
	inner join dbo.BATCH b on b.BATCH_ID = T.BATCH_ID
where b.WO_No in (
select woh.No_ COLLATE Latin1_General_100_CI_AS
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.Type = 'TEST'
												and wol.[Billing Option] = 'BILLABLE'
												and wol.No_ = '2240' -- Urinalysis: Microanalysis
	inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where c.[Company No_] = '100692'
	and year(woh.[Service Start Date]) = 2020)
GROUP BY O.ORG_NAME

UNION ALL
SELECT O.ORG_NAME
		, 'Xray: Chest (PA) with "B" Read' AS Test_Category
		, COUNT(DISTINCT T.EMPLOYEE_ID) - COUNT(DISTINCT EX.EMPLOYEE_ID) AS EMP_CT
FROM dbo.PERSONNEL P
	INNER JOIN #TBL_ORG9 O9 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.PARENT_ORG_ID
		ON O9.ORG9_ID = P.ORG9_ID
	INNER JOIN dbo.ILOX T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
	LEFT OUTER JOIN dbo.EXM_OptionsXref EX ON EX.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND EX.TEST_DATE = T.TEST_DATE
					AND EX.TEST_TIME = T.TEST_TIME
					AND EX.table_ref = 'ILOX'
					AND ((EX.option_type IN ('ILO_FIND') AND EX.option_id IN ('993', '995'))
						OR (EX.option_type IN ('QCS') AND EX.option_id IN ('1107', '1182', '1248', '1254')))
	inner join dbo.BATCH b on b.BATCH_ID = T.BATCH_ID
where b.WO_No in (
select woh.No_ COLLATE Latin1_General_100_CI_AS
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.Type = 'TEST'
												and wol.[Billing Option] = 'BILLABLE'
												and wol.No_ = '2410' -- Xray: Chest (PA) with "B" Read
	inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where c.[Company No_] = '100692'
	and year(woh.[Service Start Date]) = @PARM_YEAR)
GROUP BY O.ORG_NAME

UNION ALL
SELECT O.ORG_NAME
		, 'Respirator Clearance, Online' AS Test_Category
		, COUNT(T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.QUESTIONNAIRE T 
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.NAVISION_PARENT_ORG_ID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.Batch_ID
						AND B.Source_Type = 'ONLINE'
						AND CHARINDEX('OnClear', B.Source_Detail) > 0
			
WHERE T.ORG2_ID = '100692' 
	AND T.APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
GROUP BY  O.ORG_NAME

UNION ALL
SELECT O.ORG_NAME
		, 'Respirator Clearance, Paper' AS Test_Category
		, COUNT(T.EMPLOYEE_ID) AS EMP_CT
FROM dbo.QUESTIONNAIRE T 
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = O9.NAVISION_PARENT_ORG_ID
WHERE T.ORG2_ID = '100692' 
	AND T.APPLY_DATE BETWEEN @PARM_START AND @PARM_STOP
	AND T.QUESTIONNAIRE_ID = 'RESPCLR_011'
GROUP BY  O.ORG_NAME
*/