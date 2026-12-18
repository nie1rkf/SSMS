
declare	@CONST_return	varchar(20)				-- type of result to return ('ST', 'OT', 'DT')
declare	@CONST_Res		varchar(20)				-- resource number
declare	@CONST_start	datetime					-- start date (should be a Sunday)
declare	@CONST_end		datetime					-- end date (should be a Saturday)

set @CONST_return	= 'DT'
set @CONST_Res		= '100571'	-- CA
--set @CONST_Res		= '100320'	-- Non-CA
set @CONST_start	= '10/25/2015'
set @CONST_end		= '10/31/2015'


	DECLARE @VAR_result			DEC(7,2)
	DECLARE @VAR_first			INT
	DECLARE	@VAR_last			INT
	DECLARE @VAR_week			INT
	DECLARE @VAR_resstate		VARCHAR(20)
	DECLARE @VAR_resgroup		VARCHAR(20)
	DECLARE	@VAR_AT				DEC(7,2)
	DECLARE	@VAR_ST				DEC(7,2)
	DECLARE	@VAR_OT				DEC(7,2)
	DECLARE	@VAR_DT				DEC(7,2)
	DECLARE	@VAR_AT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_WEEK		DEC(7,2)
	DECLARE	@VAR_OT_WEEK		DEC(7,2)
	DECLARE	@VAR_DT_WEEK		DEC(7,2)
	DECLARE	@VAR_SHIFT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_DAY			DEC(7,2)
	DECLARE	@VAR_OT_DAY			DEC(7,2)
	DECLARE	@VAR_DT_DAY			DEC(7,2)
	DECLARE @VAR_today			DATETIME
	DECLARE @VAR_AllStart		DATETIME
	DECLARE @VAR_AllEnd			DATETIME
	DECLARE	@VAR_AllTO			DEC(7,2)
	DECLARE	@VAR_AllROT			DEC(7,2)
	DECLARE @VAR_HOLIDAY		DEC(7,2)
	DECLARE @REC_purpose		VARCHAR(20)
	DECLARE @REC_date			DATETIME
	DECLARE @REC_duration		DEC(7,2)
	DECLARE @REC_prod			INT
	DECLARE @REC_paid			INT
	DECLARE	@VAR_DAYS			INT

	-- Set the first and last week to summarize based on parameters
	-- Had to to change @CONST_start from start of week (Sunday) to end of week (Saturday) because of year ending splits the week number
	-- This sets @VAR_first as the true week number of the week
	-- Reason is 12/29/2013 (Sunday) is week 53 of the year and then switches to the week 1 on Wednesday 1/1/2014
	-- RKF - 1/24/2014
	SET @VAR_first = DATEPART(wk, DATEADD(d, 7 - DATEPART(dw, @CONST_start), @CONST_start))
	SET @VAR_last  = DATEPART(wk, @CONST_end)

-- get the resource's state and group value
	SET @VAR_resstate = (SELECT	County					FROM EXAM_PROD.dbo.Examinetics$Resource	WHERE @CONST_Res = No_)
	SET @VAR_resgroup = (SELECT	[Resource Group No_]	FROM EXAM_PROD.dbo.Examinetics$Resource	WHERE @CONST_Res = No_)

-- loop through every requested week and summarize the ST, OT and DT results for each
	SET @VAR_AT		= 0.00
	SET @VAR_ST		= 0.00
	SET @VAR_OT		= 0.00
	SET @VAR_DT		= 0.00
	SET @VAR_today	= '1/1/1900'	
	SET @VAR_HOLIDAY = 0.00
	SET @VAR_week	= @VAR_first
	SET @VAR_DAYS	= 0

	WHILE (@VAR_week <= @VAR_last)
	BEGIN
		-- clear the weekly regular-time variables
		SET @VAR_AT_WEEK		= 0.00
		SET @VAR_ST_WEEK		= 0.00
		SET @VAR_OT_WEEK		= 0.00
		SET @VAR_DT_WEEK		= 0.00
		SET @VAR_SHIFT_WEEK		= 0.00
		SET @VAR_ST_DAY			= 0.00
		SET @VAR_OT_DAY			= 0.00
		SET @VAR_DT_DAY			= 0.00

		-- Declare the cursor, now that the variables are set
		DECLARE Cursor_RSE cursor FOR
			SELECT	Purpose
					, Date
					, duration_total
					, productive_time
					, paid_time
			FROM
			(
				SELECT	RSE.Purpose
						, RSE.Date
						, CASE	WHEN (ISNULL(RSE.duration_actual, 0) - RSE.break_time) < 0 THEN 0
								ELSE (ISNULL(RSE.duration_actual, 0) - RSE.break_time)
								END AS duration_total
						, OS.productive_time
						, OS.paid_time
						, start_actual
				FROM EXAM_PROD.dbo.uv_SQL_RSE_SplitShifts RSE 
					INNER JOIN EXAM_PROD.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
				WHERE RSE.Type = 1
					AND (RSE.Res_no = @CONST_Res OR RSE.Res_no = 'HOLIDAY')
					AND RSE.Date BETWEEN @CONST_start AND @CONST_end
					AND OS.type = 'RESSCHED_TYPE'
					AND DATEPART(wk, RSE.Date) = @VAR_week
					AND RSE.duration_actual IS NOT NULL
			) X
			WHERE X.duration_total > 0
			ORDER BY X.Date
					, start_actual
	    OPEN Cursor_RSE
	    FETCH NEXT
		FROM Cursor_RSE
		INTO @REC_purpose, @REC_date, @REC_duration, @REC_prod, @REC_paid

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS <> -1)
		BEGIN

			IF (@VAR_resstate <> 'CA')
			BEGIN
				-- If hours are paid (ignore unpaid hours) AND If hours are productive (work hours)
				IF @REC_paid <> 0 AND @REC_prod <> 0
				BEGIN
					-- Keep track of SHIFT hours this week to be used later in administering AT
					IF (@REC_purpose = 'SHIFT')
					BEGIN
						SET @VAR_SHIFT_WEEK = @VAR_SHIFT_WEEK + @REC_duration
					END	
					-- Daily tabulation of hours
					-- Non Californians get OT when week hours worked are > 40 (no DT)
					SET @VAR_ST_WEEK = @VAR_ST_WEEK + @REC_duration
				END
			END

			-- Californians get OT when week hours worked are > 40 or day hours worked > 8
			-- Californians get DT when day hours worked are > 12
			-- Process a 40+ hours week first
			IF (@VAR_resstate = 'CA')
			BEGIN
				-- add the old day variables and then clear them
				IF @VAR_today <> @REC_date
				BEGIN
					-- now process ST and DT normally (by day)
					-- Calculate DT
					IF @VAR_ST_DAY > 12.0
					BEGIN
						SET @VAR_DT_DAY = @VAR_DT_DAY + (@VAR_ST_DAY - 12.0)
						SET @VAR_OT_DAY = 4.0
						SET @VAR_ST_DAY = 8.0
					END
					-- Calculate OT
					ELSE 
					IF @VAR_ST_DAY BETWEEN  8.0 AND 12.0 
					BEGIN
						SET @VAR_OT_DAY = @VAR_OT_DAY + (@VAR_ST_DAY - 8.0)
						SET @VAR_ST_DAY = 8.0
					END

					SET @VAR_ST_WEEK	= @VAR_ST_WEEK + @VAR_ST_DAY
					SET @VAR_OT_WEEK	= @VAR_OT_WEEK + @VAR_OT_DAY
					SET @VAR_DT_WEEK	= @VAR_DT_WEEK + @VAR_DT_DAY
					SET @VAR_ST_DAY		= 0.00
					SET @VAR_OT_DAY		= 0.00
					SET @VAR_DT_DAY		= 0.00
					SET @VAR_today		= @REC_date
					SET @VAR_DAYS		= @VAR_DAYS + 1
				END

				IF @REC_paid <> 0 AND @REC_prod <> 0
				BEGIN
					-- Keep track of SHIFT hours this week
					IF (@REC_purpose = 'SHIFT')
					BEGIN
						SET @VAR_SHIFT_WEEK = @VAR_SHIFT_WEEK + @REC_duration
					END	

					IF @VAR_DAYS = 7
					BEGIN
						SET @VAR_DT_DAY = @VAR_DT_DAY + @REC_duration
					END
					ELSE
					BEGIN	
						SET @VAR_ST_DAY	= @VAR_ST_DAY + @REC_duration
					END
				END
			END

			-- fetch next record
			FETCH NEXT
	        FROM Cursor_RSE
	        INTO @REC_purpose, @REC_date, @REC_duration, @REC_prod, @REC_paid
	    END

		-- Clean up the last day of the CURSOR for CA techs in case they work over 8 hrs in the day
		IF (@VAR_resstate = 'CA')
		BEGIN
			IF @VAR_ST_DAY > 12.0
			BEGIN
				SET @VAR_DT_DAY = @VAR_DT_DAY + (@VAR_ST_DAY - 12.0)
				SET @VAR_OT_DAY = 4.0
				SET @VAR_ST_DAY = 8.0
			END
			-- Calculate OT
			ELSE 
			IF @VAR_ST_DAY BETWEEN  8.0 AND 12.0 
			BEGIN
				SET @VAR_OT_DAY = @VAR_OT_DAY + (@VAR_ST_DAY - 8.0)
				SET @VAR_ST_DAY = 8.0
			END
		END

		-- Add the FINAL day's totals to the week
		SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_ST_DAY
		SET @VAR_OT_WEEK = @VAR_OT_WEEK + @VAR_OT_DAY
		SET @VAR_DT_WEEK = @VAR_DT_WEEK + @VAR_DT_DAY

		-- SPLIT if the regular hours are above 40
		IF (@VAR_ST_WEEK > 40.00)
		BEGIN
			SET @VAR_OT_WEEK = @VAR_OT_WEEK + (@VAR_ST_WEEK - 40.0)
			SET @VAR_ST_WEEK = 40.0
		END

		-- Add 2 ADMIN hour if they worked any SHIFT hours this week (calculate OT by normal standards because it didn't occur on one specific day)
		-- Effective 2/2/2014
		-- WHD #13354 | RKF | Dec 5, 2013
		-- WHD #51279 | RKF | June 2, 2014 -- Modifiy the OHS Timecard so the OHS_TEMP Position's Admin Time = .05 hrs instead of 2.00 hrs 
		IF (@VAR_SHIFT_WEEK > 0.00 AND @CONST_start >= '2/2/2014')
		BEGIN
			IF (@VAR_resgroup IN ('OHS_AUDIO_FT', 'OHS_AUDIO_ROT', 'OHS_TEMP', 'OHS_AUDIO_CHR'))
			BEGIN
				IF @VAR_ST_WEEK < 40
				BEGIN
					IF @VAR_ST_WEEK <= CASE WHEN @VAR_resgroup = 'OHS_TEMP' THEN 39.5 ELSE 38 END
					BEGIN
						SET @VAR_AT_WEEK = 0.00
					END
					ELSE
					BEGIN 
						SET @VAR_AT_WEEK = 2.00 - (40.00 - @VAR_ST_WEEK )
					END
				END
				ELSE
				BEGIN
					SET @VAR_AT_WEEK = CASE WHEN @VAR_resgroup = 'OHS_TEMP' THEN 0.5 ELSE 2.00 END
				END
			END
			ELSE
			BEGIN
				SET @VAR_AT_WEEK = 2.00
			END
		END
		ELSE
		BEGIN
			SET @VAR_AT_WEEK = 0.00
		END

		-- Enforce Resource Group based minimum hours
		IF (@VAR_resgroup IN ('OHS_AUDIO_FT', 'OHS_AUDIO_ROT', 'OHS_AUDIO_CHR'))
		BEGIN
			-- create a start and end of THIS week so we can call functions
			SET @VAR_AllStart = DATEADD (wk , @VAR_week - @VAR_first, @CONST_start)
			SET @VAR_AllEnd   = DATEADD (d  , 6, @VAR_AllStart)
			SET @VAR_AllTO = Nav_Reports.dbo.NAV_OHS_SumHours(@VAR_AllStart, @VAR_AllEnd, @CONST_Res, 'ALLTO')
			SET @VAR_AllROT = Nav_Reports.dbo.NAV_OHS_ROTHours(@VAR_AllStart, @VAR_AllEnd, @CONST_Res)
			IF ((@VAR_AllROT IS NULL) OR (@VAR_AllROT <= 0.0)) AND ((@VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO + @VAR_AT_WEEK /*Add Admin Time to ST*/ ) < 40.0)
				SET @VAR_ST_WEEK = (40.0 - (@VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO + @VAR_AT_WEEK /*Add Admin Time to ST*/))
		END

		-- Enforce no OT/DT when working on a ROTATION week
		IF (@VAR_AllROT > 0.00)
		BEGIN
			SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK
			SET @VAR_OT_WEEK = 0.00
			SET @VAR_DT_WEEK = 0.00
		END

		-- Add week records to totals
		SET @VAR_AT = @VAR_AT + @VAR_AT_WEEK
		SET @VAR_ST = @VAR_ST + @VAR_ST_WEEK
		SET @VAR_OT = @VAR_OT + @VAR_OT_WEEK
		SET @VAR_DT = @VAR_DT + @VAR_DT_WEEK

		-- Release cursor
		CLOSE Cursor_RSE
		DEALLOCATE Cursor_RSE
		SET @VAR_week = @VAR_week + 1
	END


-- Report the result
	IF (@CONST_return = 'ST')
	BEGIN
		IF @VAR_ST < 40
		BEGIN
			SET @VAR_result = @VAR_ST + @VAR_AT
		END
		ELSE BEGIN
			SET @VAR_result = @VAR_ST
		END
	END

	IF (@CONST_return = 'OT')
	BEGIN
		IF @VAR_ST < 40
		BEGIN
			SET @VAR_result = @VAR_OT
		END 
		ELSE BEGIN
			SET @VAR_result = @VAR_OT + @VAR_AT
		END
	END

	IF (@CONST_return = 'DT')
		SET @VAR_result = @VAR_DT
	IF (@CONST_return = 'AT')
		SET @VAR_result = @VAR_AT

 	select	CASE WHEN  @VAR_ST < 40 THEN @VAR_ST + @VAR_AT ELSE @VAR_ST END AS ST
			, CASE WHEN  @VAR_ST < 40 THEN @VAR_OT ELSE @VAR_OT + @VAR_AT END AS OT
			, @VAR_DT AS DT
			, @VAR_AT AS AT
	

	
	


select	Nav_Reports.dbo.NAV_OHS_RuleHours('ST', @CONST_Res, @CONST_start, @CONST_end) AS ST_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours('OT', @CONST_Res, @CONST_start, @CONST_end) AS OT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours('DT', @CONST_Res, @CONST_start, @CONST_end) AS DT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours('AT', @CONST_Res, @CONST_start, @CONST_end) AS AT_OLD

select	  Nav_Reports.dbo.NAV_OHS_RuleHours_TEST('ST', @CONST_Res, @CONST_start, @CONST_end) AS ST_NEW
		, Nav_Reports.dbo.NAV_OHS_RuleHours_TEST('OT', @CONST_Res, @CONST_start, @CONST_end) AS OT_NEW
		, Nav_Reports.dbo.NAV_OHS_RuleHours_TEST('DT', @CONST_Res, @CONST_start, @CONST_end) AS DT_NEW
		, Nav_Reports.dbo.NAV_OHS_RuleHours_TEST('AT', @CONST_Res, @CONST_start, @CONST_end) AS AT_NEW
