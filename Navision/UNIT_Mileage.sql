declare @PARM_Unit varchar(20)
declare @PARM_StartDate	datetime
declare @PARM_EndDate datetime
set @PARM_StartDate = '1/22/2017'
set @PARM_EndDate = '1/28/2017'
set @PARM_Unit = 'ALL'

SELECT	RSE.[Work Order No_]									AS WO
		, RSE.[Purpose]											AS Purpose
		, RSE.[Shift Code]										AS ShiftCode
		, RSE.[Class]											AS Class
		, CASE WHEN RSE.[No_] = '' OR RSE.[No_] IS NULL 
		 	THEN '*** UNASSIGNED ***' ELSE	RSE.[No_] END		AS Unit
		, RSE.[Description]										AS UnitDesc
		, RSE.[Date]											AS ShiftDate
		, CONVERT(varchar(5), RSE.[Start Time], 108)			AS PlanStart
		, CONVERT(varchar(5), RSE.[Stop Time], 108)				AS PlanStop
		, CONVERT(varchar(5), RSE.[break_time], 108)			AS BreakTime
		, CASE	WHEN RSE.[Purpose] = 'DRIVE' 
				THEN RSE.[Duration] ELSE 0  END					AS Hours
		, RSE.[Duration]										AS AllHours
		, CONVERT(varchar(5), RSE.[Start_Actual], 108)			AS ActualStart
		, CONVERT(varchar(5), RSE.[Stop_Actual], 108)			AS ActualStop
		, RSE.[Mileage]											AS Mileage
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.[No_] 
WHERE RSE.[Date] BETWEEN @PARM_StartDate AND @PARM_EndDate 
	AND RSE.TYPE = 2
	AND (RSE.[No_] = @PARM_Unit OR @PARM_Unit = 'ALL')
	AND WOH.[OPEN] <> 1 
	AND WOH.LOST <> 1 
	AND WOH.CANCELLED <> 1	-- Exclude OPEN, LOST & CANCELLED WOs
	AND WOH.NUT_program <> 1
	AND (WOH.BoundRes = '' or WOH.BoundRes is NULL)							-- Exclude WOs if the BoundRes has some values... 
ORDER BY
		RSE.[No_], RSE.[Work Order No_], RSE.[Date], RSE.[Start Time]