/*
DECLARE @PARM_OHS_ID	VARCHAR(25)
SET @PARM_OHS_ID	= '101018'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= CASE	WHEN DATEPART(dw, GETDATE()) <=2 
						THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) - 6, GETDATE())) 
						ELSE CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, GETDATE())) END	-- Sunday or previous Sunday
SET @PARM_STOP	= CASE	WHEN DATEPART(dw, GETDATE()) <=2 
						THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()))
						ELSE CONVERT(DATE, DATEADD(d, - 1, GETDATE())) END -- Yesterday or previous Saturday

--select @PARM_START, @PARM_STOP

DECLARE @PARM_OPS_NAME	VARCHAR(65)
DECLARE @PARM_OPS_EMAIL	VARCHAR(80)

SET @PARM_OPS_NAME	= 'Merle Gardner'
SET	@PARM_OPS_EMAIL	= 'Merle.Gardner@examinetics.com'

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
	DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	WO_No					VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, SET_CODE				VARCHAR(30)
	, AE_Name				VARCHAR(65)
	, OHS_ID				VARCHAR(25)
	, OHS_NAME				VARCHAR(30)
	, OHS_FIRST_NAME		VARCHAR(30)
	, RSE_DATE				DATETIME
	, TEST_CATEGORY			VARCHAR(40)
	, TEST_NAME				VARCHAR(40)
	, Lapse_Days			INT
	, Overnight				INT
)

-----------------------------------------------------------------------
--  Insert ALL WO's within Date Range
-----------------------------------------------------------------------
INSERT INTO #TBL_WOs
	SELECT	WOH.No_							AS WO_No
			, S.Service_Start_Date			AS Service_Start_Date
			, S.Service_End_Date			AS Service_End_Date
			, C.[Company No_]				AS ORG2_ID
			, C.[Company Name]				AS ORG2_NAME
			, WOH.[Customer No_]			AS ORG9_ID
			, WOH.[Customer Name]			AS ORG9_NAME
			, C.set_code					AS SET_CODE
			, AE.AE_Name					AS AE_Name
			, RSE.OHS_ID					AS OHS_ID
			, RSE.OHS_NAME					AS OHS_NAME
			, RSE.OHS_FIRST_NAME			AS OHS_FIRST_NAME
			, RSE.RSE_DATE					AS RSE_DATE
			, WOL.TEST_CATEGORY				AS TEST_CATEGORY
			, CASE	WOL.TEST_CATEGORY
					WHEN 'HEARING'		THEN 'Audio'
					WHEN 'RESPFIT'		THEN 'RespFit' 
					WHEN 'CVISIT'		THEN 'Vitals' 
					WHEN 'SPIROMETRY'	THEN 'PFT' 
					WHEN 'VISION'		THEN 'Vision' END AS TEST_NAME
			, DATEDIFF(d, RSE.RSE_DATE, @PARM_STOP) + 1 AS Lapse_Days
			, RSE.Overnight
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND TYPE IN ('PANEL')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'CVISIT'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'VISION'
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND TYPE IN ('TEST')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'CVISIT'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'VISION'
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
				) A
			) WOL ON WOL.WO_No = WOH.No_

		INNER JOIN
			(
				SELECT	DISTINCT R2.Name		AS OHS_NAME
						, E.[First Name]		AS OHS_FIRST_NAME
						, R1.[Work Order No_]	AS WO_No
						, R1.No_				AS OHS_ID
						, R1.Date				AS RSE_DATE
						, DATEADD(d, DATEDIFF(d, [start_Actual], 0), [Start Time]) AS Start_Actual
						, DATEADD(d, DATEDIFF(d, [stop_actual], 0), [stop_actual]) AS Stop_Actual
						, CASE	WHEN NULLIF([start_Actual], '1/1/1753') IS NULL AND NULLIF([stop_Actual], '1/1/1753') IS NULL THEN
								CASE WHEN NULLIF([start time], '1/1/1753') IS NOT NULL AND [start time] > [stop time] THEN - 1 ELSE 0 END 
								ELSE 
								CASE WHEN NULLIF(start_actual, '1/1/1753') IS NOT NULL AND start_actual > stop_actual THEN - 1 ELSE 0 END 
								END AS Overnight
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1
					INNER JOIN  EXM_NAVISION.dbo.[Examinetics$Resource] R2 ON R2.No_ = R1.No_
																	AND R2.Blocked = 0
																	AND R2.placeholder = 0
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.no_ = R2.No_
				WHERE R1.Date BETWEEN @PARM_START AND @PARM_STOP
					AND R1.TYPE = 1
					AND R1.No_ <> ''
					AND R1.PURPOSE = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.No_

		INNER JOIN
			(
				SELECT	U.[User ID] AS AE_ID
						, E.[First Name] + ' ' + E.[Last Name] AS AE_Name
				FROM EXM_NAVISION.[dbo].[Examinetics$User Setup] U
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.No_ = U.employee_no
				where u.role_primary = 'ACCT_ADMIN'
					and e.Blocked = 0
			) AE ON AE.AE_ID = WOH.[Account Administrator]
	WHERE S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type = 'AUDIO'
		AND  (WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT')
			-- BNSF --
			OR (WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
				AND C.[Company No_] = '102457'
				AND S.Service_Start_Date > '1/1/2016'))
		AND RSE.OHS_ID = @PARM_OHS_ID

--SELECT * FROM #TBL_WOs where WO_No = '336596'

-----------------------------------------------------------------------
--  Display all WO's not Imported or residing in the Hearing table
-----------------------------------------------------------------------
SELECT	T.*
FROM #TBL_WOs T
	LEFT OUTER JOIN
		(
 			SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + H.BATCH_ID)	AS WO_No
					, H.TEST_DATE
			FROM dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + R.BATCH_ID)	AS WO_No
					, R.START_DATE
			FROM dbo.RESPFIT R
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
			WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.VISIT_DATE AS TEST_DATE
			FROM dbo.CVISIT X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.VISIT_DATE BETWEEN '1/4/2016' AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.TEST_DATE
			FROM dbo.SPIROMETRY X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.TEST_DATE
			FROM dbo.VISION X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP
		) X ON X.WO_No = T.WO_No
			AND (X.TEST_DATE = T.RSE_DATE
				OR (X.TEST_DATE = DATEADD(d, 1, T.RSE_DATE) AND T.Overnight = -1))
			AND X.TEST_CATEGORY = T.TEST_CATEGORY
WHERE X.WO_No IS NULL
ORDER BY T.OHS_FIRST_NAME
		, T.RSE_DATE
*/

-----------------------------------------------------------------------
--  Look up Compnay E-Mail address for OHS Techs and AE's
-----------------------------------------------------------------------
/*
select	R.No_		AS OHS_ID
		, R.Name	AS OHS_NAME
		, R.[Job Title]
		, R.[Resource Group No_]
		--, E.No_
		--, e.[Last Name] + ', ' + e.[First Name] + coalesce(' ' + e.[Middle Name], '') AS OHS_NAME
		, e.[Company E-Mail]
from EXM_NAVISION.[dbo].Examinetics$Resource r
	left outer join EXM_NAVISION.[dbo].[Examinetics$Employee] e on e.no_ = r.No_
where r.Blocked = 0
	AND R.[Job Title] NOT IN ('Nurse', 'Physician')
	AND R.[Resource Group No_] NOT IN ('OHS_EXTRA')
	AND e.[Company E-Mail] = ''
ORDER BY R.Name

SELECT	u.[User ID]
		, U.employee_no as EID
		, e.[Last Name] + ', ' + e.[First Name] + coalesce(' ' + e.[Middle Name], '') AS OHS_NAME
		, e.[Company E-Mail]
		, U.*
FROM EXM_NAVISION.[dbo].[Examinetics$User Setup] U
	INNER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] e on e.no_ = U.employee_no
where u.role_primary = 'ACCT_ADMIN'
	and e.Blocked = 0
ORDER BY e.[Last Name] + ', ' + e.[First Name] + coalesce(' ' + e.[Middle Name], '')
*/


-------------------------------------------------------------------------------------------------------------------------
-- Data Driven Subscription query
-------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= CASE	WHEN DATEPART(dw, GETDATE()) <=2 
						THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) - 6, GETDATE())) 
						ELSE CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, GETDATE())) END	-- Sunday or previous Sunday
SET @PARM_STOP	= CASE	WHEN DATEPART(dw, GETDATE()) <=2 
						THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()))
						ELSE CONVERT(DATE, DATEADD(d, - 1, GETDATE())) END -- Yesterday or previous Saturday

DECLARE @PARM_OPS_EMAIL	VARCHAR(80)
SET	@PARM_OPS_EMAIL	= 'Merle.Gardner@examinetics.com'

SELECT	DISTINCT OHS_ID
		, OHS_NAME
		, OHS_NAME + ' - Missing Data Upload As Of ' + CONVERT(VARCHAR(10), GETDATE(), 101) AS EMail_Subject
		, AE_EMail
		, EMail
FROM
(
	SELECT	RSE.OHS_ID						AS OHS_ID
			, RSE.OHS_NAME					AS OHS_NAME
			, COALESCE(NULLIF(AE.AE_EMail, ''), @PARM_OPS_EMAIL) AS AE_EMail
			--, 'randy.frain@examinetics.com'	AS AE_EMail
			, COALESCE(NULLIF(RSE.OHS_EMail, ''), @PARM_OPS_EMAIL) AS EMail
			--, 'randy.frain@examinetics.com'	AS EMail
			, WOH.No_						AS WO_No
			, RSE.RSE_DATE					AS RSE_DATE
			, WOL.TEST_CATEGORY				AS TEST_CATEGORY
			, RSE.Overnight
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'CVISIT'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'VISION'
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'CVISIT'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'VISION'
							OR (T.dp_table = 'RESPFIT' 
								AND T.abbrev = 'QNFT'
								AND W.[Work Order No_] IN (	SELECT [Document No_] 
															FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
															WHERE Code = 'SSER' 
																AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
				) A
			) WOL ON WOL.WO_No = WOH.No_

		INNER JOIN 
			(
				SELECT	DISTINCT R1.[Work Order No_]	AS WO_No
						, R1.No_						AS OHS_ID
						, R1.Date						AS RSE_DATE
						, E.[First Name] + ' ' + E.[Last Name]	AS OHS_NAME
						, E.[Company E-Mail]			AS OHS_EMail						
						, CASE	WHEN NULLIF([start_Actual], '1/1/1753') IS NULL AND NULLIF([stop_Actual], '1/1/1753') IS NULL THEN
								CASE WHEN NULLIF([start time], '1/1/1753') IS NOT NULL AND [start time] > [stop time] THEN - 1 ELSE 0 END 
								ELSE 
								CASE WHEN NULLIF(start_actual, '1/1/1753') IS NOT NULL AND start_actual > stop_actual THEN - 1 ELSE 0 END 
								END AS Overnight
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = R1.No_
																	AND R.Blocked = 0
																	AND R.placeholder = 0
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.no_ = R1.No_
				WHERE R1.Date BETWEEN @PARM_START AND @PARM_STOP
					AND R1.TYPE = 1
					AND R1.No_ <> ''
					AND R1.PURPOSE = 'SHIFT'
					-- Do not include Environmed OHS
					-- Michael  Murray; Donald Griffin; Jameel Johnson; Vernon Mincey; Jeremy Spratley; Richard Brown
					AND R1.No_ NOT IN ('101508', '101511', '101515', '101512', '101510', '101514') 
			) RSE ON RSE.WO_No = WOH.No_

		INNER JOIN
			(
				SELECT	U.[User ID] AS AE_ID
						, E.[Company E-Mail]	AS AE_EMail
						, E.[First Name] + ' ' + E.[Last Name] AS AE_Name
				FROM EXM_NAVISION.[dbo].[Examinetics$User Setup] U
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.No_ = U.employee_no
				where u.role_primary = 'ACCT_ADMIN'
					and e.Blocked = 0
			) AE ON AE.AE_ID = WOH.[Account Administrator]
	WHERE S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type = 'AUDIO'
		AND  (WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT')
			-- BNSF --
			OR (WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
				AND C.[Company No_] = '102457'
				AND S.Service_Start_Date > '1/1/2016'))
) T
	LEFT OUTER JOIN
		(
 			SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + H.BATCH_ID)	AS WO_No
					, H.TEST_DATE
			FROM dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + R.BATCH_ID)	AS WO_No
					, R.START_DATE
			FROM dbo.RESPFIT R
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
			WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.VISIT_DATE AS TEST_DATE
			FROM dbo.CVISIT X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.VISIT_DATE BETWEEN '1/4/2016' AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.TEST_DATE
			FROM dbo.SPIROMETRY X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP

			UNION ALL
 			SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
					, X.TEST_DATE
			FROM dbo.VISION X
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP

		) X ON X.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
			AND (X.TEST_DATE = T.RSE_DATE
				OR (X.TEST_DATE = DATEADD(d, 1, T.RSE_DATE) AND T.Overnight = -1))
			AND X.TEST_CATEGORY = T.TEST_CATEGORY
WHERE X.WO_No IS NULL
ORDER BY T.OHS_NAME


--select * from EXM_NAVISION.dbo.[Examinetics$Resource] order by name

/*
-----------------------------------------------------------------------
--  Insert ALL WO's within Date Range for Merle's report
-----------------------------------------------------------------------
DECLARE @PARM_WO VARCHAR(20)
SET @PARM_WO = '390845'

--DECLARE @PARM_START		DATETIME
--DECLARE @PARM_STOP		DATETIME

SET @PARM_START = '4/26/2015'	-- Start of Period 5
SET @PARM_STOP = CONVERT(DATE, DATEADD(d, - 1, GETDATE()))	-- Yesterday

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
    DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	WO_No					VARCHAR(20)
	, UNIT_No				VARCHAR(25)
	, Service_Type			VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, SET_CODE				VARCHAR(30)
	, AE_Name				VARCHAR(65)
	, OHS_ID				VARCHAR(25)
	, OHS_NAME				VARCHAR(30)
	, WO_Status				VARCHAR(20)
	, RSE_DATE				DATETIME
	, TEST_CATEGORY			VARCHAR(40)
	, TEST_NAME				VARCHAR(40)
	, Lapse_Days			INT
)

INSERT INTO #TBL_WOs
	SELECT	DISTINCT WOH.No_				AS WO_No
			, UNIT.UNIT_No					AS UNIT_No
			, WOH.service_type				AS Service_Type	
			, S.Service_Start_Date			AS Service_Start_Date
			, S.Service_End_Date			AS Service_End_Date
			, C.[Company No_]				AS ORG2_ID
			, C.[Company Name]				AS ORG2_NAME
			, WOH.[Customer No_]			AS ORG9_ID
			, WOH.[Customer Name]			AS ORG9_NAME
			, C.set_code					AS SET_CODE
			, WOH.[Account Administrator]	AS AE_Name
			, RSE.OHS_ID					AS OHS_ID
			, RSE.OHS_NAME					AS OHS_NAME
			, S.WO_Status					AS WO_Status
			, RSE.RSE_DATE					AS RSE_DATE
			, WOL.TEST_CATEGORY				AS TEST_CATEGORY
			, CASE WOL.TEST_CATEGORY
					WHEN 'HEARING'		THEN 'Audio'
					WHEN 'RESPFIT'		THEN 'RespFit'
					WHEN 'CVISIT'		THEN 'Vitals' 
					WHEN 'SPIROMETRY'	THEN 'PFT' 
					WHEN 'VISION'		THEN 'Vision' END AS TEST_NAME
			, DATEDIFF(d, RSE.RSE_DATE, @PARM_STOP) + 1 AS Lapse_Days
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QNFT' THEN 'RESPFIT QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
									ELSE T.dp_table END AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QNFT' THEN 'RESPFIT QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
									ELSE T.dp_table END AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0 AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')								
				) A
			) WOL ON WOL.WO_No = WOH.No_

		INNER JOIN 
			(
				SELECT	DISTINCT R1.[Work Order No_] AS WO_No
						, R1.No_				AS OHS_ID
						, R2.Name				AS OHS_NAME
						, R1.Date				AS RSE_DATE
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1
					INNER JOIN  EXM_NAVISION.dbo.[Examinetics$Resource] R2 ON R2.No_ = R1.No_
																	AND R2.Blocked = 0
																	AND R2.placeholder = 0
				WHERE R1.Date BETWEEN @PARM_START AND @PARM_STOP
					AND R1.TYPE = 1
					AND R1.No_ <> ''
					AND R1.PURPOSE = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.No_

		INNER JOIN 
			(
				SELECT	DISTINCT [Work Order No_]	AS WO_No
						, No_						AS UNIT_No
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1
				WHERE R1.Date BETWEEN @PARM_START AND @PARM_STOP
					AND R1.TYPE = 2
			) UNIT ON UNIT.WO_No = WOH.No_

		--LEFT OUTER JOIN
		--	(
		--		SELECT	WO_No
		--				, BATCH_ID
		--				, Date_Received_DCP
		--				, CASE	WHEN COALESCE(Hearing_Tests_Expected, 0) > 0		THEN 'HEARING'
		--						WHEN COALESCE(Respfit_Tests_Expected, 0) > 0		THEN 'RESPFIT'
		--						WHEN COALESCE(Clinic_Visit_Tests_Expected, 0) > 0	THEN 'CVISIT'
		--						WHEN COALESCE(Spirometry_Tests_Expected, 0) > 0		THEN 'PFT'
		--						WHEN COALESCE(Vision_Tests_Expected, 0) > 0			THEN 'VISION' END AS BATCH_TEST_CATEGORY
		--		FROM dbo.BATCH
		--		WHERE COALESCE(Hearing_Tests_Expected, 0) 
		--				+ COALESCE(Respfit_Tests_Expected, 0) 
		--				+ COALESCE(Clinic_Visit_Tests_Expected, 0) 
		--				+ COALESCE(Spirometry_Tests_Expected, 0) 
		--				+ COALESCE(Vision_Tests_Expected, 0)> 0
		--	) B ON B.WO_No = WOL.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		--		AND B.BATCH_TEST_CATEGORY = WOL.TEST_CATEGORY

		LEFT OUTER JOIN
			(
 				SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, X.TEST_DATE
				FROM dbo.HEARING X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

				UNION ALL
 				SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, X.START_DATE AS TEST_DATE
				FROM dbo.RESPFIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.START_DATE BETWEEN @PARM_START AND @PARM_STOP

				UNION ALL
 				SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, X.VISIT_DATE AS TEST_DATE
				FROM dbo.CVISIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.VISIT_DATE BETWEEN '1/4/2016' AND @PARM_STOP

				UNION ALL
 				SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, X.TEST_DATE
				FROM dbo.SPIROMETRY X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP

				UNION ALL
 				SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, X.TEST_DATE
				FROM dbo.VISION X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN '1/4/2016' AND @PARM_STOP
			) X ON X.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
				AND X.TEST_CATEGORY = WOL.TEST_CATEGORY
				AND X.TEST_DATE = RSE.RSE_DATE

	WHERE S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type in ('AUDIO', 'MMP')
		AND C.[Company No_] NOT IN ('110390', '100882', '112676', '112690')  /*CSX TRANSPORTATION INC, OLD NISOURCE - DO NOT USE, COLUMBIA PIPELINE GROUP, NISOURCE*/
		AND X.WO_No IS NULL
		AND  (WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT')
			-- BNSF --
			OR (WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
				AND C.[Company No_] = '102457'
				AND S.Service_Start_Date > '1/1/2016'))

SELECT * FROM #TBL_WOs
ORDER BY OHS_NAME
		, RSE_DATE
*/

/*
 -----------------------------------------------------------------------
--  OHS_Missing_Data_Upload_Summary_Email Report to AE's
-----------------------------------------------------------------------
DECLARE @PARM_DATE	DATETIME

SET @PARM_DATE	= CASE	WHEN DATEPART(dw, GETDATE()) <=2 
						THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) - 1, GETDATE()))
						ELSE CONVERT(DATE, DATEADD(d, - 1, GETDATE())) END -- Yesterday or previous Saturday

DECLARE @TBL_FINAL TABLE
(
	ROWNO		INT
	, AE_Sort	INT
	, AE_Name	VARCHAR(100)
	, OHS_NAME	VARCHAR(100)
	, RSE_DATE	DATETIME
	, TEST_NAME	VARCHAR(20)
)

INSERT INTO @TBL_FINAL
	SELECT	ROW_NUMBER() OVER (ORDER BY AE_Name, OHS_NAME, TEST_NAME) AS ROWNO
			, AE_Sort
			, AE_Name
			, OHS_NAME
			, RSE_DATE
			, TEST_NAME
	FROM
	(
		SELECT	DISTINCT 0 AS AE_Sort
				, T.AE_Name
				, T.OHS_NAME
				, T.RSE_DATE
				, T.TEST_NAME
		FROM
		(
			SELECT	WOH.No_							AS WO_No
					, WOH.[Account Administrator]	AS AE_Name
					, RSE.OHS_NAME					AS OHS_NAME
					, RSE.RSE_DATE					AS RSE_DATE
					, WOL.TEST_CATEGORY				AS TEST_CATEGORY
					, CASE WOL.TEST_CATEGORY
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'RESPFIT'		THEN 'RespFit'
							WHEN 'CVISIT'		THEN 'Vitals' 
							WHEN 'SPIROMETRY'	THEN 'PFT' 
							WHEN 'VISION'		THEN 'Vision' END AS TEST_NAME
					, RSE.Overnight				AS Overnight
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				INNER JOIN
					(
						SELECT	DISTINCT WO_No
								, TEST_CATEGORY
						FROM
						(
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0)
								AND TYPE IN ('PANEL')
								AND (T.dp_table = 'HEARING'
									OR T.dp_table = 'CVISIT'
									OR T.dp_table = 'SPIROMETRY'
									OR T.dp_table = 'VISION'
									OR (T.dp_table = 'RESPFIT' 
										AND T.abbrev = 'QNFT'
										AND W.[Work Order No_] IN (	SELECT [Document No_] 
																	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																	WHERE Code = 'SSER' 
																		AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))

							UNION ALL
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
								INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0)
								AND TYPE IN ('TEST')
								AND (T.dp_table = 'HEARING'
									OR T.dp_table = 'CVISIT'
									OR T.dp_table = 'SPIROMETRY'
									OR T.dp_table = 'VISION'
									OR (T.dp_table = 'RESPFIT' 
										AND T.abbrev = 'QNFT'
										AND W.[Work Order No_] IN (	SELECT [Document No_] 
																	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																	WHERE Code = 'SSER' 
																		AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
						) A
					) WOL ON WOL.WO_No = WOH.No_

				INNER JOIN 
					(
						SELECT	DISTINCT R1.No_			AS OHS_ID
								, R2.Name				AS OHS_NAME
								, R1.[Work Order No_]	AS WO_No
								, R1.Date				AS RSE_DATE
								, CASE	WHEN NULLIF([start_Actual], '1/1/1753') IS NULL AND NULLIF([stop_Actual], '1/1/1753') IS NULL THEN
										CASE WHEN NULLIF([start time], '1/1/1753') IS NOT NULL AND [start time] > [stop time] THEN - 1 ELSE 0 END 
										ELSE 
										CASE WHEN NULLIF(start_actual, '1/1/1753') IS NOT NULL AND start_actual > stop_actual THEN - 1 ELSE 0 END 
										END AS Overnight
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1
							INNER JOIN  EXM_NAVISION.dbo.[Examinetics$Resource] R2 ON R2.No_ = R1.No_
																				AND R2.Blocked = 0
																				AND R2.placeholder = 0
						WHERE R1.Date = @PARM_DATE
							AND R1.TYPE = 1
							AND R1.No_ <> ''
							AND R1.PURPOSE = 'SHIFT'
					) RSE ON RSE.WO_No = WOH.No_

			WHERE S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
				AND WOH.service_type = 'AUDIO'
				AND  (WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT')
					-- BNSF --
					OR (WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
						AND C.[Company No_] = '102457'
						AND S.Service_Start_Date > '1/1/2016'))
		) T
			LEFT OUTER JOIN
				(
 					SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
					FROM dbo.HEARING X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE = @PARM_DATE

					UNION ALL
 					SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.START_DATE
					FROM dbo.RESPFIT X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.START_DATE = @PARM_DATE

 					UNION ALL
					SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.VISIT_DATE
					FROM dbo.CVISIT X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.VISIT_DATE = @PARM_DATE

  					UNION ALL
					SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
					FROM dbo.SPIROMETRY X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE = @PARM_DATE

  					UNION ALL
 					SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
					FROM dbo.VISION X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE = @PARM_DATE
				) X ON X.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
					AND (X.TEST_DATE = T.RSE_DATE
						OR (X.TEST_DATE = DATEADD(d, 1, T.RSE_DATE) AND T.Overnight = -1))
					AND X.TEST_CATEGORY = T.TEST_CATEGORY
					AND X.TEST_DATE = T.RSE_DATE
		WHERE X.WO_No IS NULL
	) A

DECLARE @MAX_CT	INT
SET @MAX_CT = (SELECT MAX(ROWNO) FROM @TBL_FINAL)

UPDATE @TBL_FINAL
SET AE_Sort = CASE WHEN ROWNO <= ROUND(@MAX_CT / 2, 0) THEN 1 ELSE 2 END

UPDATE T
SET T.AE_Sort = C.AE_Sort
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	AE_Name
					, MAX(CASE WHEN ROWNO < MAX_CT THEN 1 ELSE 2 END) AS AE_Sort
			FROM
			(
				SELECT	ROUND(@MAX_CT / 2, 0) AS MAX_CT
						, ROW_NUMBER() OVER (ORDER BY AE_Name) AS ROWNO
						, AE_Name
						, OHS_NAME	
						, RSE_DATE	
						, TEST_NAME	
	
				FROM @TBL_FINAL
			) A
			GROUP BY AE_Name
		) C ON C.AE_Name = T.AE_Name

SELECT * FROM @TBL_FINAL
*/