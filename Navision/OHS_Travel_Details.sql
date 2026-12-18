
DECLARE @PARM_PERIOD		INT
DECLARE @PARM_YR		INT
DECLARE @PARM_DEPT		VARCHAR(20)

SET @PARM_PERIOD = 1
SET @PARM_YR	= 2014
SET @PARM_DEPT	= 'AD'


SELECT	Period
		, Yr
		, Passenger
		, Dept
		, CASE WHEN Dept = 'PS' THEN 'Pro Svcs' ELSE Dept_Description END AS Dept_Description
		, Confirmation_No
		, Book_Date
		, Dept_Date
		, Booked_Days
		, Trip
		, Round_One
		, Depart_Airport
		, Arrive_Airport
		, Cost
		, Cancelled
		, Exchange_Y_N
		, Exchange_Ticket_Amt
		, Exchange_Fee
		, Ticket_Amount
		, O_C
		, Trip_Purpose
		, Trip_Purpose_Description
		--, CASE WHEN O_C = 0 AND Exchange_Ticket_Amt = 0 AND cancelled = 0 THEN 'Original'
		--	WHEN (O_C = 1 OR (O_C = 0 AND Exchange_Ticket_Amt > 0)) AND cancelled = 0 THEN 'Change'
		--	WHEN cancelled = 1 THEN 'Cancelled' END AS TYPE


FROM
(
	SELECT	dbo.uf_NAV_AccountingPeriodNo(T.start_date)													AS Period
			, dbo.uf_NAV_AccountingPeriodYear(T.start_date)												AS Yr
			, T.Passenger_Last_Name + ', ' + T.Passenger_First_Name										AS Passenger
			, CASE WHEN T.Dept_Code = '' THEN 'NA' ELSE T.Dept_Code END									AS Dept
			, CASE WHEN T.Dept_Code = '' THEN 'Unassigned' ELSE OS.abbreviation END						AS Dept_Description
			, T.confirmation_no																			AS Confirmation_No
			, T.book_date																				AS Book_Date
			, T.start_date																				AS Dept_Date
			, DATEDIFF(d, T.book_date, T.start_date)													AS Booked_Days
			, CASE WHEN T.round_one = 1 THEN 'One Way' ELSE 'Round Trip' END							AS Trip
			, T.round_one																				AS Round_One
			, T.depart_airport																			AS Depart_Airport
			, T.arrive_airport																			AS Arrive_Airport
			, T.cost - T.Transaction_fee																AS Cost
			, T.cancelled																				AS Cancelled
			, CASE WHEN T.Exchange_Org_Ticket <> '' THEN 1 ELSE 0 END									AS Exchange_Y_N
			, CASE WHEN T.Exchange_Org_Ticket <> '' THEN T.Exchange_Ticket_Amt ELSE 0 END				AS Exchange_Ticket_Amt
			, CASE WHEN T.Exchange_Org_Ticket <> '' THEN T.Exchange_fee ELSE 0 END						AS Exchange_Fee
			, CASE WHEN T.Exchange_Org_Ticket <> '' THEN T.Ticket_Amount /*+ T.Transaction_fee */ELSE 0 END	AS Ticket_Amount
			, OS1.[alert_count]																			AS O_C
			, T.Trip_Purpose																			AS Trip_Purpose
			, OS1.abbreviation																			AS Trip_Purpose_Description

	FROM EXAM_PROD.dbo.[Examinetics$travel_reservations] T
		LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS ON OS.type = 'TRAVEL_DEPT'
								AND OS.setting = T.Dept_Code
		LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Option_Settings] OS1 ON OS1.type = 'TRIP_PURPOSE'
								AND OS1.setting = T.Trip_Purpose
	WHERE T.type = 'FLIGHT'
) T
WHERE Period = @PARM_PERIOD
	AND Yr = @PARM_YR
	AND Dept IN (@PARM_DEPT)
	--AND	CASE WHEN O_C = 0 AND Exchange_Ticket_Amt = 0 AND cancelled = 0 THEN 'Original'
	--		WHEN (O_C = 1 OR (O_C = 0 AND Exchange_Ticket_Amt > 0)) AND cancelled = 0 THEN 'Change'
	--		WHEN cancelled = 1 THEN 'Cancelled' END = 'Original'
ORDER BY Passenger
		, Dept_Date
