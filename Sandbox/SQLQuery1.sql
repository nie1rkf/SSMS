
DECLARE	@CONST_return	VARCHAR(20)	-- type of result to return ('ST', 'OT', 'DT')
DECLARE	@CONST_Res		VARCHAR(20)	-- resource number
DECLARE	@CONST_start	DATETIME	-- start date (should be a Sunday)
DECLARE	@CONST_end		DATETIME	-- end date (should be a Saturday)

set @CONST_return	= 'ST'
set @CONST_Res		= '101849'	-- non-CA
set @CONST_Res		= '101830'	-- Hourly
set @CONST_start	= '3/15/2020'
set @CONST_end		= '3/21/2020'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_RSE'))
DROP TABLE #TBL_RSE;

CREATE TABLE #TBL_RSE
(
	Res_No				VARCHAR(25)
	, DTE				DATETIME
	, Purpose			VARCHAR(20)
	, Duration_Total	DEC(10,2)
	, Night				DEC(10,2)
	, WE				DEC(10,2)
	, Productive_Time	INT
)

	--SELECT	Res_No
	--		, DTE					
	--		, Purpose
	--		, SUM(Duration_Total) - SUM(Break_Time) AS Duration_Total
	--		, CASE WHEN SUM(Duration_Total) - SUM(COALESCE(Night, 0)) < SUM(COALESCE(Night, 0)) THEN SUM(COALESCE(Night, 0)) - SUM(Break_Time) ELSE SUM(COALESCE(Night, 0)) END AS Night
	--		, CASE WHEN SUM(COALESCE(WE, 0)) > 0 THEN SUM(COALESCE(WE, 0)) - SUM(Break_Time) ELSE 0 END	 	AS WE
	--FROM
	--(
		SELECT	Res_No
				, DTE
				, Start_Actual
				, Stop_Actual
				, Purpose
				, Duration_Total
				, Break_Time
				, CASE	WHEN Purpose = 'SHIFT' AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual > '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, '1900-01-01 07:00:00.000')
						WHEN Purpose = 'SHIFT' AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual <= '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
						WHEN Purpose = 'SHIFT' AND Start_Actual >= '1900-01-01 19:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
						WHEN Purpose = 'SHIFT' AND Start_Actual <= '1900-01-01 19:00:00.000' AND (Stop_Actual > '1900-01-01 19:00:00.000' OR Stop_Actual = '1900-01-01 00:00:00.000') THEN MIS_Reports.dbo.uf_NAV_TimeDuration('1900-01-01 19:00:00.000', Stop_Actual)
						END AS Night
				, CASE WHEN Purpose = 'SHIFT' AND DATEPART(WEEKDAY, DTE) IN (1, 7) THEN Duration_Total END AS WE
		FROM
		(
			SELECT	RSE.Res_no			AS Res_No
					, RSE.Date			AS DTE
					, RSE.start_actual	AS Start_Actual
					, RSE.stop_actual	AS Stop_Actual
					, RSE.Purpose		AS Purpose
					, RSE.duration_actual	AS Duration_Total
					, RSE.break_time	AS Break_Time
			FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE
			WHERE RSE.Type = 1
				AND (RSE.Res_no = @CONST_Res OR RSE.Res_no = 'HOLIDAY')
				AND RSE.Date BETWEEN @CONST_start AND @CONST_end
				AND COALESCE(RSE.duration_actual, 0) > 0
		) R
	--) X
	--GROUP BY Res_No
	--		, DTE					
	--		, Purpose

--SELECT * FROM #TBL_RSE
--	order by DTE

--SELECT	DTE					
--		, Start_Actual		
--		, Stop_Actual		
--		, Purpose			
--		, Duration_Total	
--		, Productive_Time	
--		, Paid_Time			
--		, COALESCE(Night, 0) AS Night
--		, COALESCE(WE, 0) AS WE
--FROM
--(
--SELECT *
--		, CASE	WHEN Purpose = 1 AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual > '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, '1900-01-01 07:00:00.000')
--				WHEN Purpose = 1 AND Start_Actual BETWEEN '1900-01-01 00:00:00.000' AND '1900-01-01 07:00:00.000' AND  Stop_Actual <= '1900-01-01 07:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
--				WHEN Purpose = 1 AND Start_Actual >= '1900-01-01 19:00:00.000' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(Start_Actual, Stop_Actual)
--				WHEN Purpose = 1 AND Start_Actual <= '1900-01-01 19:00:00.000' AND (Stop_Actual > '1900-01-01 19:00:00.000' OR Stop_Actual = '1900-01-01 00:00:00.000') THEN MIS_Reports.dbo.uf_NAV_TimeDuration('1900-01-01 19:00:00.000', Stop_Actual)
--				END AS Night
--		, CASE WHEN DATEPART(WEEKDAY, DTE) IN (1, 7) THEN Duration_Total END AS WE

--FROM #TBL_TEMP T
--) X
--order by DTE, Start_Actual
----SELECT * FROM #TBL_TEMP