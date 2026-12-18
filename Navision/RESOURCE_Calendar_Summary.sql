
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_SERVICE	VARCHAR(25)

SET @PARM_PERIOD	= 'PERIOD 8 2021'
SET @PARM_SERVICE	= 'AUDIO'


DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_PER_No	INT

SET @PARM_START		= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP		= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)
SET @PARM_PER_No	= (SELECT period_no FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Period_No		INT
	, CAL_Date		DATETIME
	, UNIT_No		VARCHAR(25)
	, YearOf		INT
	, MonthOf		INT
	, WeekOf		INT
	, DayOf			INT
	, Cell_Valid	INT
	, CityState		NVARCHAR(800)
	, WO_Status		VARCHAR(20)
	, WO_Status_CLR	VARCHAR(20)
)


INSERT INTO #TBL_FINAL
	SELECT	DISTINCT Period_No
			, CAL_Date
			, UNIT_No
			, yearof
			, monthof
			, weekof
			, dayof
			, Cell_Valid
			, CityState
			, WO_Status
			, WO_Status_CLR
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CAL.CAL_Date) AS Period_No
				, CAL.CAL_Date
				, CAL.UNIT_No
				-- report GROUP fields
				, YEAR(CAL.CAL_Date)			AS YearOf
				, MONTH(CAL.CAL_Date)			AS MonthOf
				, DATEPART(ww, CAL.CAL_Date)	AS WeekOf
				, DATEPART(dw, CAL.CAL_Date)	AS DayOf

				-- IS A VALID SCHEDULE RECORD
				, CASE WHEN RSE.Service_City IS NULL THEN 0 ELSE 1 END AS Cell_Valid

				-- BASE date cell information string= WO, customer, cust#, City/ST, times
				-- version in SMALL
				, CASE WHEN LEN(RSE.Service_City) > 25 THEN LEFT(RSE.Service_City, 24) + '...' ELSE RSE.Service_City END + ',' + RSE.Service_State AS CityState
				, WO_Status
				, WO_Status_CLR
		FROM
		(
			SELECT	CAL_Date
					, No_ AS UNIT_No
			FROM
			(
				SELECT	@PARM_START AS CAL_Date
				UNION ALL
				SELECT	DATEADD(DAY, date_index, @PARM_START) AS CAL_Date
				FROM NAV_reports.dbo.NAV_dateindex
				WHERE date_index BETWEEN 1 AND DATEDIFF(DAY, @PARM_START, @PARM_STOP)
			) C
				CROSS JOIN dbo.[Examinetics$Fixed Asset] 
					WHERE [Resource Type] = 2 
						AND (([Resource Group No_] = 'MMP-UNIT' AND @PARM_SERVICE = 'MMP')
						OR ([Resource Group No_] <> 'MMP-UNIT' AND @PARM_SERVICE = 'AUDIO'))
		) CAL 
			LEFT OUTER JOIN
				(
					SELECT	RSE.Type					AS Res_Type
							, RSE.No_					AS UNIT_No
							, RSE.Date					AS Res_SchedDate
							, WOH.[Service City]		AS Service_City
							, WOH.[Service State]		AS Service_State
							, S.WO_Status				AS WO_Status
							, CASE WHEN S.WO_Status IN ('REQUESTED', 'VERBAL') THEN 'Red' ELSE 'Black' END AS WO_Status_CLR
					FROM  dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
					WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				) AS RSE ON RSE.Res_SchedDate = CAL.CAL_Date
					AND RSE.UNIT_No = CAL.UNIT_No
	) T

--select * from #TBL_FINAL where WO_No = '457983'

SELECT	B.PageNo
		, A.Period_No
		, A.CAL_Date
		, A.UNIT_No
		, A.YearOf
		, A.MonthOf
		, A.WeekOf
		, A.Dayof
		, A.Cell_Valid
		, A.CityState
		, A.WO_Status
		, A.WO_Status_CLR
FROM #TBL_FINAL A
	INNER JOIN
		(
			SELECT	FLOOR(((ROWID - 1) / 10)) AS PageNo 
					, UNIT_No
			FROM
			(
				SELECT DISTINCT UNIT_No
						, Row_Number() Over (Order By UNIT_No) ROWID
				FROM #TBL_FINAL
				GROUP BY UNIT_No
			) x
		) B ON B.UNIT_No = A.UNIT_No
ORDER BY A.UNIT_No
		, A.CAL_Date
