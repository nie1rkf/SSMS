select dbo.uf_NAV_WOL_TotalDayRates('343308')
--select * FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] where [Work Order No_] = '343308'
--select * FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] where [Work Order No_] = '343308'

select dbo.uf_NAV_RSE_TotalChargedHours('343308')

declare @VAR_CustomerNo varchar(20)
	SET	@VAR_CustomerNo = (
							SELECT	[Customer No_]	
							FROM	EXAM_PROD.dbo.[Examinetics$Work Order Header]
							WHERE	(No_ = '343308')
						  )
select @VAR_CustomerNo as VAR_CustomerNo

declare @VAR_WOstart datetime
	SET	@VAR_WOstart = (
							SELECT	[Service Start Date]	
							FROM	EXAM_PROD.dbo.[Examinetics$Work Order Header]
							WHERE	(No_ = '343308')
						)
select @VAR_WOstart as VAR_WOstart


declare @VAR_CustomerHalfHours dec(10,2)	
	SET	@VAR_CustomerHalfHours = dbo.uf_NAV_Contract_DayHours(0.5, @VAR_CustomerNo, @VAR_WOstart, 1)
	 
select @VAR_CustomerHalfHours as VAR_CustomerHalfHours

-- Compares Shifts to Contract Hours. 
SELECT	SUM(shift_count) AS total_days
FROM
(
SELECT	CASE WHEN SUM(shift_dur) <= CAST(@VAR_CustomerHalfHours AS decimal) THEN 0.5 ELSE 1.0 END AS shift_count
FROM
(
	SELECT	CAST([Shift Code] AS varchar(20)) AS shift_code
			, dbo.uf_NAV_DateClean(Date) AS shift_day
			, MAX(dbo.uf_NAV_TimeDuration([Start Time], [Stop Time])) AS shift_dur
			--, dbo.uf_NAV_TimeDuration([Start Time], [Stop Time]) AS shift_dur
	FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
	WHERE Purpose = 'SHIFT'
		AND [Work Order No_] = '343308'
	GROUP BY [Shift Code]
			, dbo.uf_NAV_DateClean(Date)
) AS SHIFT_MAX
GROUP BY shift_day
) AS SHIFT_TOTAL

declare @VAR_contract varchar(20)
	SET @VAR_contract = dbo.uf_NAV_Contract_ForDate('243020', '2014-10-24 00:00:00.000')

    IF (@VAR_contract IS NULL) OR ('243020' IS NULL) OR ('2014-10-24 00:00:00.000' IS NULL) 
		SET @VAR_contract = 'DEFAULT'

	select @VAR_contract

-- next, get the half or whole day value, based on the contract	

declare @VAR_result dec(10,2)
		SET @VAR_result = 
			(				
				SELECT TOP (1) half_day
				FROM	EXAM_PROD.dbo.Examinetics$Contract
				WHERE	(contract_no = @VAR_contract)
			)
		IF (@VAR_result <= 0)
			SET @VAR_result = NULL
		SET @VAR_result = ISNULL(@VAR_result, 4)

-- convert into work hours (instead of test hours) 
	IF (1 <> 0)
		SET @VAR_result = @VAR_result + 1.75

-- report our result

select @VAR_result
