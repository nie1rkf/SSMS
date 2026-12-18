	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME
	DECLARE @PARM_GROUP	VARCHAR(10)

	--SET @PARM_START	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
	--SET @PARM_STOP	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStop](DATEADD(d, -7, GETDATE()))

	SET @PARM_START	= CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(WEEKDAY, -4, DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE() - 1), GETDATE())), 101))
	SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE()), GETDATE()), 101))
	SET @PARM_GROUP = 'CSC'

	SELECT @PARM_START, @PARM_STOP
/*
-------------------------------------------------------------------------------------------------------------------------------
-- XM_AE_OPEN_WO_Details
-------------------------------------------------------------------------------------------------------------------------------
SET @PARM_START = MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP =  CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()), 101))

SELECT	S.Service_Date
		, WOH.[Account Administrator] AS AE
		, WOH.No_ AS WO_No
		, WOH.[Customer Name]
		, CASE WHEN S.Service_Date > GETDATE() THEN '*' ELSE NULL END AS PROACTIVE
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT U.[User ID] AS AE
			FROM [dbo].[Examinetics$User Setup] U
				INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
			WHERE U.role_primary = 'ACCT_ADMIN'
				AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
		) U ON U.AE = WOH.[Account Administrator]

WHERE S.Service_Date BETWEEN  @PARM_START AND DATEADD(wk, 2, @PARM_STOP)
	AND S.WO_Status = 'OPEN'
ORDER BY WOH.[Account Administrator]
		, S.Service_Date
*/
/*
-------------------------------------------------------------------------------------------------------------------------------
-- XM_AE_Rankings
-------------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(DAY, -7, GETDATE()))
SET @PARM_STOP =  CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE()), GETDATE()), 101))

IF OBJECT_ID('tempdb..#TBL_LAG_DAYS_TEMP') IS NOT NULL
	DROP TABLE #TBL_LAG_DAYS_TEMP

CREATE TABLE #TBL_LAG_DAYS_TEMP
(
	AE					VARCHAR(65)
	, OHS_NAME			VARCHAR(30)
	, WO_STATUS			VARCHAR(20)
	, SERVICE_END_DATE	DATETIME
	, Date_Received_DCP	DATETIME
	, WO_No				VARCHAR(20)
	, LAG_DAYS			INT
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	AE					VARCHAR(65)
	, WO_No				VARCHAR(20)
	, SERVICE_END_DATE	DATETIME
	, WO_STATUS			VARCHAR(20)
	, OHS_NAME			VARCHAR(800)
)

IF OBJECT_ID('tempdb..#TBL_OLD_WO') IS NOT NULL
	DROP TABLE #TBL_OLD_WO

CREATE TABLE #TBL_OLD_WO
(
	AE					VARCHAR(65)
	, WO_STATUS			VARCHAR(20)
	, OLDEST_WO_DATE	DATETIME
	, WO_OHS_NAME		VARCHAR(800)
)

IF OBJECT_ID('tempdb..#TBL_RANK') IS NOT NULL
	DROP TABLE #TBL_RANK

CREATE TABLE #TBL_RANK
(
	AE					VARCHAR(30)
	, WO_STATUS			VARCHAR(20)
	, MATRIX_TYPE		INT
	, RESULT			DEC(10,2)
	, OLDEST_WO_DATE	DATETIME
	, WO_OHS_NAME			VARCHAR(800)
)

INSERT INTO #TBL_RANK
	SELECT	A.AE
			, 'BOOKED' AS WO_Status
			, 1 AS MATRIX_TYPE
			, COALESCE(T.LAG_DAYS, 0) AS RESULTS
			, NULL AS OLDEST_WO_DATE
			, NULL AS WO_OHS_NAME
	FROM
	(
		SELECT U.[User ID] AS AE
		FROM [dbo].[Examinetics$User Setup] U
			INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		WHERE U.role_primary = 'ACCT_ADMIN'
			AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
	) A 
		LEFT OUTER JOIN
			(
				SELECT	AE
						, AVG(O.LAG_DAYS * 1.0) AS LAG_DAYS
				FROM
				(	
					SELECT	WOH.[Account Administrator]	AS AE
							, S.WO_Status
							, CASE WHEN DATEDIFF(d, WOH.[Service End Date], B.Date_Received_DCP) < 0 THEN 0
								ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)) END AS LAG_DAYS
					FROM dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, MAX(Date_Received_DCP) AS Date_Received_DCP
								FROM DataPipe_PROD.dbo.BATCH 
								GROUP BY WO_No
							) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, MAX(received_date) AS Mailroom_Recvd_Date
								FROM dbo.[Examinetics$Work Order Line]
								WHERE received_date <> '1753-01-01 00:00:00.000'
								GROUP BY [Work Order No_]
							) WOL ON WOL.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP -- Date Range entered
						AND B.Date_Received_DCP IS NOT NULL
				) O
				WHERE O.WO_status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN')
				GROUP BY O.AE
			) T ON T.AE = A.AE
	
	UNION ALL
	SELECT	A.AE
			, 'OPEN' AS WO_status
			, 1 AS MATRIX_TYPE
			, COALESCE(T.LAG_DAYS, 0) AS RESULTS
			, NULL AS OLDEST_WO_DATE
			, NULL AS WO_OHS_NAME
	FROM
	(
		SELECT U.[User ID] AS AE
		FROM [dbo].[Examinetics$User Setup] U
			INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		WHERE U.role_primary = 'ACCT_ADMIN'
			AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
	) A 
		LEFT OUTER JOIN
			(
				SELECT	AE
						, AVG(O.LAG_DAYS * 1.0) AS LAG_DAYS
				FROM
				(
					SELECT	WOH.[Account Administrator]	AS AE
							, S.WO_status
							, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP, GETDATE())) < 0 THEN 0
								ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
					FROM dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, MAX(Date_Received_DCP) AS Date_Received_DCP
								FROM DataPipe_PROD.dbo.BATCH 
								GROUP BY WO_No
							) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, MAX(received_date) AS Mailroom_Recvd_Date
								FROM dbo.[Examinetics$Work Order Line]
								WHERE received_date <> '1753-01-01 00:00:00.000'
								GROUP BY [Work Order No_]
							) WOL ON WOL.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP -- YTD for OPEN work orders
				) O
				WHERE O.WO_status = 'OPEN'
				GROUP BY O.AE
			) T ON T.AE = A.AE

--SELECT * FROM #TBL_RANK

--------------------------
-- Not Received
--------------------------
INSERT INTO #TBL_TEMP
	SELECT	A.AE
			, T.WO_No
			, T.SERVICE_END_DATE
			, COALESCE(T.WO_status, 'BOOKED') AS WO_status
			, CASE WHEN T.OHS_NAME IS NULL THEN 'Not Assigned' ELSE T.OHS_NAME END AS OHS_NAME
	FROM
	(
		SELECT U.[User ID] AS AE
		FROM [dbo].[Examinetics$User Setup] U
			INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		WHERE U.role_primary = 'ACCT_ADMIN'
			AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
	) A 
		LEFT OUTER JOIN
			(
				SELECT	AE
						, WO_No
						, SERVICE_END_DATE
						, 'BOOKED' AS WO_status
						, OHS_NAME
				FROM
				(
					SELECT	DISTINCT WOH.[Account Administrator] AS AE
							, WOH.No_ AS WO_No
							, WOH.[Service End Date] AS SERVICE_END_DATE
							, S.WO_status
							, STUFF(
								(	SELECT DISTINCT '; ' + OHS_NAME 
									FROM 
										(
											SELECT	DISTINCT RSE.[Work Order No_]	AS WO_No
													, LEFT(RES.Name, CHARINDEX(',', RES.Name) + 2) AS OHS_NAME
													FROM dbo.[Examinetics$Resource Schedule Entry] RSE
														INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																											AND RES.Blocked = 0
													WHERE RSE.Type = 1
														AND RSE.No_ <> ''
														AND RSE.Purpose = 'SHIFT'
										) T1
									WHERE T1.WO_No = WOH.No_ 
									FOR XML PATH('')),1,1,''
								) AS OHS_NAME
					FROM dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, MAX(Date_Received_DCP) AS Date_Received_DCP
								FROM DataPipe_PROD.dbo.BATCH 
								GROUP BY WO_No
							) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, MAX(received_date) AS Mailroom_Recvd_Date
								FROM dbo.[Examinetics$Work Order Line]
								WHERE received_date <> '1753-01-01 00:00:00.000'
								GROUP BY [Work Order No_]
							) WOL ON WOL.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND DATEADD(d, -8, @PARM_STOP)  -- YTD - 8 Days for NON-OPEN work orders
						AND (WOL.Mailroom_Recvd_Date IS NULL AND B.Date_Received_DCP IS NULL)
				) O
				WHERE O.WO_status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN')
			) T ON T.AE = A.AE
	

	UNION ALL
	SELECT	A.AE
			, T.WO_No
			, T.SERVICE_END_DATE
			, COALESCE(T.WO_status, 'OPEN') AS WO_status
			, CASE WHEN T.OHS_NAME IS NULL THEN 'Not Assigned' ELSE T.OHS_NAME END AS OHS_NAME
	FROM
	(
		SELECT U.[User ID] AS AE
		FROM [dbo].[Examinetics$User Setup] U
			INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
		WHERE U.role_primary = 'ACCT_ADMIN'
			AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
	) A 
		LEFT OUTER JOIN
			(
				SELECT	AE
						, WO_No
						, SERVICE_END_DATE
						, WO_status
						, OHS_NAME
				FROM
				(
					SELECT	DISTINCT WOH.[Account Administrator] AS AE
							, WOH.No_ AS WO_No
							, WOH.[Service End Date] AS SERVICE_END_DATE
							, S.WO_status
							, STUFF(
								(	SELECT DISTINCT '; ' + OHS_NAME 
									FROM 
										(
											SELECT	DISTINCT RSE.[Work Order No_]	AS WO_No
													, LEFT(RES.Name, CHARINDEX(',', RES.Name) + 2) AS OHS_NAME
													FROM dbo.[Examinetics$Resource Schedule Entry] RSE
														INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																											AND RES.Blocked = 0
													WHERE RSE.Type = 1
														AND RSE.No_ <> ''
														AND RSE.Purpose = 'SHIFT'
										) T1
			
									WHERE T1.WO_No = WOH.No_ 
									FOR XML PATH('')),1,1,''
								) AS OHS_NAME
					FROM dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						LEFT OUTER JOIN
							(
								SELECT	WO_No
										, MAX(Date_Received_DCP) AS Date_Received_DCP
								FROM DataPipe_PROD.dbo.BATCH 
								GROUP BY WO_No
							) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, MAX(received_date) AS Mailroom_Recvd_Date
								FROM dbo.[Examinetics$Work Order Line]
								WHERE received_date <> '1753-01-01 00:00:00.000'
								GROUP BY [Work Order No_]
							) WOL ON WOL.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP  -- YTD for OPEN work orders
						AND (WOL.Mailroom_Recvd_Date IS NULL AND B.Date_Received_DCP IS NULL)
				) O
				WHERE O.WO_status = 'OPEN'
			) T ON T.AE = A.AE

--SELECT * FROM #TBL_TEMP 

INSERT INTO #TBL_OLD_WO
	SELECT	AE
			, WO_STATUS
			, SERVICE_END_DATE
			, LTRIM(RTRIM(WO_No)) + ' ' + LTRIM(RTRIM(OHS_NAME)) AS WO_OHS_NAME
	FROM
	(
		SELECT	DISTINCT A.AE
				, B.WO_STATUS
				, A.SERVICE_END_DATE
				, A.WO_No
				, A.OHS_NAME
		FROM #TBL_TEMP A
			INNER JOIN
				(
					SELECT	AE
							, WO_STATUS
							, MIN(SERVICE_END_DATE) AS OLDEST_WO_DATE
					FROM #TBL_TEMP
					GROUP BY AE, WO_STATUS
				) B ON B.AE = A.AE
					AND B.WO_STATUS = A.WO_STATUS
					AND B.OLDEST_WO_DATE = A.SERVICE_END_DATE
	) T

 -- SELECT * FROM #TBL_OLD_WO
 INSERT INTO #TBL_RANK
	SELECT	T.AE
			, T.WO_STATUS
			, 2 AS MATRIX_TYPE
			, COUNT(WO_No) AS RESULT
			, W.OLDEST_WO_DATE
			, COALESCE(W.WO_OHS_NAME, 'N/A') AS WO_OHS_NAME
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_OLD_WO W ON W.AE = T.AE
									AND W.WO_STATUS = T.WO_STATUS
	GROUP BY T.AE
			, T.WO_STATUS
			, W.OLDEST_WO_DATE
			, W.WO_OHS_NAME

SELECT * FROM #TBL_RANK
*/
/*
-------------------------------------------------------------------------------------------------------------------------------
-- XM_OHS_Rankings
-------------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP =  CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()), 101))

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	OHS_NAME			VARCHAR(65)
	, WO_No				VARCHAR(20)
	, SERVICE_END_DATE	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_OLD_WO') IS NOT NULL
	DROP TABLE #TBL_OLD_WO

CREATE TABLE #TBL_OLD_WO
(
	OHS_NAME			VARCHAR(65)
	, OLDEST_WO_DATE	DATETIME
	, WO_No				VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_RANK') IS NOT NULL
	DROP TABLE #TBL_RANK

CREATE TABLE #TBL_RANK
(
	OHS_NAME			VARCHAR(65)
	, MATRIX_TYPE		INT
	, RESULTS			DEC(10,2)
	, OLDEST_WO_DATE	DATETIME
	, WO_No				VARCHAR(20)
)

INSERT INTO #TBL_RANK
	SELECT	OHS_NAME
			, 1 AS MATRIX_TYPE
			, AVG(O.LAG_DAYS * 1.0) AS RESULTSS
			, NULL AS OLDEST_WO_DATE
			, NULL AS WO_No
	FROM
	(	
		SELECT	R.OHS_NAME
				, S.WO_status
				, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)) < 0 THEN 0
					ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)) END AS LAG_DAYS
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, MAX(Date_Received_DCP) AS Date_Received_DCP
					FROM DataPipe_PROD.dbo.BATCH 
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS Mailroom_Recvd_Date
					FROM dbo.[Examinetics$Work Order Line]
					WHERE received_date <> '1753-01-01 00:00:00.000'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	DISTINCT RSE.[Work Order No_]	AS WO_No
							, RES.Name						AS OHS_NAME
					FROM dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																			AND RES.Blocked = 0
					WHERE RSE.Type = 1
						AND RSE.No_ <> ''
						AND RSE.Purpose = 'SHIFT'
				) R ON R.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP -- Using Date Range criteria
			AND B.Date_Received_DCP IS NOT NULL
	) O
	WHERE WO_status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'CLOSED')
	GROUP BY O.OHS_NAME
	
--SELECT * FROM #TBL_RANK

--------------------------
-- Not Received
--------------------------
INSERT INTO #TBL_TEMP
	SELECT	OHS_NAME
			, WO_No
			, SERVICE_END_DATE
	FROM
	(
		SELECT	DISTINCT OHS_NAME
				, WOH.No_ AS WO_No
				, WOH.[Service End Date] AS SERVICE_END_DATE
				, S.WO_status
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	DISTINCT RSE.[Work Order No_]	AS WO_No
							, RES.Name						AS OHS_NAME
					FROM dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																			AND RES.Blocked = 0
					WHERE RSE.Type = 1
						AND RSE.No_ <> ''
						AND RSE.Purpose = 'SHIFT'
				) R ON R.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, MAX(Date_Received_DCP) AS Date_Received_DCP
					FROM DataPipe_PROD.dbo.BATCH 
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS Mailroom_Recvd_Date
					FROM dbo.[Examinetics$Work Order Line]
					WHERE received_date <> '1753-01-01 00:00:00.000'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND DATEADD(d, -8, @PARM_STOP)  -- YTD - 8 Days for NON-OPEN work orders
			AND (WOL.Mailroom_Recvd_Date IS NULL AND B.Date_Received_DCP IS NULL)
	) O
	WHERE O.WO_status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN')

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_OLD_WO
	SELECT	OHS_NAME
			, SERVICE_END_DATE
			, LTRIM(RTRIM(WO_No)) AS WO_No
	FROM
	(
		SELECT	DISTINCT A.OHS_NAME
				, A.SERVICE_END_DATE
				, A.WO_No
		FROM #TBL_TEMP A
			INNER JOIN
				(
					SELECT	OHS_NAME
							, MIN(SERVICE_END_DATE) AS OLDEST_WO_DATE
					FROM #TBL_TEMP
					GROUP BY OHS_NAME
				) B ON B.OHS_NAME = A.OHS_NAME
					AND B.OLDEST_WO_DATE = A.SERVICE_END_DATE
	) T

  --SELECT * FROM #TBL_OLD_WO
  
 INSERT INTO #TBL_RANK
	SELECT	T.OHS_NAME
			, 2 AS MATRIX_TYPE
			, COUNT(T.WO_No) AS RESULTS
			, W.OLDEST_WO_DATE
			, COALESCE(W.WO_No, 'N/A') AS WO_No
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_OLD_WO W ON W.OHS_NAME = T.OHS_NAME
	GROUP BY T.OHS_NAME
			, W.OLDEST_WO_DATE
			, COALESCE(W.WO_No, 'N/A')


SELECT	A.OHS_NAME
		, A.MATRIX_TYPE
		, 1 AS SORT_TYPE
		, A.RESULTS
		, A.OLDEST_WO_DATE
		, A.WO_No
FROM #TBL_RANK A
	INNER JOIN
	(
		SELECT DISTINCT TOP 5 RESULTS
		FROM #TBL_RANK
		WHERE MATRIX_TYPE = 1
		ORDER BY RESULTS DESC
	) B ON B.RESULTS = A.RESULTS
WHERE MATRIX_TYPE = 1

UNION ALL
SELECT	A.OHS_NAME
		, A.MATRIX_TYPE
		, 2 AS SORT_TYPE
		, A.RESULTS
		, A.OLDEST_WO_DATE
		, A.WO_No
FROM #TBL_RANK A
	INNER JOIN
	(
		SELECT DISTINCT TOP 5 RESULTS
		FROM #TBL_RANK
		WHERE MATRIX_TYPE = 1
		ORDER BY RESULTS
	) B ON B.RESULTS = A.RESULTS
WHERE MATRIX_TYPE = 1

UNION ALL
SELECT	A.OHS_NAME
		, A.MATRIX_TYPE
		, 1 AS SORT_TYPE
		, A.RESULTS
		, A.OLDEST_WO_DATE
		, A.WO_No
FROM #TBL_RANK A
	INNER JOIN
	(
		SELECT DISTINCT TOP 5 RESULTS
		FROM #TBL_RANK
		WHERE MATRIX_TYPE = 2
			AND RESULTS > 1
		ORDER BY RESULTS DESC
	) B ON B.RESULTS = A.RESULTS
WHERE MATRIX_TYPE = 2
*/


-------------------------------------------------------------------------------------------------------------------------------
-- XM_OHS_Matrix_Periods
-------------------------------------------------------------------------------------------------------------------------------
--DECLARE @PARM_START	DATETIME
--DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStop](DATEADD(d, -7, GETDATE()))

SELECT	OHS_NAME
		, PERIOD
		, COUNT(CASE WHEN LAG_DAYS IS NOT NULL THEN 1 END) AS WO_CT
		, SUM(LAG_DAYS) AS LAG_DAYS
FROM
(
	SELECT	RES.Name	AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS PERIOD
			, CASE	WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)) < 0 THEN 0
					ELSE COALESCE(DATEDIFF(DAY, S.Service_Date, COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)), 0) END AS LAG_DAYS
			, S.WO_Status
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE 
			INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
													AND RES.Blocked = 0
													AND RES.placeholder = 0
													AND RES.[Resource Group No_] <> 'OHS_TEMP'
													AND RES.Name NOT LIKE 'Nurse%'
				ON RSE.[Work Order No_] = WOH.No_
				AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'SHIFT'
		LEFT OUTER JOIN 
			(
				SELECT	WO_No
						, MAX(Date_Received_DCP) AS Date_Received_DCP
				FROM DataPipe_PROD.dbo.BATCH 
				GROUP BY WO_No
			) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MAX(received_date) AS Mailroom_Recvd_Date
				FROM dbo.[Examinetics$Work Order Line]
				WHERE received_date <> '1753-01-01 00:00:00.000'
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.No_
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
) T
GROUP BY OHS_NAME
		, PERIOD
ORDER BY OHS_NAME
		, PERIOD

/*
-------------------------------------------------------------------------------------------------------------------------------
-- XM_AE_Matrix_Periods
-------------------------------------------------------------------------------------------------------------------------------
--DECLARE @PARM_START	DATETIME
--DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(DAY, -7, GETDATE()))
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE()), GETDATE())))

SELECT	AE
		, PERIOD
		, COUNT(CASE WHEN LAG_DAYS IS NOT NULL THEN 1 END) AS WO_CT
		, SUM(LAG_DAYS) AS LAG_DAYS
		, SUM(WO_NOT_RECEIVED) AS WO_NOT_RECEIVED
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(GETDATE()) AS SHOW
FROM
(
	SELECT	A.AE	
			, A.WO_No
			, A.PERIOD
			, A.LAG_DAYS
			, CASE WHEN A.WO_status NOT IN ('CLOSED')
						AND A.Recvd_Date IS NULL 
						AND A.SERVICE_END_DATE <= CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()), 101))
						THEN 1 ELSE 0 END AS WO_NOT_RECEIVED
	FROM
	(
		SELECT	WOH.[Account Administrator]	AS AE
				, WOH.No_					AS WO_No
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service End Date]) AS PERIOD
				, WOH.[Service End Date]	AS SERVICE_END_DATE
				, COALESCE(Mailroom_Recvd_Date, B.Date_Received_DCP) AS Recvd_Date
				, S.WO_Status
				, CASE WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)) < 0 THEN 0
					ELSE COALESCE(DATEDIFF(DAY, S.Service_Date, COALESCE(WOL.Mailroom_Recvd_Date, B.Date_Received_DCP)), 0) END AS LAG_DAYS
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT U.[User ID] AS AE
					FROM [dbo].[Examinetics$User Setup] U
						INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
					WHERE U.role_primary = 'ACCT_ADMIN'
						AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
				) A ON A.AE = WOH.[Account Administrator]
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, MAX(Date_Received_DCP) AS Date_Received_DCP
					FROM DataPipe_PROD.dbo.BATCH 
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS Mailroom_Recvd_Date
					FROM dbo.[Examinetics$Work Order Line]
					WHERE received_date <> '1753-01-01 00:00:00.000'
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_status NOT IN ('LOST', 'CANCELLED')
	) A
) T
GROUP BY AE
		, PERIOD
ORDER BY AE
		, PERIOD
*/
/*
-------------------------------------------------------------------------------------------------------------------------------
-- XM_MissingWODetails
------------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP =  CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()), 101))

SELECT	OHS_NAME
		, AE
		, WO_No
		, SERVICE_END_DATE
		, WO_Status
FROM
(
	SELECT	DISTINCT WOH.[Account Administrator] AS AE
			, WOH.No_ AS WO_No
			, WOH.[Service End Date] AS SERVICE_END_DATE
			, WOL.Mailroom_Recvd_Date
			, B.Date_Received_DCP
			, S.WO_Status
			, STUFF(
				(	SELECT DISTINCT '; ' + OHS_NAME 
					FROM 
						(
							SELECT	DISTINCT RSE.[Work Order No_]	AS WO_No
									, LEFT(RES.Name, CHARINDEX(',', RES.Name) + 2) AS OHS_NAME
									FROM dbo.[Examinetics$Resource Schedule Entry] RSE
										INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																							AND RES.Blocked = 0
									WHERE RSE.Type = 1
										AND RSE.No_ <> ''
										AND RSE.Purpose = 'SHIFT'
						) T1
					WHERE T1.WO_No = WOH.No_ 
					FOR XML PATH('')),1,1,''
				) AS OHS_NAME
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	WO_No
						, MAX(Date_Received_DCP) AS Date_Received_DCP
				FROM DataPipe_PROD.dbo.BATCH 
				GROUP BY WO_No
			) B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MAX(received_date) AS Mailroom_Recvd_Date
				FROM dbo.[Examinetics$Work Order Line]
				WHERE received_date <> '1753-01-01 00:00:00.000'
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.No_
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND DATEADD(d, -8, @PARM_STOP)  -- YTD - 8 Days
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN')
		AND (WOL.Mailroom_Recvd_Date IS NULL AND B.Date_Received_DCP IS NULL)
) X
WHERE OHS_NAME IS NOT NULL
ORDER BY SERVICE_END_DATE
		, AE
*/