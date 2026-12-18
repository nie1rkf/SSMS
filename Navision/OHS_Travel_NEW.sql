DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_plan		VARCHAR(20)
DECLARE @PARM_service	VARCHAR(20)
DECLARE @PARM_DEPT		NVARCHAR(800)

--SET @PARM_START = '12/30/2012'
--SET @PARM_STOP = '12/28/2013'
--SET @PARM_plan = '2013_Q2_REFORECAST'

SET @PARM_START = '12/29/2013'
SET @PARM_STOP = '12/27/2014'
SET @PARM_plan = '2014_PLAN'
--SET @PARM_START = '5/25/2014'
--SET @PARM_STOP = '6/28/2014'


SET @PARM_DEPT = 'AD'
--SET @PARM_DEPT = 'MS'

DECLARE @PARM_N0 VARCHAR(20)
DECLARE @PARM_N2 VARCHAR(20)
DECLARE @PARM_C0 VARCHAR(20)
DECLARE @PARM_C2 VARCHAR(20)
DECLARE @PARM_P1 VARCHAR(20)

SET @PARM_N0 = '#,0 ;(#,0)'
SET @PARM_N2 = '#,0.0 ;(#,0.0)'
SET @PARM_C0 = 'C0'
SET @PARM_C2 = 'C2'
SET @PARM_P1 = 'P1'

DECLARE @TBL_FINAL TABLE
(
	Plan_Value				VARCHAR(20)
	, Plan_Sort				INT
	, Yr					INT
	, Period				INT
	, Dept					VARCHAR(20)
	, Dept_Description		VARCHAR(20)
	, Booked_Days			DEC(10,4)
	, Booked_Flag			DEC(10,4)
	, Tickets				DEC(10,4)
	, Cost					DEC(10,4)
	, Avg_Cost				DEC(10,4)
	, Change_Fees			DEC(10,4)
	, Pct_Ticket_Change		DEC(10,4)
	, Exchange_Ticket_Amt	DEC(10,4)
)

DECLARE @TBL_AIRFILE TABLE
(
	Plan_Sort				INT
	, Yr					INT
	, Period				INT
	, Dept					VARCHAR(20)
	, Booked_Days			DEC(10,4)
	, Booked_Flag			DEC(10,4)
	, Tickets				DEC(10,4)
	, Cost					DEC(10,4)
	, Avg_Cost				DEC(10,4)
	, Change_Fees			DEC(10,4)
	, Pct_Ticket_Change		DEC(10,4)
	, Exchange_Ticket_Amt	DEC(10,4)
)	

-------------------------------------------------------------------------------------------------							
-- Create base table for report
-------------------------------------------------------------------------------------------------
INSERT INTO @TBL_FINAL
	SELECT	T.Plan_Value
			, T.Plan_Sort
			, C.Yr
			, C.Period
			, C1.Dept
			, C1.Dept_Description
			, 0 AS Booked_Days		
			, 0 AS Booked_Flag		
			, 0 AS Tickets			
			, 0 AS Cost				
			, 0 AS Avg_Cost			
			, 0 AS Change_Fees		
			, 0 AS Pct_Ticket_Change	
			, 0 AS Exchange_Ticket_Amt
	FROM
	(
		SELECT	'Budget'	AS Plan_Value
				, 1			AS Plan_Sort
		UNION ALL
		SELECT	'Original'	AS Plan_Value
				, 2			AS Plan_Sort
		UNION ALL
		SELECT	'Change'	AS Plan_Value
				, 3			AS Plan_Sort
		UNION ALL
		SELECT	'Cancelled'	AS Plan_Value
				, 4			AS Plan_Sort
		UNION ALL
		SELECT	'MCO'		AS Plan_Value
				, 5			AS Plan_Sort
		UNION ALL
		SELECT	'Totals'		AS Plan_Value
				, 6			AS Plan_Sort
	) T
		CROSS JOIN
			(
				SELECT	dbo.uf_NAV_AccountingPeriodYear(month_date)	AS Yr
						, dbo.uf_NAV_AccountingPeriodNo(month_date)	AS Period
				FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
				WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
						AND plan_type = @PARM_plan
						AND entry_type = 'PLAN'
			) C
		CROSS JOIN
			(
				SELECT	OS.setting			AS Dept
						, OS.abbreviation	AS Dept_Description
				FROM EXAM_PROD.dbo.[Examinetics$Option_Settings] OS
				WHERE type = 'TRAVEL_DEPT'
					AND OS.setting IN (@PARM_DEPT) 
			) C1

-- Period Totals for AUDIO & MMP Budget Only
UPDATE T
SET T.Tickets		= A.Tickets	
	, T.Cost		= A.Cost
	, T.Avg_Cost	= A.Avg_Cost
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	'AD'												AS Dept
					, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
					, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
					, budg_audio_flight_wchg							AS Tickets
					, budg_audio_flight_wchg * budg_audio_avg_flight	AS Cost
					, budg_audio_avg_flight								AS Avg_Cost
			FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
			WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
				AND plan_type = @PARM_plan
				AND entry_type = 'PLAN'
				AND 'AD' IN (@PARM_DEPT)
			
			UNION ALL
			SELECT	'MM'												AS Dept
					, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
					, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
					, budg_MMP_flights									AS Tickets
					, budg_MMP_flights * budg_audio_avg_flight			AS Cost
					, budg_audio_avg_flight								AS Avg_Cost
			FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
			WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
				AND plan_type = @PARM_plan
				AND entry_type = 'PLAN'
				AND 'MM' IN (@PARM_DEPT)
		) A ON A.Yr = T.Yr
			AND A.Period = T.Period
			AND A.Dept = T.Dept
WHERE T.Plan_Sort = 1

 --SELECT * FROM @TBL_FINAL

------------------------------------------------------------------------------------------------
--  Add to AIRFILE to temp table
------------------------------------------------------------------------------------------------
-- Original (SALE) Tickets that were not used for Exchanges
INSERT INTO @TBL_AIRFILE
	SELECT	Plan_Sort
			, Yr
			, Period
			, Dept
			, SUM(Booked_Days)			AS Booked_Days
			, SUM(Booked_Flag)			AS Booked_Flag
			, SUM(Tickets)				AS Tickets	
			, SUM(Cost)					AS Cost
			, CASE WHEN SUM(Tickets) = 0 THEN 0 ELSE SUM(Cost) / SUM(Tickets) END	AS Avg_Cost
			, SUM(Change_Fees)			AS Change_Fees
			, 0							AS Pct_Ticket_Change
			, SUM(Exchange_Ticket_Amt)	AS Exchange_Ticket_Amt
	FROM
	(
		SELECT	2																				AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodYear(A1.TRAVEL_DATE)								AS Yr
				, dbo.uf_NAV_AccountingPeriodNo(A1.TRAVEL_DATE)									AS Period
				, A1.DEPARTMENT																	AS Dept
				, A1.DAYS_ADVANCE_PURCHASE * CASE WHEN A1.RT_FLAG = 'O' THEN 1
												WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END			AS Booked_Days
				, CASE WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'O' THEN 1
					WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'R' THEN 2 ELSE 0 END	AS Booked_Flag
				, CASE	WHEN A1.RT_FLAG = 'O' THEN 1
						WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END									AS Tickets
				, A1.NET_AMOUNT																	AS Cost
				, A1.PENALTY_AMOUNT																AS Change_Fees
				, 0																				AS Pct_Ticket_Change
				, 0																				AS Exchange_Ticket_Amt
		FROM [EXM_TravelMgmt].[dbo].[AIR_FILE] A1
			LEFT OUTER JOIN [EXM_TravelMgmt].[dbo].[AIR_FILE] A2 ON A2.ORIGINAL_TICKET = A1.TICKET
		WHERE A1.TRAVEL_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND A1.TKT_TYPE = 'SALE'
			AND A2.ORIGINAL_TICKET IS NULL

	 -- Change (EXCHANGE) Tickets 
  		UNION ALL
		SELECT	3																				AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodYear(A1.TRAVEL_DATE)								AS Yr
				, dbo.uf_NAV_AccountingPeriodNo(A1.TRAVEL_DATE)									AS Period
				, A1.DEPARTMENT																	AS Dept
				, A1.DAYS_ADVANCE_PURCHASE * CASE WHEN A1.RT_FLAG = 'O' THEN 1
												WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END			AS Booked_Days
				, CASE WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'O' THEN 1
					WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'R' THEN 2 ELSE 0 END	AS Booked_Flag
				, CASE	WHEN A1.RT_FLAG = 'O' THEN 1
						WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END									AS Tickets
				, A1.NET_AMOUNT																	AS Cost
				, A1.PENALTY_AMOUNT																AS Change_Fees
				, 0																				AS Pct_Ticket_Change
				, (A1.GROSS_AMOUNT + A1.PENALTY_AMOUNT) - A1.NET_AMOUNT							AS Exchange_Ticket_Amt
		FROM [EXM_TravelMgmt].[dbo].[AIR_FILE] A1
		WHERE A1.TRAVEL_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND A1.TKT_TYPE = 'EXCHANGE'

	  -- Cancelled (REFUND & VOID) Tickets 
  		UNION ALL
		SELECT	4																				AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodYear(A1.TRAVEL_DATE)								AS Yr
				, dbo.uf_NAV_AccountingPeriodNo(A1.TRAVEL_DATE)									AS Period
				, A1.DEPARTMENT																	AS Dept
				, A1.DAYS_ADVANCE_PURCHASE * CASE WHEN A1.RT_FLAG = 'O' THEN 1
												WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END			AS Booked_Days
				, CASE WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'O' THEN 1
					WHEN A1.DAYS_ADVANCE_PURCHASE >=14 AND A1.RT_FLAG = 'R' THEN 2 ELSE 0 END	AS Booked_Flag
				, CASE	WHEN A1.RT_FLAG = 'O' THEN 1
						WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END									AS Tickets
				, - A1.NET_AMOUNT																AS Cost
				, 0																				AS Change_Fees
				, 0																				AS Pct_Ticket_Change
				, 0																				AS Exchange_Ticket_Amt
		FROM [EXM_TravelMgmt].[dbo].[AIR_FILE] A1
		WHERE A1.TRAVEL_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND A1.TKT_TYPE IN ('REFUND', 'VOID')

	  -- MCO Tickets 
  		UNION ALL
		SELECT	5													AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodYear(A1.INVOICE_DATE)	AS Yr
				, dbo.uf_NAV_AccountingPeriodNo(A1.INVOICE_DATE)	AS Period
				, A1.DEPARTMENT										AS Dept
				, 0													AS Booked_Days
				, 0													AS Booked_Flag
				, CASE	WHEN A1.RT_FLAG = 'O' THEN 1
						WHEN A1.RT_FLAG = 'R' THEN 2 ELSE 0 END		AS Tickets
				, A1.NET_AMOUNT										AS Cost
				, 0													AS Change_Fees
				, 0													AS Pct_Ticket_Change
				, 0													AS Exchange_Ticket_Amt
		FROM [EXM_TravelMgmt].[dbo].[AIR_FILE] A1
		WHERE A1.INVOICE_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND A1.TKT_TYPE = 'MCO'
	) T
	WHERE Dept IN (@PARM_DEPT)
 	GROUP BY Plan_Sort
			, Yr
			, Period
			, Dept

 --SELECT * FROM @TBL_AIRFILE

 UPDATE T
 SET T.Booked_Days				 = A.Booked_Days
	 , T.Booked_Flag			 = A.Booked_Flag
	 , T.Tickets				 = A.Tickets	
	 , T.Cost					 = A.Cost
	 , T.Avg_Cost				 = A.Avg_Cost
	 , T.Change_Fees			 = A.Change_Fees
	 , T.Pct_Ticket_Change		 = A.Pct_Ticket_Change
	 , T.Exchange_Ticket_Amt	 = A.Exchange_Ticket_Amt
 FROM @TBL_FINAL T
	INNER JOIN @TBL_AIRFILE A ON A.Plan_Sort = T.Plan_Sort
							AND A.Yr = T.Yr
							AND A.Period = T.Period
							AND A.Dept = T.Dept

-- Append YTD Totals 
INSERT INTO @TBL_FINAL
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, Yr						AS Yr
			, 13						AS Period
			, Dept						AS Dept
			, Dept_Description			AS Dept_Description
			, SUM(Booked_Days)			AS Booked_Days
			, SUM(Booked_Flag)			AS Booked_Flag
			, SUM(Tickets)				AS Tickets	
			, SUM(Cost)					AS Cost
			, CASE WHEN SUM(Tickets) = 0 THEN 0 ELSE SUM(Cost) / SUM(Tickets) END	AS Avg_Cost
			, SUM(Change_Fees)			AS Change_Fees
			, SUM(Pct_Ticket_Change)	AS Pct_Ticket_Change
			, SUM(Exchange_Ticket_Amt)	AS Exchange_Ticket_Amt
		FROM @TBL_FINAL
		GROUP BY Plan_Value
			, Plan_Sort
			, Yr
			, Dept
			, Dept_Description

-- Update Totals to @TBL_FINAL
UPDATE T
SET T.Booked_Days			 = A.Booked_Days
	, T.Booked_Flag			 = A.Booked_Flag
	, T.Tickets				 = A.Tickets	
	, T.Cost				 = A.Cost
	, T.Avg_Cost			 = A.Avg_Cost
	, T.Change_Fees			 = A.Change_Fees
	, T.Pct_Ticket_Change	 = A.Pct_Ticket_Change
	, T.Exchange_Ticket_Amt	 = A.Exchange_Ticket_Amt
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	Yr							AS Yr
					, Period					AS Period
					, Dept						AS Dept
					, Dept_Description			AS Dept_Description
					, SUM(Booked_Days)			AS Booked_Days
					, SUM(Booked_Flag)			AS Booked_Flag
					, SUM(Tickets)				AS Tickets	
					, SUM(Cost)					AS Cost
					, CASE WHEN SUM(Tickets) = 0 THEN 0 ELSE SUM(Cost) / SUM(Tickets) END	AS Avg_Cost
					, SUM(Change_Fees)			AS Change_Fees
					, SUM(Pct_Ticket_Change)	AS Pct_Ticket_Change
					, SUM(Exchange_Ticket_Amt)	AS Exchange_Ticket_Amt
			FROM @TBL_FINAL
			WHERE Plan_Sort IN (2, 3, 4) -- Leaving MCO out for now
			GROUP BY Period
					, Yr	
					, Dept	
					, Dept_Description
		) A ON A.Yr = T.Yr
			AND A.Period = T.Period
			AND A.Dept = T.Dept
	WHERE T.Plan_Sort = 6

-- Add all Departments (' ZZ') to @TBL_FINAL
INSERT INTO @TBL_FINAL
	SELECT	Plan_Value			
			, Plan_Sort			
			, Yr				
			, Period			
			, ' ZZ' AS Dept				
			, 'All Departments' AS Dept_Description	
			, SUM(Booked_Days)			AS Booked_Days
			, SUM(Booked_Flag)			AS Booked_Flag
			, SUM(Tickets)				AS Tickets	
			, SUM(Cost)					AS Cost
			, CASE WHEN SUM(Tickets) = 0 THEN 0 ELSE SUM(Cost) / SUM(Tickets) END	AS Avg_Cost
			, SUM(Change_Fees)			AS Change_Fees
			, SUM(Pct_Ticket_Change)	AS Pct_Ticket_Change
			, SUM(Exchange_Ticket_Amt)	AS Exchange_Ticket_Amt
	FROM @TBL_FINAL
	GROUP BY Plan_Value			
			, Plan_Sort			
			, Yr				
			, Period			

 --SELECT * FROM @TBL_FINAL WHERE PERIOD = 1 AND PLAN_SORT IN (1, 6) AND DEPT = ' ZZ' ORDER BY Plan_Sort, Period, Dept

-- Append all Period Variances
INSERT INTO @TBL_FINAL
	SELECT	'Variance'				AS Plan_Value
			, 7						AS Plan_Sort
			, B.Yr					AS Yr
			, B.Period				AS Period
			, B.Dept				AS Dept
			, B.Dept_Description	AS Dept_Description
			, 0						AS Booked_Days
			, 0						AS Booked_Flag
			, COALESCE(T.Tickets, 0)	- COALESCE(B.Tickets, 0)	AS Tickets 
			, COALESCE(T.Cost, 0)		- COALESCE(B.Cost, 0)		AS Cost
			, COALESCE(T.Avg_Cost, 0)	- COALESCE(B.Avg_Cost, 0)	AS Avg_Cost
			, 0						AS Change_Fees
			, 0						AS Pct_Ticket_Change
			, 0						AS Exchange_Ticket_Amt
	FROM @TBL_FINAL B
		LEFT OUTER JOIN @TBL_FINAL T ON T.Period = B.Period
									AND T.Yr = B.Yr
									AND T.Dept = B.Dept
									AND T.Plan_Sort = 6
	WHERE B.PLAN_SORT = 1

-- Update Pct_Ticket_Change for Original Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	O.Period
					, O.Yr
					, O.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE O.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_FINAL O
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 3 -- Change
					) C ON C.Period	= O.Period
						AND C.Yr	= O.Yr
						AND C.Dept	= O.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 4 -- Cancelled
					) X ON X.Period	= O.Period
						AND X.Yr	= O.Yr
						AND X.Dept	= O.Dept
			WHERE O.Plan_Sort = 2 -- Original
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 2 -- Original

-- Update Pct_Ticket_Change for Changed Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	C.Period
					, C.Yr
					, C.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE C.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_FINAL C
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 2 -- Original
					) O ON O.Period	= C.Period
						AND O.Yr	= C.Yr
						AND O.Dept	= C.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 4 -- Cancelled
					) X ON X.Period	= O.Period
						AND X.Yr	= O.Yr
						AND X.Dept	= O.Dept
			WHERE C.Plan_Sort = 3 -- Change
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 3 -- Change

-- Update Pct_Ticket_Change for Cancelled Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	X.Period
					, X.Yr
					, X.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE X.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_FINAL X
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 2 -- Original
					) O ON O.Period	= X.Period
						AND O.Yr	= X.Yr
						AND O.Dept	= X.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_FINAL
						WHERE Plan_Sort = 3 -- Change
					) C ON C.Period	= X.Period
						AND C.Yr	= X.Yr
						AND C.Dept	= X.Dept
			WHERE X.Plan_Sort = 4 -- Cancelled
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 4 -- Cancelled

--SELECT * FROM @TBL_FINAL WHERE PERIOD = 1 AND DEPT = 'AD'

-----------------------------------------------------------------------
SELECT	Plan_Value
	, Plan_Sort
	, Period
	, Yr
	, Dept
	, Dept_Description
	, Report_Segment_Sort
	, Report_Segment
	, Result													 
	, Format_Type
	, SHOW
FROM
(
SELECT	Plan_Value
		, Plan_Sort
		, Period
		, Yr
		, Dept
		, Dept_Description
		, CASE WHEN Plan_Sort IN (1, 2, 3, 4, 5, 6, 7) AND Report_Segment IN ('# Tickets', 'Avg Ticket Cost', 'Total Cost') THEN		
			CASE Report_Segment
				WHEN '# Tickets'				THEN 1
				WHEN 'Avg Ticket Cost'			THEN 2
				WHEN 'Total Cost'				THEN 4 END
			WHEN Plan_Sort IN (6) AND Report_Segment IN ('Avg Tic Cost W/O Fees') THEN 3
			WHEN Plan_Sort IN (2, 3, 4, 6) AND Report_Segment IN ('Avg Days Booked', '% Booked 14 Days') THEN
				CASE Report_Segment
					WHEN 'Avg Days Booked' 		THEN 5
					WHEN '% Booked 14 Days'		THEN 6 END
			WHEN Plan_Sort IN (2, 3, 4) AND Report_Segment IN ('% Original Tickets') THEN 7
			WHEN Plan_Sort IN (3) AND Report_Segment IN ('Change Fees', 'Exchange Amount') THEN
				CASE Report_Segment
					WHEN 'Change Fees' 		THEN 8
					WHEN 'Exchange Amount'	THEN 9 END END AS Report_Segment_Sort
		, Report_Segment
		, Result													 
		, CASE WHEN Report_Segment = '# Tickets'			THEN @PARM_N0
			WHEN Report_Segment = 'Avg Ticket Cost'			THEN @PARM_C2
			WHEN Report_Segment = 'Avg Tic Cost W/O Fees'	THEN @PARM_C2
			WHEN Report_Segment = 'Total Cost'				THEN @PARM_C0
			WHEN Report_Segment = 'Avg Days Booked'			THEN @PARM_N2
			WHEN Report_Segment = '% Booked 14 Days'		THEN @PARM_P1
			WHEN Report_Segment = '% Original Tickets'		THEN @PARM_P1 
			WHEN Report_Segment = 'Exchange Amount'			THEN @PARM_C0 
			WHEN Report_Segment = 'Change Fees'				THEN @PARM_C0 END AS Format_Type
		, SHOW
FROM
(
	SELECT	Plan_Value
			, Plan_Sort
			, Period
			, Yr
			, Dept
			, Dept_Description
			, CONVERT(DEC(10,4), Tickets)																AS '# Tickets'
			, CONVERT(DEC(10,4), Cost)																	AS 'Total Cost'
			, CONVERT(DEC(10,4), Avg_Cost)																AS 'Avg Ticket Cost'
			, CASE WHEN Tickets = 0 THEN 0 ELSE CONVERT(DEC(10,4), (Cost - Change_Fees) / Tickets) END	AS 'Avg Tic Cost W/O Fees'
			, CASE WHEN Tickets = 0 THEN 0 ELSE CONVERT(DEC(10,4), Booked_Days	/ Tickets) END			AS 'Avg Days Booked'
			, CASE WHEN Tickets = 0 THEN 0 ELSE CONVERT(DEC(10,4), Booked_Flag	/ Tickets) END			AS '% Booked 14 Days'
			, CONVERT(DEC(10,4), Pct_Ticket_Change)														AS '% Original Tickets'
			, CONVERT(DEC(10,4), Change_Fees)															AS 'Change Fees'
			, CONVERT(DEC(10,4), Exchange_Ticket_Amt)													AS 'Exchange Amount'
			, CASE WHEN Tickets = 0 THEN 0 ELSE 1 END													AS SHOW
	FROM @TBL_FINAL A
)T
UNPIVOT
(
	RESULT FOR report_segment IN 
			([# Tickets], [Avg Ticket Cost], [Avg Tic Cost W/O Fees], [Total Cost], [Avg Days Booked], [% Booked 14 Days], [% Original Tickets], [Change Fees], [Exchange Amount])
) PT
) X
WHERE Report_Segment_Sort IS NOT NULL
	--AND DEPT IN (@PARM_DEPT)
--and  DEPT = ' ZZ'
----AND Plan_Sort = 2
ORDER BY Plan_Sort
		, Period
		, Dept
		, Report_Segment_Sort



