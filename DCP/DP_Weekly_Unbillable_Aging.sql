
DECLARE @PARM_START				DATETIME
DECLARE @PARM_STOP				DATETIME
DECLARE @PARM_Service_Type		VARCHAR(20)
DECLARE @PARM_WO_WE_No			INT

SET @PARM_START			= '1/1/2015'
SET @PARM_STOP			= '7/22/2016'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_WO_WE_No		= 6

IF OBJECT_ID('tempdb..#TBL_WE') IS NOT NULL
    DROP TABLE #TBL_WE

CREATE TABLE #TBL_WE
(
	WE	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_RPR') IS NOT NULL
    DROP TABLE #TBL_RPR

CREATE TABLE #TBL_RPR
(
	Service_Type		VARCHAR(20)
	, WO_WE					DATETIME
	, Total_RPR_Revenue	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
    DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	WE					DATETIME
	, WO_WE				DATETIME
	, INV_WE			DATETIME
	, WO_No				VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, RPR_Revenue		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Service_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_WE				DATETIME
	, WO_WE_No			INT
	, WO_No_CT			INT
	, Total_RPR_Revenue	DEC(10,2)
	, RPR_Revenue		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Service_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_WE				DATETIME
	, WO_WE_No			INT
	, WO_No_CT			INT
	, Total_RPR_Revenue	DEC(10,2)
	, RPR_Revenue		DEC(10,2)
)

;WITH CTE_WE
AS
(
	SELECT DATEADD(DAY, 6, dbo.uf_NAV_AccountingPeriodYearStart(GETDATE())) AS WE
	--SELECT DATEADD(WEEK, -18, DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_STOP), @PARM_STOP)) AS WE

	UNION ALL
	SELECT DATEADD(WEEK, 1, WE) AS WE
	FROM CTE_WE
	WHERE DATEADD(WEEK, 1, WE) <= DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_STOP), @PARM_STOP)
)

INSERT INTO #TBL_WE
	SELECT	WE
	FROM CTE_WE

INSERT INTO #TBL_RPR
	SELECT	Service_Type
			, WO_WE
			, SUM(Total_RPR_Revenue) AS Total_RPR_Revenue
	FROM
	(
		SELECT	WOH.service_type AS Service_Type
				, DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) AS WO_WE
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL') AS Total_RPR_Revenue	
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') --, 'CLOSED')
			AND WOH.[Service_type] IN (@PARM_Service_Type) --('AUDIO', 'MMP', 'DATASVCS', 'PROSVCS') --
	) X
		INNER JOIN #TBL_WE T ON T.WE = X.WO_WE
	GROUP BY Service_Type
			, WO_WE

INSERT INTO #TBL_WOs
	SELECT	T.WE
			, X.WO_WE
			, X.INV_WE
			, X.WO_No
			, X.Service_Type
			, X.Invoiced_RPR_Revenue AS RPR_Revenue
	FROM
	(
		SELECT	 DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) AS WO_WE
				, DATEADD(DAY, 7 - DATEPART(WEEKDAY, INV.Posting_Date), INV.Posting_Date) AS INV_WE
				, WOH.No_ AS WO_No
				, WOH.service_type AS Service_Type
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', 'INVOICEONLY', 'ALL') AS Invoiced_RPR_Revenue
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT WOL.[Work Order No_]	AS WO_No
							, SIH.[Posting Date]			AS Posting_Date
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL 
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.No_= WOL.[Invoice No_]
				) INV ON INV.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') --, 'CLOSED')
			AND WOH.[Service_type] IN (@PARM_Service_Type) --('AUDIO', 'MMP', 'DATASVCS', 'PROSVCS') --
	) X
	CROSS JOIN #TBL_WE T
	WHERE T.WE >= X.WO_WE
		AND (X.INV_WE IS NULL OR X.INV_WE >= T.WE)
		AND (X.INV_WE <> T.WE OR INV_WE IS NULL)
		--AND T.WE <> X.WO_WE
		AND X.Invoiced_RPR_Revenue > 0

	UNION ALL
	SELECT	T.WE
			, X.WO_WE
			, X.INV_WE
			, X.WO_No
			, X.Service_Type
			, X.Total_RPR_Revenue - X.Invoiced_RPR_Revenue AS RPR_Revenue
	FROM
	(
		SELECT	DISTINCT DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) AS WO_WE
				, CASE	WHEN S.WO_Status = 'CLOSED' AND INV.Invoice_No = '' AND S.Service_Date < '1/1/2016' THEN DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) 
						WHEN S.WO_Status = 'CLOSED' AND INV.Invoice_No <> '' THEN DATEADD(DAY, 7 - DATEPART(WEEKDAY, INV.Posting_Date), INV.Posting_Date) 
						ELSE NULL END AS INV_WE
				, WOH.No_ AS WO_No
				, WOH.service_type AS Service_Type
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL') AS Total_RPR_Revenue	
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', 'INVOICEONLY', 'ALL') AS Invoiced_RPR_Revenue
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT WOL.[Work Order No_]	AS WO_No
							, [Invoice No_] AS Invoice_No
							, SIH.[Posting Date] AS Posting_Date
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL 
						LEFT OUTER JOIN  EXAM_PROD.dbo.[Examinetics$Sales Invoice Header] SIH 
								ON SIH.No_= WOL.[Invoice No_]
					WHERE WOL.[Billing Option] = 'BILLABLE'
						AND WOL.Amount > 0
				) INV ON INV.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') -- 'CLOSED'
			AND WOH.[Service_type] IN (@PARM_Service_Type) --('AUDIO', 'MMP', 'DATASVCS', 'PROSVCS')
	) X
	CROSS JOIN #TBL_WE T
	WHERE T.WE >= X.WO_WE
		AND (X.INV_WE IS NULL OR X.INV_WE >= T.WE)
		AND (X.INV_WE <> T.WE OR INV_WE IS NULL)
		--AND T.WE <> X.WO_WE
		AND X.Total_RPR_Revenue - X.Invoiced_RPR_Revenue > 0

INSERT INTO #TBL_TEMP
	SELECT	A.Service_Type
			, A.WE
			, A.WO_WE
			, ROW_NUMBER() OVER (PARTITION BY A.Service_type, A.WE ORDER BY A.WE DESC, A.WO_WE DESC) AS WO_WE_No
			, COUNT(A.WO_No) AS WO_No_CT	
			, R.Total_RPR_Revenue
			, SUM(A.RPR_Revenue) AS RPR_Revenue
	FROM #TBL_WOs A
		INNER JOIN #TBL_RPR R ON R.Service_Type = A.Service_Type
							AND R.WO_WE = A.WO_WE
	GROUP BY A.Service_Type
			, A.WE
			, A.WO_WE
			, R.Total_RPR_Revenue

INSERT INTO #TBL_FINAL
	SELECT	Service_Type
			, WE
			, WO_WE
			, WO_WE_No
			, WO_No_CT
			, Total_RPR_Revenue
			, RPR_Revenue
	FROM #TBL_TEMP
	WHERE WO_WE_No <= @PARM_WO_WE_No

INSERT INTO #TBL_FINAL
	SELECT	Service_Type
			, WE
			, '1/1/2000' AS WO_WE
			, @PARM_WO_WE_No + 1 AS WO_WE_No
			, SUM(WO_No_CT) AS WO_No_CT
			, SUM(Total_RPR_Revenue) AS Total_RPR_Revenue
			, SUM(RPR_Revenue) AS RPR_Revenue
	FROM #TBL_TEMP
	WHERE WO_WE_No > @PARM_WO_WE_No
	GROUP BY Service_Type
			, WE
	
SELECT *
FROM #TBL_FINAL
ORDER BY Service_Type
		, WE DESC
		, WO_WE DESC




/*
SELECT	*
FROM #TBL_WOs
WHERE WE = '7/23/2016'
	AND WO_WE = '7/16/2016'
ORDER BY WO_No

SELECT	*
FROM #TBL_WOs
WHERE WE = '7/16/2016'
	AND WO_WE = '7/16/2016'
ORDER BY WO_No
*/

--SELECT	setting AS Service_Type
--FROM EXAM_PROD.dbo.Examinetics$Option_Settings
--WHERE type = 'SVCTYPE'