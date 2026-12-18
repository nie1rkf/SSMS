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
SET @PARM_DEPT = 'AD'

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

DECLARE @TBL_TEMP TABLE
(
	Plan_Value				VARCHAR(20)
	, Plan_Sort				INT
	, Period				INT
	, Yr					INT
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

------------------------------------------------------------------------------------------------
--  Create temp budget table
------------------------------------------------------------------------------------------------
-- Period Totals for Budget - ALL BUT AUDIO & MMP
INSERT INTO @TBL_TEMP
	SELECT	Plan_Value
			, Plan_Sort
			, Period
			, Yr
			, Dept
			, Dept_Description
			, Booked_Days
			, Booked_Flag
			, Tickets
			, Cost
			, Avg_Cost
			, Change_Fees
			, Pct_Ticket_Change
			, Exchange_Ticket_Amt
	FROM
	(
		SELECT	T.Plan_Value			AS Plan_Value
				, T.Plan_Sort			AS Plan_Sort
				, T.Period				AS Period
				, T.Yr					AS Yr
				, T.Dept				AS Dept
				, OS.abbreviation		AS Dept_Description
				, T.Booked_Days			AS Booked_Days
				, T.Booked_Flag			AS Booked_Flag
				, T.Tickets				AS Tickets
				, T.Cost				AS Cost
				, T.Avg_Cost			AS Avg_Cost
				, T.Change_Fees			AS Change_Fees
				, T.Pct_Ticket_Change	AS Pct_Ticket_Change
				, T.Exchange_Ticket_Amt	AS Exchange_Ticket_Amt
		FROM
		(
			SELECT	B.Plan_Value			AS Plan_Value
					, B.Plan_Sort			AS Plan_Sort
					, B.Period				AS Period
					, B.Yr					AS Yr
					, C.setting				AS Dept
					, B.Booked_Days			AS Booked_Days
					, B.Booked_Flag			AS Booked_Flag
					, B.Tickets				AS Tickets
					, B.Cost				AS Cost
					, B.Avg_Cost			AS Avg_Cost
					, B.Change_Fees			AS Change_Fees
					, B.Pct_Ticket_Change	AS Pct_Ticket_Change
					, B.Exchange_Ticket_Amt	AS Exchange_Ticket_Amt
			FROM
			(
				SELECT	'Budget'											AS Plan_Value
						, 1													AS Plan_Sort
						, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
						, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
						, 0													AS Booked_Days
						, 0													AS Booked_Flag
						, 0													AS Tickets
						, 0													AS Cost
						, 0													AS Avg_Cost
						, 0													AS Change_Fees
						, 0													AS Pct_Ticket_Change
						, 0													AS Exchange_Ticket_Amt
				FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
				WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
					AND plan_type = @PARM_plan
					AND entry_type = 'PLAN'
			) B
			CROSS JOIN
				(
					SELECT setting
					FROM EXAM_PROD.dbo.[Examinetics$Option_Settings]
					WHERE type = 'TRAVEL_DEPT'
				) C	
			WHERE C.setting NOT IN ('AD', 'MM')
		) T 
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS ON OS.type = 'TRAVEL_DEPT'
																	AND OS.setting = T.Dept

		-- Period Totals for AUDIO & MMP Budget Only
		UNION ALL
		SELECT	'Budget'											AS Plan_Value
				, 1													AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
				, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
				, CONVERT(VARCHAR(20), 'AD')						AS Dept
				, 'Audio'											AS Dept_Description
				, 0													AS Booked_Days
				, 0													AS Booked_Flag
				, budg_audio_flight_wchg							AS Tickets
				, budg_audio_flight_wchg * budg_audio_avg_flight	AS Cost
				, budg_audio_avg_flight								AS Avg_Cost
				, 0													AS Change_Fees
				, 0													AS Pct_Ticket_Change
				, 0													AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type = @PARM_plan
			AND entry_type = 'PLAN'

		UNION ALL
		SELECT	'Budget'											AS Plan_Value
				, 1													AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
				, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
				, 'MM'												AS Dept
				, 'MMP'											AS Dept_Description
				, 0													AS Booked_Days
				, 0													AS Booked_Flag
				, budg_MMP_flights									AS Tickets
				, budg_MMP_flights * budg_audio_avg_flight			AS Cost
				, budg_audio_avg_flight								AS Avg_Cost
				, 0													AS Change_Fees
				, 0													AS Pct_Ticket_Change
				, 0													AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type = @PARM_plan
			AND entry_type = 'PLAN'

		-- Period Totals for any Unknown Budget Only
		UNION ALL
		SELECT	'Budget'											AS Plan_Value
				, 1													AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date)			AS Period
				, dbo.uf_NAV_AccountingPeriodYear(month_date)		AS Yr
				, 'NA'												AS Dept
				, 'Unassigned'											AS Dept_Description
				, 0													AS Booked_Days
				, 0													AS Booked_Flag
				, 0													AS Tickets
				, 0													AS Cost
				, 0													AS Avg_Cost
				, 0													AS Change_Fees
				, 0													AS Pct_Ticket_Change
				, 0													AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type = @PARM_plan
			AND entry_type = 'PLAN'
	) T1
	WHERE Dept IN (@PARM_DEPT)

		-- YTD Totals for Budget
	INSERT INTO @TBL_TEMP
		SELECT	Plan_Value					AS Plan_Value
				, Plan_Sort					AS Plan_Sort
				, 13						AS Period
				, Yr						AS Yr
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
		FROM @TBL_TEMP
		GROUP BY Plan_Value	
				, Plan_Sort	
				, Yr		
				, Dept		
				, Dept_Description


--select * from @TBL_TEMP order by dept, period

------------------------------------------------------------------------------------------------
--  Add to Original and Change to temp table
------------------------------------------------------------------------------------------------
-- Period Totals for Original
INSERT INTO @TBL_TEMP
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, Period						AS Period
			, Yr						AS Yr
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
	FROM
	(
		SELECT	'Original'																			AS Plan_Value
				, 2																					AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)										AS Period
				, dbo.uf_NAV_AccountingPeriodYear(T.start_date)										AS Yr
				, CASE WHEN T.Dept_Code = '' THEN 'NA' ELSE T.Dept_Code END							AS Dept
				, CASE WHEN Dept_Code = '' THEN 'Unassigned' ELSE OS.abbreviation END				AS Dept_Description
				, DATEDIFF(d, T.book_date, start_date) * T.round_one								AS Booked_Days
				, CASE WHEN DATEDIFF(d, T.book_date, start_date) >=14 THEN T.round_one ELSE 0 END	AS Booked_Flag
				, T.round_one																		AS Tickets
				, T.Cost - T.Transaction_fee														AS Cost
				, 0																					AS Change_Fees
				, 0																					AS Pct_Ticket_Change
				, 0																					AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.[Examinetics$travel_reservations] T
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS ON OS.type = 'TRAVEL_DEPT'
																		AND OS.setting = T.Dept_Code
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS1 ON OS1.type = 'TRIP_PURPOSE'
																		AND OS1.setting = T.Trip_Purpose
		WHERE T.type = 'FLIGHT'
			AND T.start_date BETWEEN @PARM_START AND @PARM_STOP 
			AND OS1.alert_count = 0
			AND T.Exchange_Ticket_Amt = 0
			AND T.cancelled = 0

	-- Period Totals for Changes
		UNION ALL
		SELECT	'Change'																			AS Plan_Value
				, 3																					AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)										AS Period
				, dbo.uf_NAV_AccountingPeriodYear(T.start_date)										AS Yr
				, CASE WHEN T.Dept_Code = '' THEN 'NA' ELSE T.Dept_Code END							AS Dept
				, CASE WHEN T.Dept_Code = '' THEN 'Unassigned' ELSE OS.abbreviation END				AS Dept_Description
				, DATEDIFF(d, T.book_date, start_date) * T.round_one								AS Booked_Days
				, CASE WHEN DATEDIFF(d, T.book_date, start_date) >=14 THEN T.round_one ELSE 0 END	AS Booked_Flag
				, T.round_one																		AS Tickets
				, T.Cost - T.Transaction_fee														AS Cost
				, T.Exchange_fee																	AS Change_Fees
				, 0																					AS Pct_Ticket_Change
				, T.Exchange_Ticket_Amt																AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.[Examinetics$travel_reservations] T
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS ON OS.type = 'TRAVEL_DEPT'
																			AND OS.setting = T.Dept_Code
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS1 ON OS1.type = 'TRIP_PURPOSE'
																			AND OS1.setting = T.Trip_Purpose
		WHERE T.type = 'FLIGHT'
			AND T.start_date BETWEEN @PARM_START AND @PARM_STOP 
			AND (OS1.alert_count = 1
				OR (OS1.alert_count = 0 AND T.Exchange_Ticket_Amt > 0))
			AND T.cancelled = 0

	-- Period Totals for Cancelled
		UNION ALL
		SELECT	'Cancelled'																			AS Plan_Value
				, 4																					AS Plan_Sort
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)										AS Period
				, dbo.uf_NAV_AccountingPeriodYear(T.start_date)										AS Yr
				, CASE WHEN T.Dept_Code = '' THEN 'NA' ELSE T.Dept_Code END							AS Dept
				, CASE WHEN T.Dept_Code = '' THEN 'Unassigned' ELSE OS.abbreviation END				AS Dept_Description
				, DATEDIFF(d, T.book_date, T.start_date) * T.round_one								AS Booked_Days
				, CASE WHEN DATEDIFF(d, T.book_date, T.start_date) >=14 THEN T.round_one ELSE 0 END	AS Booked_Flag
				, T.round_one																		AS Tickets
				, T.Cost - T.Transaction_fee														AS Cost
				, 0																					AS Change_Fees
				, 0																					AS Pct_Ticket_Change
				, 0																					AS Exchange_Ticket_Amt
		FROM EXAM_PROD.dbo.[Examinetics$travel_reservations] T
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS ON OS.type = 'TRAVEL_DEPT'
																			AND OS.setting = T.Dept_Code
		WHERE T.type = 'FLIGHT'
			AND T.start_date BETWEEN @PARM_START AND @PARM_STOP 
			AND T.cancelled = 1
	) A
	WHERE Dept IN (@PARM_DEPT)
	GROUP BY Plan_Value			
			, Plan_Sort			
			, Period			
			, Yr				
			, Dept				
			, Dept_Description

--select * from @TBL_TEMP

-- Append any Periods that don't exist in the Original information
INSERT INTO @TBL_TEMP
	SELECT	'Original'				AS Plan_Value
			, 2						AS Plan_Sort
			, B.Period				AS Period
			, B.Yr					AS Yr
			, B.Dept				AS Dept
			, B.Dept_Description	AS Dept_Description
			, 0						AS Booked_Days
			, 0						AS Booked_Flag
			, 0						AS Tickets
			, 0						AS Cost
			, 0						AS Avg_Cost
			, 0						AS Change_Fees
			, 0						AS Pct_Ticket_Change
			, 0						AS Exchange_Ticket_Amt
	FROM @TBL_TEMP B
		LEFT OUTER JOIN @TBL_TEMP O ON O.Period = B.Period
									AND O.Yr = B.Yr
									AND O.Dept = B.Dept
									AND O.PLAN_SORT = 2
	WHERE O.PLAN_SORT IS NULL
		AND B.Period <> 13

-- Append any Periods that don't exist in the Changed information
INSERT INTO @TBL_TEMP
	SELECT	'Change'				AS Plan_Value
			, 3						AS Plan_Sort
			, B.Period				AS Period
			, B.Yr					AS Yr
			, B.Dept				AS Dept
			, B.Dept_Description	AS Dept_Description
			, 0						AS Booked_Days
			, 0						AS Booked_Flag
			, 0						AS Tickets
			, 0						AS Cost
			, 0						AS Avg_Cost
			, 0						AS Change_Fees
			, 0						AS Pct_Ticket_Change
			, 0						AS Exchange_Ticket_Amt
	FROM @TBL_TEMP B
		LEFT OUTER JOIN @TBL_TEMP O ON O.Period = B.Period
									AND O.Yr = B.Yr
									AND O.Dept = B.Dept
									AND O.PLAN_SORT = 3
	WHERE O.PLAN_SORT IS NULL
		AND B.Period <> 13

-- Append any Periods that don't exist in the Cancelled information
INSERT INTO @TBL_TEMP
	SELECT	'Cancelled'				AS Plan_Value
			, 4						AS Plan_Sort
			, B.Period				AS Period
			, B.Yr					AS Yr
			, B.Dept				AS Dept
			, B.Dept_Description	AS Dept_Description
			, 0						AS Booked_Days
			, 0						AS Booked_Flag
			, 0						AS Tickets
			, 0						AS Cost
			, 0						AS Avg_Cost
			, 0						AS Change_Fees
			, 0						AS Pct_Ticket_Change
			, 0						AS Exchange_Ticket_Amt
	FROM @TBL_TEMP B
		LEFT OUTER JOIN @TBL_TEMP O ON O.Period = B.Period
									AND O.Yr = B.Yr
									AND O.Dept = B.Dept
									AND O.PLAN_SORT = 4
	WHERE O.PLAN_SORT IS NULL
		AND B.Period <> 13

-- YTD Totals for Original
INSERT INTO @TBL_TEMP
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, 13						AS Period
			, Yr						AS Yr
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
	FROM @TBL_TEMP
	WHERE Plan_Sort = 2
	GROUP BY Plan_Value
			, Plan_Sort
			, Yr		
			, Dept
			, Dept_Description		

-- YTD Totals for Changes
	UNION ALL
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, 13						AS Period
			, Yr						AS Yr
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
	FROM @TBL_TEMP
	WHERE Plan_Sort = 3
	GROUP BY Plan_Value
			, Plan_Sort
			, Yr		
			, Dept
			, Dept_Description

-- YTD Totals for Cancelled
	UNION ALL
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, 13						AS Period
			, Yr						AS Yr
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
	FROM @TBL_TEMP
	WHERE Plan_Sort = 4
	GROUP BY Plan_Value
			, Plan_Sort
			, Yr		
			, Dept
			, Dept_Description

-- Append all Period Totals
INSERT INTO @TBL_TEMP
	SELECT	'Totals'					AS Plan_Value
			, 5							AS Plan_Sort
			, Period					AS Period
			, Yr						AS Yr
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
	FROM @TBL_TEMP
	WHERE Plan_Sort IN (2, 3, 4)
	GROUP BY Period
			 , Yr	
			 , Dept	
			 , Dept_Description

-- Append all Period Variances
INSERT INTO @TBL_TEMP
	SELECT	'Variance'				AS Plan_Value
			, 6						AS Plan_Sort
			, B.Period				AS Period
			, B.Yr					AS Yr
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
	FROM @TBL_TEMP B
		LEFT OUTER JOIN @TBL_TEMP T ON T.Period = B.Period
									AND T.Yr = B.Yr
									AND T.Dept = B.Dept
									AND T.Plan_Sort = 5
	WHERE B.PLAN_SORT = 1

INSERT INTO @TBL_TEMP
	SELECT	Plan_Value					AS Plan_Value
			, Plan_Sort					AS Plan_Sort
			, Period					AS Period
			, Yr						AS Yr
			, 'ZZ'						AS Dept
			, 'All Departments'			AS Dept_Description
			, SUM(Booked_Days)			AS Booked_Days
			, SUM(Booked_Flag)			AS Booked_Flag
			, SUM(Tickets)				AS Tickets	
			, SUM(Cost)					AS Cost
			, CASE WHEN SUM(Tickets) = 0 THEN 0 ELSE SUM(Cost) / SUM(Tickets) END	AS Avg_Cost
			, SUM(Change_Fees)			AS Change_Fees
			, SUM(Pct_Ticket_Change)	AS Pct_Ticket_Change
			, SUM(Exchange_Ticket_Amt)	AS Exchange_Ticket_Amt
	FROM @TBL_TEMP
	GROUP BY Plan_Value	
			, Plan_Sort	
			, Period
			, Yr

-- Update Pct_Ticket_Change for Original Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_TEMP T
	INNER JOIN
		(
			SELECT	O.Period
					, O.Yr
					, O.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE O.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_TEMP O
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 3
					) C ON C.Period	= O.Period
						AND C.Yr	= O.Yr
						AND C.Dept	= O.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 4
					) X ON X.Period	= O.Period
						AND X.Yr	= O.Yr
						AND X.Dept	= O.Dept
			WHERE O.Plan_Sort = 2
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 2

-- Update Pct_Ticket_Change for Changed Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_TEMP T
	INNER JOIN
		(
			SELECT	C.Period
					, C.Yr
					, C.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE C.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_TEMP C
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 2
					) O ON O.Period	= C.Period
						AND O.Yr	= C.Yr
						AND O.Dept	= C.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 4
					) X ON X.Period	= O.Period
						AND X.Yr	= O.Yr
						AND X.Dept	= O.Dept
			WHERE C.Plan_Sort = 3
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 3

-- Update Pct_Ticket_Change for Cancelled Tickets
UPDATE T
SET T.Pct_Ticket_Change = A.Pct_Ticket_Change
FROM @TBL_TEMP T
	INNER JOIN
		(
			SELECT	X.Period
					, X.Yr
					, X.Dept
					, CASE WHEN (O.Tickets + C.Tickets + X.Tickets) = 0 THEN 0 ELSE X.Tickets / (O.Tickets + C.Tickets + X.Tickets) END AS Pct_Ticket_Change
			FROM @TBL_TEMP X
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 2
					) O ON O.Period	= X.Period
						AND O.Yr	= X.Yr
						AND O.Dept	= X.Dept
				INNER JOIN
					(
						SELECT	Period
								, Yr
								, Dept
								, Tickets
						FROM @TBL_TEMP
						WHERE Plan_Sort = 3
					) C ON C.Period	= X.Period
						AND C.Yr	= X.Yr
						AND C.Dept	= X.Dept
			WHERE X.Plan_Sort = 4
		) A ON A.Period	= T.Period
			AND A.Yr	= T.Yr
			AND A.Dept	= T.Dept
WHERE T.Plan_Sort = 4

--SELECT * FROM @TBL_TEMP WHERE PLAN_SORT = 2 AND PERIOD = 3 AND DEPT = 'AD'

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
		, CASE WHEN Plan_Sort IN (1, 2, 3, 4, 5, 6) AND Report_Segment IN ('# Tickets', 'Avg Ticket Cost', 'Total Cost') THEN		
			CASE Report_Segment
				WHEN '# Tickets'				THEN 1
				WHEN 'Avg Ticket Cost'			THEN 2
				WHEN 'Total Cost'				THEN 4 END
			WHEN Plan_Sort IN (5) AND Report_Segment IN ('Avg Tic Cost W/O Fees') THEN 3
			WHEN Plan_Sort IN (2, 3, 4, 5) AND Report_Segment IN ('Avg Days Booked', '% Booked 14 Days') THEN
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
	FROM @TBL_TEMP A
)T
UNPIVOT
(
	RESULT FOR report_segment IN 
			([# Tickets], [Avg Ticket Cost], [Avg Tic Cost W/O Fees], [Total Cost], [Avg Days Booked], [% Booked 14 Days], [% Original Tickets], [Change Fees], [Exchange Amount])
) PT
) X
WHERE Report_Segment_Sort IS NOT NULL

ORDER BY Plan_Sort
		, Period
		, Dept
		, Report_Segment_Sort

