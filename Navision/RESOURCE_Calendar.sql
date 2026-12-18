
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_TYPE		INT
DECLARE @PARM_RES		VARCHAR(25)

SET @PARM_PERIOD	= 'PERIOD 12 2025'
SET @PARM_TYPE		= 1 -- 1-Tech; 2-Unit
SET @PARM_RES		= '102440'


DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START		= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP		= (SELECT DISTINCT AccountingPeriodStopDate	FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_PERIOD)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period_No		INT
	, CAL_Date	DATETIME
	, Res_No		VARCHAR(25)
	, Res_Name	VARCHAR(50)
	, Res_StartTime	DATETIME
	, WO_No		VARCHAR(20)
	, Unit		VARCHAR(20)
	, YearOf		INT
	, MonthOf		INT
	, WeekOf		INT
	, DayOf		INT
	, Cell_Valid	INT
	, First_CellStr	VARCHAR(800)
	, Second_CellStr	VARCHAR(800)
	, StartCell		VARCHAR(5)
	, Tech_List		VARCHAR(800)
	, Unit_List		VARCHAR(25)
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT Period_No
			, CAL_Date
			, Res_No
			, Res_Name
			, Res_StartTime
			, WO_No
			, Unit
			, YearOf
			, MonthOf
			, WeekOf
			, Dayof
			, Cell_Valid
			, First_CellStr
			, Second_CellStr
			, StartCell
			, Tech_List
			, Unit_List
	FROM
	(
		SELECT	CAL_Base.Period_No
				, CAL_Base.CAL_Date
				, RES_sched.Res_No
				, RES_sched.Res_Name
				, RES_sched.Res_StartTime
				, RES_sched.Res_EndTime
				, RES_sched.WO_No
				, RES_sched.Res_InTransit
 
				-- report GROUP fields
				, CAL_Base.YearOf
				, CAL_Base.MonthOf
				, CAL_Base.WeekOf
				, CAL_Base.DayOf

				-- IS A VALID SCHEDULE RECORD
				, CASE WHEN RES_sched.Customer_Name IS NULL THEN 0 ELSE 1 END AS Cell_Valid

				-- BASE date cell information string= WO, customer, cust#, City/ST, times
				-- version in SMALL
				, CASE WHEN LEN(RES_sched.Customer_Name) > 15 THEN LEFT(RES_sched.Customer_Name, 14) + '…' ELSE RES_sched.Customer_Name END + '('+ RES_sched.Customer_No +')' 
					+ CHAR(10) 
					+ CASE WHEN LEN(RES_sched.Service_City) > 15 THEN LEFT(RES_sched.Service_City, 14) + '…' ELSE RES_sched.Service_City END + ',' + RES_sched.Service_State AS First_CellStr
				
				, CHAR(10) + CASE WHEN RES_sched.Res_Type = 1 THEN Unit_List + ' ' ELSE '' END + 'WO:' AS Unit


				, RES_sched.Res_InTransit + ' '
					+ CASE WHEN RES_sched.Res_InTransit = 'SHIFT' THEN ''
						WHEN RES_sched.Res_InTransit = 'DRIVE' AND LEFT(RES_sched.Res_Breaks,2) = 'TO' THEN RES_sched.Res_Breaks ELSE 'TO ' + RES_sched.Res_Breaks END
					+ CASE WHEN RES_sched.Res_InTransit = 'SHIFT' THEN 
								CASE WHEN RES_Sched.Service_Type = 'SAFETY' 
								 	 THEN ' ' + CONVERT(VARCHAR(5), RES_sched.Res_StartTime, 108) + '-' +  CONVERT(VARCHAR(5), RES_sched.Res_EndTime, 108)
									 ELSE ' ' + CONVERT(VARCHAR(5), RES_sched.Res_ScreeningStart, 108) + '-' +  CONVERT(VARCHAR(5), RES_sched.Res_ScreeningStop, 108) END 
							ELSE ' ' + CONVERT(VARCHAR(5), RES_sched.Res_StartTime, 108) + '-' +  CONVERT(VARCHAR(5), RES_sched.Res_EndTime, 108) END
					+ CASE WHEN RES_sched.Res_Mileage = 0 THEN '' ELSE CHAR(10) + 'Miles: ' + CONVERT(varchar(5), RES_sched.Res_Mileage) END AS Second_CellStr
			
				-- Cell = half day, then start in AM or PM
				, CASE WHEN RES_sched.Res_StartTime IS NULL THEN ''
					WHEN DATEPART(hh, RES_sched.Res_StartTime) < 12 THEN 'AM' ELSE 'PM'
					END AS StartCell
				, Tech_List
				, Unit_List
		FROM
		(
			SELECT	AccountingPeriodYear		AS YearOf
					, AccountingPeriodMonth		AS MonthOf
					, AccountingPeriodNumber	AS Period_No
					, AccountingPeriodWeek		AS WeekOf
					, DayNumberOfWeek			AS DayOf
					, FullDate					AS CAL_Date
			FROM MIS_Reports.dbo.Tableau_DimDate
			WHERE FullDate BETWEEN @PARM_START AND @PARM_STOP
	) CAL_Base 
		LEFT OUTER JOIN
			(
				SELECT	RSE.Type					AS Res_Type
						, RSE.No_					AS Res_No
						, RSE.Description			AS Res_Name
						, RSE.Date					AS Res_SchedDate
						, RSE.[Start Time]			AS Res_StartTime
						, RSE.screening_start		AS Res_ScreeningStart
						, RSE.[Stop Time]			AS Res_EndTime
						, RSE.screening_stop		AS Res_ScreeningStop
						, RSE.[Shift Code]			AS Res_ShiftID
						, RSE.[Work Order No_]		AS WO_No
						, WOH.[Service Start Date]	AS ServiceStartDate
						, WOH.[Customer No_]		AS Customer_No
						, WOH.[Customer Name]		AS Customer_Name
						, WOH.[Service City]		AS Service_City
						, WOH.[Service State]		AS Service_State
						, WOH.service_type			AS Service_Type
						, RSE.[Purpose]				AS Res_InTransit
						, RSE.Mileage				AS Res_Mileage
						, RSE.[Break_Notes]			AS Res_Breaks
						, STUFF((	SELECT DISTINCT '|' + Description
									FROM dbo.[Examinetics$Resource Schedule Entry] 
									WHERE [Work Order No_] = WOH.No_
										AND Type = 1
										AND Purpose = 'SHIFT'
									FOR XML PATH('')),1,1,'') AS Tech_List
						, STUFF((SELECT DISTINCT '|' + No_
							FROM dbo.[Examinetics$Resource Schedule Entry] 
							WHERE [Work Order No_] = WOH.No_
								AND Type = 2
								AND Purpose = 'SHIFT'
							FOR XML PATH('')),1,1,'') AS Unit_List
				FROM  dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
				WHERE RSE.No_ = @PARM_RES
			) AS RES_Sched ON RES_Sched.Res_SchedDate = CAL_Base.CAL_Date
	) T

--select * from #TBL_FINAL

SELECT	Period_No
		, CAL_Date
		, Res_No
		, WO_No
		, Unit	
		, ROW_NUMBER() OVER (PARTITION BY CAL_Date ORDER BY MIN(Res_StartTime)) AS WO_CT
		, COUNT(WO_No) AS WO_No_CT
		, YearOf
		, MonthOf
		, WeekOf
		, Dayof
		, Cell_Valid
		, First_CellStr
		, STUFF(
				(	SELECT CHAR(10) + Second_CellStr
					FROM #TBL_FINAL 
					WHERE CAL_Date = T.CAL_Date
							and WO_No = T.WO_No
					ORDER BY Res_StartTime
					FOR XML PATH('')),1,1,''
				) AS Second_CellStr
		, CASE WHEN @PARM_TYPE = 2 THEN 'Tech(s):  ' + Tech_List ELSE '' END AS Resource_List

FROM #TBL_FINAL T
--where WO_No = '392569'
GROUP BY Period_No
		, CAL_Date
		, Res_No
		, WO_No
		, Unit
		, yearof
		, monthof
		, weekof
		, dayof
		, Cell_Valid
		, First_CellStr
		, Tech_List
ORDER BY CAL_Date