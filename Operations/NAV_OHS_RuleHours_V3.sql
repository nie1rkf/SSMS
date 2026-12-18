
DECLARE	@CONST_return	VARCHAR(20)	-- type of result to return ('ST', 'OT', 'DT')
DECLARE	@CONST_Res		VARCHAR(20)	-- resource number
DECLARE	@CONST_start	DATETIME	-- start date (should be a Sunday)
DECLARE	@CONST_end		DATETIME	-- end date (should be a Saturday)

set @CONST_return	= 'st'
set @CONST_Res		= '101707'	-- non-CA
--set @CONST_Res		= '101502' -- COVID Contractor
--set @CONST_Res		= '100984'	-- Hourly
set @CONST_Res		= '100014'	-- 'CA'
--set @CONST_Res		= '101766'	-- 'CO'
set @CONST_start	= '9/5/2021'
set @CONST_end		= DATEADD(DAY, 6, @CONST_start)

-- =======================================================================================================================================
	DECLARE @VAR_resstate		VARCHAR(20)
	DECLARE @VAR_resgroup		VARCHAR(20)
	DECLARE @VAR_HOLIDAY		DEC(7,2)
	DECLARE	@VAR_DAYS			INT
	DECLARE	@VAR_AT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_WEEK		DEC(7,2)
	DECLARE	@VAR_OT_WEEK		DEC(7,2)
	DECLARE	@VAR_DT_WEEK		DEC(7,2)
	DECLARE	@VAR_NIGHT_WEEK		DEC(7,2)
	DECLARE	@VAR_WE_WEEK		DEC(7,2)
	DECLARE	@VAR_SHIFT_WEEK		DEC(7,2)
	DECLARE	@VAR_ST_DAY			DEC(7,2)
	DECLARE	@VAR_OT_DAY			DEC(7,2)
	DECLARE	@VAR_DT_DAY			DEC(7,2)
	DECLARE	@VAR_AllTO			DEC(7,2)
	DECLARE	@VAR_AllROT			DEC(7,2)
	DECLARE @VAR_result			DEC(7,2)
	DECLARE @REC_rse			VARCHAR(20)
	DECLARE @REC_group			VARCHAR(20)
	DECLARE @REC_purpose		VARCHAR(20)
	DECLARE @REC_date			DATETIME
	DECLARE @REC_duration		DEC(7,2)
	DECLARE @REC_night			DEC(7,2)
	DECLARE @REC_we				DEC(7,2)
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
	SET @VAR_NIGHT_WEEK		= 0.00
	SET @VAR_WE_WEEK		= 0.00
	SET @VAR_SHIFT_WEEK		= 0.00
	SET @VAR_ST_DAY			= 0.00
	SET @VAR_OT_DAY			= 0.00
	SET @VAR_DT_DAY			= 0.00

	-- Declare the cursor, now that the variables are set
	DECLARE Cursor_RSE cursor FOR
		SELECT	Res_no
				, Resource_Group
				, DTE
				, SUM(Purpose) AS Purpose
				, SUM(Duration_Total) - SUM(Break_Time) AS Duration_Total
				, CASE WHEN SUM(Duration_Total) - SUM(COALESCE(Night, 0)) < SUM(COALESCE(Night, 0)) THEN SUM(COALESCE(Night, 0)) - SUM(SHIFT_Break_Time) ELSE SUM(COALESCE(Night, 0)) END AS Night
				, CASE WHEN SUM(COALESCE(WE, 0)) > 0 THEN SUM(COALESCE(WE, 0)) - SUM(SHIFT_Break_Time) ELSE 0 END	 	AS WE
				, Productive_Time
				, Paid_Time
		FROM
		(
			SELECT	Res_no
					, Resource_Group
					, Purpose
					, DTE
					, Start_Actual
					, Stop_Actual
					, Duration_Total
					, Break_Time
					, CASE WHEN Purpose > 0 AND Break_Time > 0 THEN Break_Time ELSE 0 END AS SHIFT_Break_Time
					, CASE	WHEN Purpose > 0 AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual > '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, '1900-01-01 07:00:00.000')
							WHEN Purpose > 0 AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual <= '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
							WHEN Purpose > 0 AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual >= '1900-01-01 19:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
							WHEN Purpose > 0 AND (DATEPART(WEEKDAY, DTE) NOT IN (1, 7) OR CHARINDEX('CONTRACTOR', Resource_Group) = 0) AND Start_Actual <= '1900-01-01 19:00:00.000' AND (Stop_Actual > '1900-01-01 19:00:00.000' OR Stop_Actual = '1900-01-01 00:00:00.000') THEN MIS_Reports.dbo.uf_NAV_TimeDuration('1900-01-01 19:00:00.000', Stop_Actual)
							END AS Night
					, CASE WHEN Purpose > 0 AND DATEPART(WEEKDAY, DTE) IN (1, 7) AND CHARINDEX('CONTRACTOR', Resource_Group) > 0  THEN Duration_Total END AS WE
					, Productive_Time
					, Paid_Time
			FROM
			(
				SELECT	RSE.Res_no
						, R.[Resource Group No_] AS Resource_Group
						, CASE WHEN RSE.Purpose = 'SHIFT' THEN 1 ELSE 0 END AS Purpose
						, RSE.Date			AS DTE
						, RSE.start_actual	AS Start_Actual
						, RSE.stop_actual	AS Stop_Actual
						, RSE.duration_actual	AS Duration_Total
						, RSE.break_time	AS Break_Time
						, OS.productive_time	AS Productive_Time
						, OS.paid_time		AS Paid_Time
				FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																			AND OS.type = 'RESSCHED_TYPE'
				WHERE RSE.Type = 1
					AND (RSE.Res_no = @CONST_Res OR RSE.Res_no = 'HOLIDAY')
					AND RSE.Date BETWEEN @CONST_start AND @CONST_end
					AND COALESCE(RSE.duration_actual, 0) > 0
			) R
		) X
		GROUP BY X.Res_no
				, X.Resource_Group
				, X.DTE					
				, X.Productive_Time
				, X.Paid_Time
		ORDER BY X.DTE

	    OPEN Cursor_RSE
	    FETCH NEXT
		FROM Cursor_RSE
		INTO @REC_rse, @REC_group, @REC_date, @REC_purpose, @REC_duration, @REC_night, @REC_we, @REC_prod, @REC_paid
		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS <> -1)
		BEGIN
		--select @REC_rse as rse_no, @REC_group as [group], @REC_purpose as [shift], @REC_date as dte, @REC_duration as duration, @REC_night as nt, @REC_we as we, @REC_prod as prod, @REC_paid as paid
			-- If hours are paid (ignore unpaid hours) AND if hours are productive (work hours)
			IF @REC_paid <> 0 AND @REC_prod <> 0
			BEGIN
				-- Keep track of SHIFT hours this week to be used later in administering AT
				IF (@REC_purpose > 0)
				BEGIN
					SET @VAR_SHIFT_WEEK = @VAR_SHIFT_WEEK + @REC_duration
					SET @VAR_NIGHT_WEEK = @VAR_NIGHT_WEEK + @REC_night
					SET @VAR_WE_WEEK = @VAR_WE_WEEK + @REC_we
				END	
		
				------------------------------------------------------------------------------------------------------------------------------------------
					-- Daily tabulation of hours
					-- Non Californians get OT when week hours worked are > 40 (no DT)
				------------------------------------------------------------------------------------------------------------------------------------------
				IF @VAR_resstate NOT IN ('CA', 'CO')
				BEGIN
					SET @VAR_ST_WEEK = @VAR_ST_WEEK + @REC_duration
					SET @VAR_ST_DAY = 0.00

					--SELECT @REC_date AS DT, @VAR_ST_WEEK AS ST_WK, @VAR_OT_WEEK AS OT_WK, @VAR_DT_WEEK AS DT_WK, @VAR_ST_DAY	AS ST_DAY, @VAR_OT_DAY AS OT_DAY, @VAR_DT_DAY AS DT_DAY, @VAR_DAYS - 1 AS DY
				END
	
				------------------------------------------------------------------------------------------------------------------------------------------
				-- Colorado get OT when working day hours worked > 12
				-- Otherwise OT when week hours worked are > 40 (no DT)
				------------------------------------------------------------------------------------------------------------------------------------------
				IF @VAR_resstate = 'CO'
				BEGIN
					-- Calculate OT if there is more than 12 hours in the work day
					IF @REC_duration > 12.0
					BEGIN
						SET @VAR_OT_DAY = @VAR_OT_DAY + (@REC_duration - 12.0)
						SET @VAR_ST_DAY = 12.0
					END
					ELSE
					
					-- Regular work day calculation
					BEGIN
						SET @VAR_ST_DAY = @VAR_ST_DAY + @REC_duration
					END

					SET @VAR_ST_WEEK	= @VAR_ST_WEEK + @VAR_ST_DAY
					SET @VAR_OT_WEEK	= @VAR_OT_WEEK + @VAR_OT_DAY

					--SELECT @REC_date AS DT, @REC_duration AS Duration, @VAR_ST_WEEK AS ST_WK, @VAR_OT_WEEK AS OT_WK, @VAR_DT_WEEK AS DT_WK, @VAR_ST_DAY	AS ST_DAY, @VAR_OT_DAY AS OT_DAY, @VAR_DT_DAY AS DT_DAY, @VAR_DAYS - 1 AS DY

					SET @VAR_ST_DAY		= 0.00
					SET @VAR_OT_DAY		= 0.00
				END

				------------------------------------------------------------------------------------------------------------------------------------------
				-- Californians get OT when week hours worked are > 40 or day hours worked > 8
				-- Californians get DT when day hours worked are > 12
				-- Process a 40+ hours week first
				------------------------------------------------------------------------------------------------------------------------------------------
				IF @VAR_resstate = 'CA'
				BEGIN

					SET @VAR_ST_DAY = @REC_duration
					
					--  If OHS is working a 7th day in the week, time worked that date is considered DT
					IF @VAR_DAYS = 7
					BEGIN
						SET @VAR_DT_DAY = @VAR_DT_DAY + @VAR_ST_DAY
						SET @VAR_ST_DAY = 0.0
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


				SELECT @REC_date AS DT, @VAR_ST_WEEK AS ST_WK, @VAR_OT_WEEK AS OT_WK, @VAR_DT_WEEK AS DT_WK, @VAR_ST_DAY	AS ST_DAY, @VAR_OT_DAY AS OT_DAY, @VAR_DT_DAY AS DT_DAY, @VAR_DAYS - 1 AS DY

				END
			END
				-- fetch next record
				FETCH NEXT
				FROM Cursor_RSE
				INTO @REC_rse, @REC_group, @REC_date, @REC_purpose, @REC_duration, @REC_night, @REC_we, @REC_prod, @REC_paid
		END
		-- Release cursor
		CLOSE Cursor_RSE
		DEALLOCATE Cursor_RSE

		IF @VAR_SHIFT_WEEK > 0
		BEGIN
			SET @VAR_AT_WEEK = CASE WHEN @VAR_resgroup = 'OHS_TEMP' THEN .50 
									WHEN @VAR_resgroup LIKE '%CONTRACTOR%' THEN 0.00 ELSE 2.00 END
		END

		-- Add the ADMIN time to the Week's ST
		SET @VAR_ST_WEEK = @VAR_ST_WEEK + @VAR_AT_WEEK
		
		-- Look to see if ST > 40 after adding AT.  If so, ST > 40 will go to OT
		IF @VAR_ST_WEEK > 40 AND @VAR_resgroup NOT LIKE '%CONTRACTOR%'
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

	IF (@CONST_return = 'NT')
		SET @VAR_result = @VAR_NIGHT_WEEK

	IF (@CONST_return = 'WE')
		SET @VAR_result = @VAR_WE_WEEK

	select @VAR_result

--===========================================================================================================================================
select	@VAR_ST_WEEK AS RAW_ST
		, @VAR_ST_WEEK AS ST
		, @VAR_OT_WEEK AS OT
		, @VAR_DT_WEEK AS DT
		, @VAR_AT_WEEK AS AT
		, @VAR_NIGHT_WEEK AS NT
		, @VAR_WE_WEEK AS WE

select	  Nav_Reports.dbo.NAV_OHS_RuleHours_V2('ST', @CONST_Res, @CONST_start, @CONST_end) AS ST_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('OT', @CONST_Res, @CONST_start, @CONST_end) AS OT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('DT', @CONST_Res, @CONST_start, @CONST_end) AS DT_OLD
		, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('AT', @CONST_Res, @CONST_start, @CONST_end) AS AT_OLD


--select @VAR_resstate