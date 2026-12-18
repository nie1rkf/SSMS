DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Service_Type	VARCHAR(20)

SET @PARM_START = '1/1/2015'
SET @PARM_STOP = '7/23/2016'
SET @PARM_Service_Type = 'AUDIO'

--=================================================================================================
DECLARE @REC_WO_No			VARCHAR(20)
DECLARE @REC_LAG_DCP_WE		DATETIME
DECLARE @REC_DCP_WE			DATETIME
DECLARE @REC_BATCH_CT		INT
DECLARE @REC_RECEIVED_CT	INT
DECLARE @REC_RUNNINGTOTAL	INT
--=================================================================================================

IF OBJECT_ID('tempdb..#TBL_WE') IS NOT NULL
    DROP TABLE #TBL_WE

CREATE TABLE #TBL_WE
(
	WE	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
    DROP TABLE #TBL_WOs

CREATE TABLE #TBL_WOs
(
	WO_No					VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, WE					DATETIME
	, WO_WE					DATETIME
	, INV_WE				DATETIME
	, RPR_Revenue			DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_BATCH_INFO') IS NOT NULL
    DROP TABLE #TBL_BATCH_INFO

CREATE TABLE #TBL_BATCH_INFO
(
	WO_No				VARCHAR(20)
	, DCP_WE			DATETIME
	, BATCH_CT			INT
	, RECEIVED_CT		INT
	, RUNNINGTOTAL		INT
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, LAG_DCP_WE		DATETIME
	, DCP_WE			DATETIME
	, BATCH_CT			INT
	, RECEIVED_CT		INT
	, RUNNINGTOTAL		INT
)

;WITH CTE_WE
AS
(
	--SELECT DATEADD(DAY, 6, dbo.uf_NAV_AccountingPeriodYearStart(GETDATE())) AS WE
	SELECT DATEADD(WEEK, -18, DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_STOP), @PARM_STOP)) AS WE

	UNION ALL
	SELECT DATEADD(WEEK, 1, WE) AS WE
	FROM CTE_WE
	WHERE DATEADD(WEEK, 1, WE) <= DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_STOP), @PARM_STOP)
)
INSERT INTO #TBL_WE
	SELECT	WE
	FROM CTE_WE

INSERT INTO #TBL_WOs
	SELECT	X.WO_No
			, X.Service_Type
			, T.WE
			, X.WO_WE
			, X.INV_WE
			, X.Invoiced_RPR_Revenue AS RPR_Revenue
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, WOH.service_type AS Service_Type
				, DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) AS WO_WE
				, DATEADD(DAY, 7 - DATEPART(WEEKDAY, INV.Posting_Date), INV.Posting_Date) AS INV_WE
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
		AND T.WE <> X.WO_WE
		AND X.Invoiced_RPR_Revenue > 0

	UNION ALL
	SELECT	X.WO_No
			, X.Service_Type
			, T.WE
			, X.WO_WE
			, X.INV_WE
			, X.RPR_Revenue - X.Invoiced_RPR_Revenue AS RPR_Revenue
	FROM
	(
		SELECT	DISTINCT WOH.No_ AS WO_No
				, S.WO_Status
				, WOH.service_type AS Service_Type
				, DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) AS WO_WE
				, CASE	WHEN S.WO_Status = 'CLOSED' AND INV.Invoice_No = '' AND S.Service_Date < '1/1/2016' THEN DATEADD(DAY, 7 - DATEPART(WEEKDAY, S.Service_Date), S.Service_Date) 
						WHEN S.WO_Status = 'CLOSED' AND INV.Invoice_No <> '' THEN DATEADD(DAY, 7 - DATEPART(WEEKDAY, INV.Posting_Date), INV.Posting_Date) 
						ELSE NULL END AS INV_WE
				, S.Service_Date
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL') AS RPR_Revenue	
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
		AND T.WE <> X.WO_WE
		AND X.RPR_Revenue - X.Invoiced_RPR_Revenue > 0

--select * From #TBL_WOs WHERE WO_No = '329050'

INSERT #TBL_BATCH_INFO
	SELECT	T.WO_No
			, T.DCP_WE
			, T.BATCH_CT
			, T.RECEIVED_CT
			, SUM(T.RECEIVED_CT) OVER (PARTITION BY T.WO_No ORDER BY T.DCP_WE) AS RUNNINGTOTAL
	FROM
	(
		SELECT	X.WO_No
				, X.DCP_WE
				, X.BATCH_CT
				, SUM(X.RECEIVED_CT) AS RECEIVED_CT
		FROM
		(
			SELECT	R.WO_No
					, R.BATCH_ID
					, COALESCE(DATEADD(DAY, 7 - DATEPART(WEEKDAY, R.Date_Received_DCP), CONVERT(DATETIME, CONVERT(DATE, R.Date_Received_DCP)))
								, DATEADD(DAY, 7 - DATEPART(WEEKDAY, R.Date_Created), CONVERT(DATETIME, CONVERT(DATE, R.Date_Created)))) AS DCP_WE
					, F.BATCH_CT
					, CASE	WHEN WO.Service_Type = 'PROSVCS' AND R.Source_Type = 'ONLINE' THEN 1
							WHEN WO.Service_Type = 'DATASVCS' AND R.Source_Type = '3RD_PARTY' THEN 1
							WHEN R.Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END AS RECEIVED_CT
			FROM DataPipe_PROD.dbo.BATCH R
				INNER JOIN
					(
						SELECT	DISTINCT WO_No
								, Service_Type
						FROM #TBL_WOs
					) WO ON WO.WO_No = R.WO_No
				INNER JOIN
					(
						SELECT	WO_No
								, COUNT(*) AS BATCH_CT
						FROM DataPipe_PROD.dbo.BATCH 
						GROUP BY WO_No
					)F ON F.WO_No = R.WO_No
		) X
		GROUP BY X.WO_No
				, X.DCP_WE
				, X.BATCH_CT
	) T

-- Insert the MIN WE based of #TBL_WE if it does not exist in the #TBL_BATCH_INFO
INSERT #TBL_BATCH_INFO
	SELECT	F.WO_No
			, (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE) AS DCP_WE
			, F.BATCH_CT
			, F.RECEIVED_CT
			, F.RUNNINGTOTAL
	FROM #TBL_BATCH_INFO F
		INNER JOIN
			(	-- Get the previous record entry to insert as the MIN(WE)
				SELECT	D.WO_No
						, MAX(D.DCP_WE) AS MAX_DCP_WE
				FROM #TBL_BATCH_INFO D
					INNER JOIN
						(
							SELECT WO_No
							FROM #TBL_BATCH_INFO
							WHERE WO_No NOT IN (SELECT A.WO_No -- Eliminate any records that already have the MIN(WE)
												FROM #TBL_BATCH_INFO A
														INNER JOIN
															(	-- Eliminate any records outside the #TBL_WE table
																SELECT	WO_No
																FROM #TBL_BATCH_INFO
																GROUP BY WO_No
																HAVING MAX(DCP_WE) >= (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE)
																	AND MIN(DCP_WE) <= (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE)
															) B ON B.WO_No = A.WO_No
												WHERE A.DCP_WE = (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE))
								GROUP BY WO_No
								HAVING MAX(DCP_WE) >= (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE)
									AND MIN(DCP_WE) <= (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE)
						) C ON C.WO_No = D.WO_No
					AND DCP_WE < (SELECT MIN(WE) AS MIN_WE FROM #TBL_WE)
				GROUP BY D.WO_No
			) E ON E.WO_No = F.WO_No
				AND E.MAX_DCP_WE = F.DCP_WE

INSERT INTO #TBL_TEMP
	SELECT	WO_No
			, LAG(DCP_WE) OVER (PARTITION BY WO_No ORDER BY DCP_WE) AS LAG_DCP_WE
			, DCP_WE
			, BATCH_CT
			, RECEIVED_CT
			, RUNNINGTOTAL
	FROM #TBL_BATCH_INFO

	DECLARE Cursor_RKF cursor FOR
		SELECT	WO_No			
				, LAG_DCP_WE	
				, DCP_WE		
				, BATCH_CT		
				, RECEIVED_CT	
				, RUNNINGTOTAL	
		FROM #TBL_TEMP
		ORDER BY WO_No
				, DCP_WE

	    OPEN Cursor_RKF
	    FETCH NEXT
		FROM Cursor_RKF
		INTO @REC_WO_No, @REC_LAG_DCP_WE, @REC_DCP_WE, @REC_BATCH_CT, @REC_RECEIVED_CT, @REC_RUNNINGTOTAL

		WHILE (@@FETCH_STATUS <> -1)
		BEGIN
			DECLARE @VAR_DCP_WE	DATETIME
			SET @VAR_DCP_WE = DATEADD(DAY, 7, @REC_LAG_DCP_WE)

			WHILE @VAR_DCP_WE < @REC_DCP_WE
			BEGIN

				INSERT INTO #TBL_BATCH_INFO
					SELECT	@REC_WO_No
							, @VAR_DCP_WE
							, @REC_BATCH_CT
							, @REC_RECEIVED_CT
							, @REC_RUNNINGTOTAL

				SET @VAR_DCP_WE = DATEADD(DAY, 7, @VAR_DCP_WE)


			END

				FETCH NEXT
				FROM Cursor_RKF
				INTO @REC_WO_No, @REC_LAG_DCP_WE, @REC_DCP_WE, @REC_BATCH_CT, @REC_RECEIVED_CT, @REC_RUNNINGTOTAL
		END
			-- Release cursor
	CLOSE Cursor_RKF
	DEALLOCATE Cursor_RKF


SELECT	A.WE
		, B.DCP_WE	
		, A.INV_WE
		, A.WO_No			
		, A.Service_Type	
		, A.RPR_Revenue	
		, COALESCE(B.BATCH_CT, 0)		AS BATCH_CT
		, COALESCE(B.RUNNINGTOTAL, 0)	AS RUNNINGTOTAL
		, CASE	WHEN COALESCE(B.BATCH_CT, 0) = 0 OR COALESCE(B.RUNNINGTOTAL, 0) = 0 THEN 'Not Received'
				WHEN COALESCE(B.BATCH_CT, 0) <> COALESCE(B.RUNNINGTOTAL, 0) THEN 'Partial'
				WHEN COALESCE(B.BATCH_CT, 0) = COALESCE(B.RUNNINGTOTAL, 0) AND COALESCE(B.BATCH_CT, 0) > 0 THEN 'Received' END AS DATAPACK_STATUS
FROM #TBL_WOs A
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, DCP_WE AS WE
					, DCP_WE
					, BATCH_CT			
					, RUNNINGTOTAL		
			FROM #TBL_BATCH_INFO X
			UNION ALL
			SELECT	WO_No
					, T.WE
					, DCP_WE
					, BATCH_CT			
					, RUNNINGTOTAL
			FROM
			(
				SELECT	A.WO_No
						, A.DCP_WE
						, A.BATCH_CT			
						, A.RUNNINGTOTAL		
				FROM #TBL_BATCH_INFO A
					INNER JOIN
						(
							SELECT WO_No
									, MAX(DCP_WE) AS MAX_DCP_WE
							FROM #TBL_BATCH_INFO
							GROUP BY WO_No
						) B ON B.WO_No = A.WO_No
							AND B.MAX_DCP_WE = A.DCP_WE
			) C
				CROSS JOIN #TBL_WE T
			WHERE T.WE > C.DCP_WE
			
		) B ON B.WO_No = A.WO_No
			AND B.WE = A.WE
WHERE A.WE = '7/23/2016'
ORDER BY A.WO_No
		, A.WE
		, A.WO_WE
		, B.DCP_WE	
		, A.INV_WE
		, B.RUNNINGTOTAL
