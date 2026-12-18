DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_STATUS	INT

SET  @PARM_START	= '1/1/2024'	
SET  @PARM_STOP		= '3/31/2024'
SET  @PARM_STATUS	= NULL

SELECT	RM.REGION_NO
		, RM.NAME AS REG_NAME
		, WOH.[No_] AS WO_No
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, WOH.[Customer Name]
		, WOH.[Primary Unit No_] AS Primary_Unit
		, WOH.[Status]
		, WOH.[Service City]
		, WOH.[Service State]
		, WOL.[No_] AS Series
		, CONVERT(DEC(9,0), WOL.[No_ Scheduled]) AS Num_Scheduled
		, CASE WOH.[Status]
			WHEN 'OPEN' THEN 'Open'
			WHEN 'CLOSED' THEN 'Closed'
			ELSE 'Booked' END AS FINAL_STATUS
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.[No_]
	INNER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.REGION_NO = WOH.REGION_NO
WHERE [Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
	AND ((@PARM_STATUS IS NULL AND Status NOT IN ('LOST', 'CANCELLED')) -- All
		OR (@PARM_STATUS = 0 AND Status IN ('OPEN'))	-- Opened
		OR (@PARM_STATUS = 1 AND Status IN ('BOOKED')))	-- Booked
	AND Cancelled = 0
	AND Lost = 0
	AND (WOL.[No_] Like '%8M%' OR WOL.[No_] Like '%8Salux%')