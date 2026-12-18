	DECLARE @PARM_START			DATETIME
	DECLARE @PARM_STOP			DATETIME
	DECLARE @PARM_SOM			DATETIME
	DECLARE @PARM_EOM			DATETIME
	DECLARE @PARM_PREV_SOM		DATETIME
	DECLARE @PARM_PREV_EOM		DATETIME

	SET @PARM_START		= DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_STOP		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))

	--=================================================================================
	-- Get Previous Month and Current Month start and end date
	--=================================================================================
	SET @PARM_SOM		= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP), 0)
	SET @PARM_EOM		= CONVERT(DATETIME, EOMONTH(@PARM_STOP, 0))
	SET @PARM_PREV_SOM	= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP) - 1, 0)
	SET @PARM_PREV_EOM	= CONVERT(DATETIME, EOMONTH(@PARM_STOP, -1))

SELECT	WOH.No_ AS WO_No
		, B.BATCH_ID
		, WOH.[Service Start Date] AS Service_Start_Date
		, WOH.[Service End Date] AS Service_End_Date
		, WOL.Type AS WOL_Type
		, WOL.No_ AS WOL_No
		, WOL.Description
		, E.*

FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'PANEL'
															AND WOL.No_ = '00200'
	INNER JOIN dbo.BATCH B 
			INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
										AND E.EntityTypeID = 2 -- HEARING
		ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Service Start Date] = @PARM_SOM
	AND WOH.[Service End Date] = @PARM_EOM
	AND WOH.service_type = 'DATASVCS'
