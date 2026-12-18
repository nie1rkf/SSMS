
DECLARE	@CONST_return	VARCHAR(20)	-- type of result to return ('ST', 'OT', 'DT')
DECLARE	@CONST_Res		VARCHAR(20)	-- resource number
DECLARE	@CONST_start	DATETIME	-- start date (should be a Sunday)
DECLARE	@CONST_end		DATETIME	-- end date (should be a Saturday)

set @CONST_return	= 'ST'
set @CONST_Res		= '101849'	-- non-CA
--set @CONST_Res		= '100984'	-- Hourly
--set @CONST_Res		= '100382'	-- 'CA'
--set @CONST_Res		= '101534'	-- 'CO'
set @CONST_start	= '3/15/2020'
set @CONST_end		= '3/21/2020'

-- =======================================================================================================================================
	DECLARE @VAR_resstate		VARCHAR(20)
	DECLARE @VAR_resgroup		VARCHAR(20)
	DECLARE @VAR_HOLIDAY		DEC(7,2)
	DECLARE	@VAR_DAYS			INT
	DECLARE	@VAR_AT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_WEEK		DEC(7,2)
	DECLARE	@VAR_OT_WEEK		DEC(7,2)
	DECLARE	@VAR_DT_WEEK		DEC(7,2)
	DECLARE	@VAR_SHIFT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_DAY			DEC(7,2)
	DECLARE	@VAR_OT_DAY			DEC(7,2)
	DECLARE	@VAR_DT_DAY			DEC(7,2)
	DECLARE	@VAR_AllTO			DEC(7,2)
	DECLARE	@VAR_AllROT			DEC(7,2)
	DECLARE @VAR_result			DEC(7,2)
	DECLARE @REC_purpose		VARCHAR(20)
	DECLARE @REC_date			DATETIME
	DECLARE @REC_duration		DEC(7,2)
	DECLARE @REC_prod			INT
	DECLARE @REC_paid			INT

	-- Get the resource's state and group value
	SET @VAR_resstate	= (SELECT	County					FROM EXM_NAVISION.dbo.Examinetics$Resource	WHERE No_ = @CONST_Res)
	SET @VAR_resgroup	= (SELECT	[Resource Group No_]	FROM EXM_NAVISION.dbo.Examinetics$Resource	WHERE No_ = @CONST_Res)

	-- Clear the weekly regular-time variables
	SET @VAR_HOLIDAY		= 0.00
	SET @VAR_DAYS			= 1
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
			SELECT	RSE.Date
					, SUM(CASE	WHEN RSE.Purpose = 'SHIFT' THEN 1 ELSE 0 END) AS Purpose
					, SUM(CASE	WHEN (ISNULL(RSE.duration_actual, 0) - RSE.break_time) < 0 THEN 0
								ELSE (ISNULL(RSE.duration_actual, 0) - RSE.break_time)
								END) AS duration_total
					, OS.productive_time
					, OS.paid_time	
			FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																	AND OS.type = 'RESSCHED_TYPE'
			WHERE RSE.Type = 1
				AND (RSE.Res_no = @CONST_Res OR RSE.Res_no = 'HOLIDAY')
				AND RSE.Date BETWEEN @CONST_start AND @CONST_end
				AND RSE.duration_actual IS NOT NULL
			GROUP BY Date
					, OS.productive_time
					, OS.paid_time	
		) X
		WHERE X.duration_total > 0
		ORDER BY X.Date

	    OPEN Cursor_RSE
	    FETCH NEXT
		FROM Cursor_RSE
		INTO @REC_purpose, @REC_date, @REC_duration, @REC_prod, @REC_paid

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS <> -1)
		BEGIN
			-- If hours are paid (ignore unpaid hours) AND if hours are productive (work hours)
			IF @REC_paid <> 0 AND @REC_prod <> 0
			BEGIN
				-- Keep track of SHIFT hours this week to be used later in administering AT
				IF (@REC_purpose = 1)
				BEGIN
					SET @VAR_SHIFT_WEEK = @VAR_SHIFT_WEEK + @REC_duration
				END	
		
				------------------------------------------------------------------------------------------------------------------------------------------
					-- Daily tabulation of hours
					-- Non Californians get OT when week hours worked are > 40 (no DT)
				------------------------------------------------------------------------------------------------------------------------------------------
				IF (@VAR_resstate <> 'CA')
				BEGIN
					SET @VAR_ST_DAY = @REC_duration

					SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_ST_DAY
					SET @VAR_ST_DAY = 0.00
				END
	
				------------------------------------------------------------------------------------------------------------------------------------------
				-- Californians get OT when week hours worked are > 40 or day hours worked > 8
				-- Californians get DT when day hours worked are > 12
				-- Process a 40+ hours week first
				------------------------------------------------------------------------------------------------------------------------------------------
				IF (@VAR_resstate = 'CA')
				BEGIN
					
					SET @VAR_ST_DAY = @REC_duration

					--  If OHS is working a 7th day in the week, time worked that date is considered DT
					IF @VAR_DAYS = 7
					BEGIN
						SET @VAR_DT_DAY = @VAR_DT_DAY + @REC_duration
					END
					ELSE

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
					SET @VAR_DAYS		= @VAR_DAYS + 1
				END
			END
				-- fetch next record
				FETCH NEXT
				FROM Cursor_RSE
				INTO @REC_purpose, @REC_date, @REC_duration, @REC_prod, @REC_paid
		END
		-- Release cursor
		CLOSE Cursor_RSE
		DEALLOCATE Cursor_RSE

		IF @VAR_SHIFT_WEEK > 0
		BEGIN
			SET @VAR_AT_WEEK	= CASE WHEN @VAR_resgroup = 'OHS_TEMP' THEN .50 ELSE 2.00 END
		END

		SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_AT_WEEK -- Add the ADMIN time to the Week's ST
		IF @VAR_ST_WEEK > 40	-- Look to see if ST > 40 after adding AT.  If so, ST > 40 will go to OT
		BEGIN
			SET @VAR_OT_WEEK = @VAR_OT_WEEK + (@VAR_ST_WEEK - 40)
			SET @VAR_ST_WEEK = 40
		END

		-- Enforce Resource Group based minimum hours
		IF (@VAR_resgroup IN ('OHS_AUDIO_FT', 'OHS_AUDIO_ROT', 'OHS_AUDIO_SNE'))
		BEGIN
			SET @VAR_AllTO = COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours_V2(@CONST_start, @CONST_end, @CONST_Res, 'ALLTO'), 0)
			SET @VAR_AllROT = COALESCE(Nav_Reports.dbo.NAV_OHS_ROTHours(@CONST_start, @CONST_end, @CONST_Res), 0)

			--===============================================================================================================================================================
			-- IF @VAR_AllROT = 0 AND ((@VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO) > 0 AND (@VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO) < 40.0)
			-- RKF - 7/11/2016 - Do not calculate and see if there are ZERO hours worked for Rotation Techs
			--					 OPERATIONS still want to pay Rotation Techs 40 hrs even if CSC's fail to schedule them work and they slip through the cracks
			IF @VAR_AllROT = 0 AND (@VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO) < 40.0
				SET @VAR_ST_WEEK = 40.0 - (@VAR_OT_WEEK + @VAR_DT_WEEK + @VAR_AllTO) 
			--===============================================================================================================================================================
		END

		-- Enforce no OT/DT when working on a ROTATION week
		IF (@VAR_AllROT > 0.00)
		BEGIN
			SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_OT_WEEK + @VAR_DT_WEEK
			SET @VAR_OT_WEEK = 0.00
			SET @VAR_DT_WEEK = 0.00
		END

-- Report the result
	IF @CONST_return = 'ST'
		SET @VAR_result = @VAR_ST_WEEK

	IF (@CONST_return = 'OT')
	BEGIN
		IF @VAR_ST_WEEK < 40
		BEGIN
			SET @VAR_result = @VAR_OT_WEEK
		END 
		ELSE 
		BEGIN
			SET @VAR_result = @VAR_OT_WEEK
		END
	END

	IF (@CONST_return = 'DT')
		SET @VAR_result = @VAR_DT_WEEK

	IF (@CONST_return = 'AT')
		SET @VAR_result = @VAR_AT_WEEK

	select @VAR_result

--===========================================================================================================================================
select	@VAR_ST_WEEK AS RAW_ST
		, @VAR_ST_WEEK AS ST
		, @VAR_OT_WEEK AS OT
		, @VAR_DT_WEEK AS DT
		, @VAR_AT_WEEK AS AT

select	  Nav_Reports.dbo.NAV_OHS_RuleHours_V2('ST', @CONST_Res, @CONST_start, @CONST_end) AS ST_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('OT', @CONST_Res, @CONST_start, @CONST_end) AS OT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('DT', @CONST_Res, @CONST_start, @CONST_end) AS DT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('AT', @CONST_Res, @CONST_start, @CONST_end) AS AT_OLD

