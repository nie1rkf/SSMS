
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_PLAN	VARCHAR(20)

SET @PARM_START = '12/29/2013' 
SET @PARM_STOP = '12/27/2014'
--SET @PARM_START = '6/30/2013' 
--SET @PARM_STOP = '7/27/2013'
SET @PARM_PLAN = '2014_PLAN'


DECLARE @TBL_BUDGET TABLE
(
	CATEGORY		VARCHAR(20)
	, CATEGORY_SORT	INT
	, PERIOD		INT
	, YR			INT
	, PER_DIEM_SORT	INT
	, PER_DIEM_TYPE	VARCHAR(20)
	, RESULT		DEC(10,1)
)

DECLARE @TBL_PLAN TABLE
(
	CATEGORY		VARCHAR(20)
	, CATEGORY_SORT	INT
	, PERIOD		INT
	, YR			INT
	, PER_DIEM_SORT	INT
	, PER_DIEM_TYPE	VARCHAR(20)
	, RESULT		DEC(10,1)
)

DECLARE @TBL_ACTUAL TABLE
(
	CATEGORY		VARCHAR(20)
	, CATEGORY_SORT	INT
	, PERIOD		INT
	, YR			INT
	, PER_DIEM_SORT	INT
	, PER_DIEM_TYPE	VARCHAR(20)
	, RESULT		DEC(10,1)
)

DECLARE @TBL_VARIANCE TABLE
(
	CATEGORY		VARCHAR(20)
	, CATEGORY_SORT	INT
	, PERIOD		INT
	, YR			INT
	, PER_DIEM_SORT	INT
	, PER_DIEM_TYPE	VARCHAR(20)
	, RESULT		DEC(10,1)
)

INSERT INTO @TBL_BUDGET
	SELECT	CATEGORY
			, CATEGORY_SORT
			, PERIOD
			, YR
			, CASE WHEN PER_DIEM_TYPE = 'Per Diem Days'	THEN 4
				WHEN PER_DIEM_TYPE = 'Lodging'			THEN 5
				WHEN PER_DIEM_TYPE = 'Flight'			THEN 6
				WHEN PER_DIEM_TYPE = 'Rental Car'		THEN 7 END AS PER_DIEM_SORT
			, PER_DIEM_TYPE
			, RESULT
	FROM
	(
		SELECT  'Budget' AS CATEGORY
				, 1 AS CATEGORY_SORT
				, period_no	AS PERIOD
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS YR
				, budg_audio_per_diems		AS 'Per Diem Days'
				, budg_audio_lodging		AS 'Lodging'			
				, budg_audio_flight_wchg	AS 'Flight'		
				, budg_audio_car_rentals	AS 'Rental Car'
		FROM dbo.Examinetics$EXM_Budget_NEW B
			INNER JOIN MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
		WHERE plan_type = @PARM_PLAN
			AND entry_type = 'PLAN'
			AND month_date BETWEEN @PARM_START AND @PARM_STOP
	) T
	UNPIVOT
	(
		RESULT FOR PER_DIEM_TYPE IN ([Per Diem Days], [Lodging], [Flight], [Rental Car])
	) P

INSERT INTO @TBL_PLAN
	SELECT	CATEGORY
			, CATEGORY_SORT
			, PERIOD
			, YR
			, CASE WHEN PER_DIEM_TYPE = 'Per Diem Days'	THEN 4
				WHEN PER_DIEM_TYPE = 'Lodging'			THEN 5
				WHEN PER_DIEM_TYPE = 'Flight'			THEN 6
				WHEN PER_DIEM_TYPE = 'Rental Car'		THEN 7 END AS PER_DIEM_SORT
			, PER_DIEM_TYPE
			, RESULT
	FROM
	(
		SELECT  'Plan' AS CATEGORY
				, 2 AS CATEGORY_SORT
				, period_no	AS PERIOD
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS YR
				, plan_audio_per_diems		AS 'Per Diem Days'
				, plan_audio_lodging		AS 'Lodging'		
				, plan_audio_flights		AS 'Flight'		
				, plan_audio_car_rentals	AS 'Rental Car'
		FROM dbo.Examinetics$EXM_Budget_NEW B
			INNER JOIN MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
		WHERE plan_type = @PARM_PLAN
			AND entry_type = 'PLAN'
			AND month_date BETWEEN @PARM_START AND @PARM_STOP
	) T
	UNPIVOT
	(
		RESULT FOR PER_DIEM_TYPE IN ([Per Diem Days], [Lodging], [Flight], [Rental Car])
	) P

INSERT INTO @TBL_ACTUAL
	SELECT	CATEGORY
			, CATEGORY_SORT
			, PERIOD
			, YR
			, CASE WHEN PER_DIEM_TYPE = 'Breakfast'		THEN 1
				WHEN PER_DIEM_TYPE = 'Lunch'			THEN 2
				WHEN PER_DIEM_TYPE = 'Dinner'			THEN 3
				WHEN PER_DIEM_TYPE = 'Per Diem Days'	THEN 4
				WHEN PER_DIEM_TYPE = 'Lodging'			THEN 5
				WHEN PER_DIEM_TYPE = 'Flight'			THEN 6
				WHEN PER_DIEM_TYPE = 'Rental Car'		THEN 7 END AS PER_DIEM_SORT
			, PER_DIEM_TYPE
			, RESULT
	FROM
	(
		SELECT	'Actual' AS CATEGORY
				, 3 AS CATEGORY_SORT
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WE) AS PERIOD
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(WE) AS YR
				, CONVERT(DEC(10,1), SUM(R.BREAKFAST))			AS 'Breakfast'
				, CONVERT(DEC(10,1), SUM(R.LUNCH))				AS 'Lunch'
				, CONVERT(DEC(10,1), SUM(R.DINNER))				AS 'Dinner'
				, CONVERT(DEC(10,1), (((SUM(R.BREAKFAST) * 5) + (SUM(R.LUNCH) * 7) + (SUM(R.DINNER) * 14)) * 1.0) / 26)		AS 'Per Diem Days'
				, CONVERT(DEC(10,1), SUM(R.LODGING))			AS 'Lodging'	
				, CONVERT(DEC(10,1), SUM(R.ACT_FLIGHT))			AS 'Flight'		
				, CONVERT(DEC(10,1), SUM(R.ACT_RENTAL_CAR))		AS 'Rental Car'
		FROM
		(
			SELECT	P.employee_no											AS EMPLOYEE_ID
					, RES.Name												AS OHS_NAME
					, DATEADD (D, -1 * DatePart (DW, P.date) + 1, P.date)	AS WE
					, SUM(P.breakfast_actual)	AS BREAKFAST
					, SUM(P.lunch_actual)		AS LUNCH
					, SUM(P.dinner_actual)		AS DINNER
					, SUM(P.lodging_actual)		AS LODGING
					, T.ACT_FLIGHT				AS ACT_FLIGHT
					, T.ACT_RENTAL_CAR			AS ACT_RENTAL_CAR
			FROM dbo.[Examinetics$Per Diem] P
				INNER JOIN dbo.[Examinetics$Resource] RES ON RES.No_ = P.employee_no
				LEFT OUTER JOIN
				(	--  TRAVEL information WITH FLIGHT
					SELECT	DISTINCT employee_no AS EMPLOYEE_ID
							, week AS WE
							, travel_no
							, CASE WHEN one_way > 0 OR round_trip > 0 THEN COALESCE(one_way, 0) + COALESCE(round_trip * 2, 0) ELSE 0 END AS ACT_FLIGHT
							, rental_days AS ACT_RENTAL_CAR
					FROM dbo.[Examinetics$travel]
				) T ON T.EMPLOYEE_ID = P.employee_no
					AND T.WE = DATEADD (D, -1 * DatePart (DW, P.date) + 1, P.date)
			WHERE P.date BETWEEN @PARM_START AND @PARM_STOP 
			GROUP BY P.employee_no
					, RES.Name
					, DATEADD (D, -1 * DatePart (DW, P.date) + 1, P.date)
					, T.ACT_FLIGHT
					, T.ACT_RENTAL_CAR
		) R
		GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WE)
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(WE)
	) T
	UNPIVOT
	(
		RESULT FOR PER_DIEM_TYPE IN ([Breakfast], [Lunch], [Dinner], [Per Diem Days], [Lodging], [Flight], [Rental Car])
	) P

--SELECT * FROM @TBL_ACTUAL WHERE PERIOD = 3

INSERT INTO @TBL_ACTUAL
	SELECT	A.CATEGORY
			, A.CATEGORY_SORT
			, A.PERIOD
			, A.YR
			, A.PER_DIEM_SORT
			, A.PER_DIEM_TYPE
			, A.RESULT
	FROM
	(
		SELECT	'Actual' AS CATEGORY
				, 3 AS CATEGORY_SORT
				, B.PERIOD
				, B.YR
				, C.PER_DIEM_SORT
				, C.PER_DIEM_TYPE
				, 0 AS RESULT
		FROM
		(
			SELECT	DISTINCT PERIOD
					, YR
			FROM @TBL_BUDGET
		) B
			CROSS JOIN
				(
					SELECT	DISTINCT PER_DIEM_SORT
							, PER_DIEM_TYPE
					FROM @TBL_ACTUAL
				) C
	) A
		LEFT JOIN @TBL_ACTUAL B ON B.CATEGORY = A.CATEGORY
								AND B.CATEGORY_SORT = A.CATEGORY_SORT
								AND B.PERIOD = A.PERIOD
								AND B.YR = A.YR
	WHERE B.CATEGORY IS NULL

--UPDATE T
--SET T.RESULT = A.RESULT
--FROM @TBL_ACTUAL T
--	INNER JOIN
--		(
--			SELECT	PERIOD
--					, YR
--					, CONVERT(DEC(10,1), SUM(RESULT) / 3.0) AS RESULT
--			FROM @TBL_ACTUAL
--			WHERE PER_DIEM_TYPE IN ('Breakfast', 'Lunch', 'Dinner')
--			GROUP BY PERIOD
--					, YR
--		) A ON A.PERIOD = T.PERIOD
--			AND A.YR = T.YR
--WHERE T.PER_DIEM_TYPE = 'Per Diem Days'

INSERT INTO @TBL_VARIANCE
	SELECT	'Bud Vs. Act' AS CATEGORY
			, 4 AS CATEGORY_SORT
			, B.PERIOD
			, B.YR
			, B.PER_DIEM_SORT
			, B.PER_DIEM_TYPE
			, A.RESULT - B.RESULT AS RESULT
	FROM @TBL_BUDGET B
		LEFT OUTER JOIN @TBL_ACTUAL A ON A.PERIOD = B.PERIOD
									AND A.YR = B.YR
									AND A.PER_DIEM_SORT = B.PER_DIEM_SORT

	UNION ALL
	SELECT	'Plan Vs. Act' AS CATEGORY
			, 5 AS CATEGORY_SORT
			, P.PERIOD
			, P.YR
			, P.PER_DIEM_SORT
			, P.PER_DIEM_TYPE
			, A.RESULT - P.RESULT AS RESULT
	FROM @TBL_PLAN P
		LEFT OUTER JOIN @TBL_ACTUAL A ON A.PERIOD = P.PERIOD
									AND A.YR = P.YR
									AND A.PER_DIEM_SORT = P.PER_DIEM_SORT
SELECT *
FROM
(		
	SELECT *
	FROM @TBL_BUDGET

	UNION ALL
	SELECT *
	FROM @TBL_PLAN

	UNION ALL
	SELECT *
	FROM @TBL_ACTUAL

	UNION ALL
	SELECT *
	FROM @TBL_VARIANCE
) T
