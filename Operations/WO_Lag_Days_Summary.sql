/*
--========================================================================================================================================
--	EXAM_PROD
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_GROUP	VARCHAR(20)

SET @PARM_START	= '1/1/2017'
SET @PARM_STOP	= '2/1/2017'
SET @PARM_GROUP	= 'OHS'

IF @PARM_GROUP = 'OHS'
BEGIN
	SELECT	WOH.[Account Administrator]		AS AE
			, R.OHS_NAME					AS OHS_NAME
			, C.[Company No_]				AS COMPANY_NO
			, C.[Company Name]				AS COMPANY_NAME
			, C.No_							AS CUSTOMER_NO
			, C.Name						AS CUSTOMER_NAME
			, WOH.No_						AS NAV_WO_No
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service End Date])	AS PERIOD
			, DATEADD(d, - DATEPART(dw, WOH.[Service End Date]) + 1, WOH.[Service End Date]) AS WE
			, WOH.[Service End Date]		AS SERVICE_END_DATE
			, B.WO_No						AS DP_WO_No
			, B.BATCH_ID					AS BATCH_ID
			, B.Date_Received_DCP			AS Date_Received_DCP
			, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
				ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
			, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS WO_NOT_RECEIVED
			, CASE WHEN @PARM_GROUP = 'OHS' THEN R.OHS_NAME
				WHEN @PARM_GROUP = 'AE' THEN WOH.[Account Administrator] END AS GROUP_OPTION
	FROM dbo.[Examinetics$Work Order Header] WOH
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
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
END
ELSE
IF @PARM_GROUP = 'AE'
BEGIN
	SELECT	AE
			, CASE WHEN OHS_NAME_LIST IS NULL THEN 'No OHS Assigned' ELSE OHS_NAME_LIST END AS OHS_NAME
			, COMPANY_NO
			, COMPANY_NAME
			, CUSTOMER_NO
			, CUSTOMER_NAME
			, NAV_WO_No
			, PERIOD
			, WE
			, SERVICE_END_DATE
			, DP_WO_No
			, BATCH_ID
			, Date_Received_DCP
			, LAG_DAYS
			, WO_NOT_RECEIVED
			, GROUP_OPTION
FROM
(
	SELECT	DISTINCT A.AE							AS AE
			--, R.OHS_NAME					AS OHS_NAME
			, STUFF(
				(	SELECT ', ' + R.OHS_NAME
					FROM 
					(
						SELECT	DISTINCT RES.Name AS OHS_NAME
								, RSE.[Work Order No_]	AS WO_No
						FROM dbo.[Examinetics$Resource Schedule Entry] RSE
							INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
																				AND RES.Blocked = 0
						WHERE RSE.Type = 1
							AND RSE.No_ <> ''
							AND RSE.Purpose = 'SHIFT'
					) R
					WHERE R.WO_No = WOH.No_
					FOR XML PATH('')),1,1,''
				) AS OHS_NAME_LIST

			, C.[Company No_]				AS COMPANY_NO
			, C.[Company Name]				AS COMPANY_NAME
			, C.No_							AS CUSTOMER_NO
			, C.Name						AS CUSTOMER_NAME
			, WOH.No_						AS NAV_WO_No
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service End Date])	AS PERIOD
			, DATEADD(d, - DATEPART(dw, WOH.[Service End Date]) + 1, WOH.[Service End Date]) AS WE
			, WOH.[Service End Date]		AS SERVICE_END_DATE
			, B.WO_No						AS DP_WO_No
			, B.BATCH_ID					AS BATCH_ID
			, B.Date_Received_DCP			AS Date_Received_DCP
			, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
				ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
			, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS WO_NOT_RECEIVED
			, CASE WHEN @PARM_GROUP = 'OHS' THEN R.OHS_NAME
				WHEN @PARM_GROUP = 'AE' THEN WOH.[Account Administrator] END AS GROUP_OPTION
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN
		(
			SELECT [User ID] AS AE
			FROM [dbo].[Examinetics$User Setup]
			WHERE role_primary = 'ACCT_ADMIN'
				AND [User ID] NOT IN ('RHOLLEY', 'MTROIANO', 'NIYKO.BAKER', 'KIM.RITTER')
		) A ON A.AE = WOH.[Account Administrator]

		LEFT OUTER JOIN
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
		LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
) T
END
*/
/*
--========================================================================================================================================
--	OHS_Matrix_Periods
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStop](DATEADD(d, -7, GETDATE()))

SELECT	OHS_NAME
		, PERIOD
		, AVG(LAG_DAYS * 1.0) AS LAG_DAYS
FROM
(
	SELECT	RES.Name	AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service End Date]) AS PERIOD
			, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
				ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																			AND RSE.Type = 1
																			AND RSE.No_ <> ''
																			AND RSE.Purpose = 'SHIFT'
		INNER JOIN dbo.[Examinetics$resource] RES ON RES.No_ = RSE.No_
															AND RES.Blocked = 0
		LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE [Service End Date] BETWEEN @PARM_START AND @PARM_STOP
) T
GROUP BY OHS_NAME
		, PERIOD
ORDER BY OHS_NAME
*/
/*
--========================================================================================================================================
--	OHS_Rankings
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= CONVERT(DATETIME, CONVERT(DATE, DATEADD(wk, -4, DATEADD(d, - DATEPART(dw, GETDATE() - 1), GETDATE()))))
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE())))


DECLARE @TBL_TOP_BOTTOM TABLE
(
	OHS_NAME	VARCHAR(30)
	, LAG_DAYS				DEC(10,2)
	, WO_NOT_RECEIVED		INT
	, RANK_LAG_DAYS			INT
	, RANK_WO_NOT_RECEIVED	INT
)

INSERT INTO @TBL_TOP_BOTTOM
	SELECT	OHS_NAME
			, AVG(LAG_DAYS * 1.0) AS LAG_DAYS
			, SUM(WO_NOT_RECEIVED) AS WO_NOT_RECEIVED
			, RANK() OVER (ORDER BY AVG(LAG_DAYS * 1.0)) AS RANK_LAG_DAYS
			, RANK() OVER (ORDER BY SUM(WO_NOT_RECEIVED)) AS RANK_WO_NOT_RECEIVED
	FROM
	(
		SELECT	R.OHS_NAME						AS OHS_NAME
				, WOH.No_						AS WO_No
				, B.BATCH_ID					AS BATCH_ID
				, WOH.[Service End Date]		AS SERVICE_END_DATE
				, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
					ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
				, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS WO_NOT_RECEIVED
		FROM dbo.[Examinetics$Work Order Header] WOH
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
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B	ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE [Service End Date] BETWEEN @PARM_START AND @PARM_STOP
	) T
	GROUP BY OHS_NAME

--SELECT * FROM @TBL_TOP_BOTTOM ORDER BY RANK_WO_NOT_RECEIVED DESC

DECLARE @RANK_LAG_DAYS		INT
DECLARE @RANK_WO_RECEIVED	INT
SET @RANK_LAG_DAYS = (SELECT MAX(RANK_LAG_DAYS) FROM @TBL_TOP_BOTTOM)
SET @RANK_WO_RECEIVED = (SELECT MAX(RANK_WO_NOT_RECEIVED) FROM @TBL_TOP_BOTTOM)

	SELECT	A.OHS_NAME
			, A.LAG_DAYS AS RESULTS
			, A.RANK_LAG_DAYS AS RK
			, 1 AS MATRIX_TYPE
			, 1 AS TYPE
	FROM @TBL_TOP_BOTTOM A
		INNER JOIN
		(
			SELECT DISTINCT TOP 5 RANK_LAG_DAYS
			FROM @TBL_TOP_BOTTOM
			ORDER BY RANK_LAG_DAYS DESC
		) B ON B.RANK_LAG_DAYS = A.RANK_LAG_DAYS

	UNION ALL
	SELECT	OHS_NAME
			, LAG_DAYS AS RESULTS
			, RANK_LAG_DAYS AS RK
			, 1 AS MATRIX_TYPE
			, 2 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_LAG_DAYS <= 5

	UNION ALL
	SELECT	A.OHS_NAME
			, A.WO_NOT_RECEIVED AS RESULTS
			, A.RANK_WO_NOT_RECEIVED AS RK
			, 2 AS MATRIX_TYPE
			, 1 AS TYPE
	FROM @TBL_TOP_BOTTOM A
		INNER JOIN
			(
				SELECT DISTINCT TOP 5 RANK_WO_NOT_RECEIVED
				FROM @TBL_TOP_BOTTOM
				ORDER BY RANK_WO_NOT_RECEIVED DESC
			) B ON B.RANK_WO_NOT_RECEIVED = A.RANK_WO_NOT_RECEIVED

	UNION ALL
	SELECT	OHS_NAME
			, WO_NOT_RECEIVED AS RESULTS
			, RANK_WO_NOT_RECEIVED AS RK
			, 2 AS MATRIX_TYPE
			, 2 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_WO_NOT_RECEIVED <= 5
*/
/*
--========================================================================================================================================
--	AE_Rankings
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= CONVERT(DATETIME, CONVERT(DATE, DATEADD(wk, -4, DATEADD(d, - DATEPART(dw, GETDATE() - 1), GETDATE()))))
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE())))

DECLARE @TBL_TOP_BOTTOM TABLE
(
	AE					VARCHAR(30)
	, LAG_DAYS				DEC(10,2)
	, WO_NOT_RECEIVED		INT
	, RANK_LAG_DAYS			INT
	, RANK_WO_NOT_RECEIVED	INT
)

INSERT INTO @TBL_TOP_BOTTOM
	SELECT	AE
			, AVG(LAG_DAYS * 1.0) AS LAG_DAYS
			, SUM(WO_NOT_RECEIVED) AS WO_NOT_RECEIVED
			, RANK() OVER (ORDER BY AVG(LAG_DAYS * 1.0)) AS RANK_LAG_DAYS
			, RANK() OVER (ORDER BY SUM(WO_NOT_RECEIVED)) AS RANK_WO_NOT_RECEIVED
	FROM
	(
		SELECT	WOH.[Account Administrator]	AS AE
				, WOH.No_					AS WO_No
				, B.BATCH_ID				AS BATCH_ID
				, WOH.[Service End Date]	AS SERVICE_END_DATE
				, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
					ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
				, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS WO_NOT_RECEIVED
		FROM dbo.[Examinetics$Work Order Header] WOH
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			INNER JOIN
				(
					SELECT [User ID] AS AE
					FROM [dbo].[Examinetics$User Setup]
					WHERE role_primary = 'ACCT_ADMIN'
						AND [User ID] NOT IN ('RHOLLEY', 'MTROIANO', 'NIYKO.BAKER', 'KIM.RITTER')
				) A ON A.AE = WOH.[Account Administrator]
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
	) EX 
	GROUP BY AE

--SELECT * FROM @TBL_TOP_BOTTOM ORDER BY AE

DECLARE @RANK_LAG_DAYS		INT
DECLARE @RANK_WO_RECEIVED	INT
SET @RANK_LAG_DAYS = (SELECT MAX(RANK_LAG_DAYS) FROM @TBL_TOP_BOTTOM)
SET @RANK_WO_RECEIVED = (SELECT MAX(RANK_WO_NOT_RECEIVED) FROM @TBL_TOP_BOTTOM)

	SELECT	AE
			, LAG_DAYS AS RESULTS
			, RANK_LAG_DAYS AS RK
			, 1 AS MATRIX_TYPE
			, 1 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_LAG_DAYS BETWEEN (@RANK_LAG_DAYS - 4) AND @RANK_LAG_DAYS

	UNION ALL
	SELECT	AE
			, LAG_DAYS AS RESULTS
			, RANK_LAG_DAYS AS RK
			, 1 AS MATRIX_TYPE
			, 2 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_LAG_DAYS <= 5

	UNION ALL
	SELECT	AE
			, WO_NOT_RECEIVED AS RESULTS
			, RANK_WO_NOT_RECEIVED AS RK
			, 2 AS MATRIX_TYPE
			, 1 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_WO_NOT_RECEIVED BETWEEN (@RANK_WO_RECEIVED - 4) AND @RANK_WO_RECEIVED

	UNION ALL
	SELECT	AE
			, WO_NOT_RECEIVED AS RESULTS
			, RANK_WO_NOT_RECEIVED AS RK
			, 2 AS MATRIX_TYPE
			, 2 AS TYPE
	FROM @TBL_TOP_BOTTOM
	WHERE RANK_WO_NOT_RECEIVED <= 5
*/
--========================================================================================================================================
--	AE_Matrix_Periods
--========================================================================================================================================
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStart](DATEADD(d, -7, GETDATE()))
SET @PARM_STOP	= MIS_Reports.[dbo].[uf_NAV_AccountingPeriodYearStop](DATEADD(d, -7, GETDATE()))

SELECT	AE
		, PERIOD
		, AVG(LAG_DAYS * 1.0) AS LAG_DAYS
FROM
(
	SELECT	WOH.[Account Administrator]	AS AE
			, WOH.No_					AS WO_No
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service End Date]) AS PERIOD
			, WOH.[Service End Date]	AS SERVICE_END_DATE
			, B.BATCH_ID				AS BATCH_ID
			, CASE WHEN DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) < 0 THEN 0
				ELSE DATEDIFF(d, WOH.[Service End Date], COALESCE(B.Date_Received_DCP, GETDATE())) END AS LAG_DAYS
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN
			(
				SELECT [User ID] AS AE
				FROM EXAM_PROD.[dbo].[Examinetics$User Setup]
				WHERE role_primary = 'ACCT_ADMIN'
					AND [User ID] NOT IN ('RHOLLEY', 'MTROIANO', 'NIYKO.BAKER', 'KIM.RITTER')
			) A ON A.AE = WOH.[Account Administrator]
		LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE [Service End Date] BETWEEN @PARM_START AND @PARM_STOP
) T
GROUP BY AE
		, PERIOD
ORDER BY AE
		, PERIOD


