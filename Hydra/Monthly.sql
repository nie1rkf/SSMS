IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
		WHERE O.xtype IN ('U')  
			AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No	VARCHAR(20)
)

	DECLARE @PARM_START			DATETIME
	DECLARE @PARM_STOP			DATETIME
	DECLARE @PARM_SOM			DATETIME
	DECLARE @PARM_EOM			DATETIME
	DECLARE @PARM_PREV_SOM		DATETIME
	DECLARE @PARM_PREV_EOM		DATETIME

	-- Get Previous Month and Current Month start and end date
	--=================================================================================
	SET @PARM_START		= DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_STOP		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_SOM		= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP), 0)
	SET @PARM_EOM		= CONVERT(DATETIME, EOMONTH(@PARM_STOP, 0))
	SET @PARM_PREV_SOM	= DATEADD(MONTH, DATEDIFF(MONTH, 0, @PARM_STOP) - 1, 0)
	SET @PARM_PREV_EOM	= CONVERT(DATETIME, EOMONTH(@PARM_STOP, -1))

INSERT INTO #TBL_TEMP
	SELECT WOH.No_ AS WO_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order line] wol on wol.[Work Order No_] = WOH.No_
												AND WOL.Type = 'CHARGE'
												AND WOL.No_ = 'NOTE'
												AND CHARINDEX('Batch', WOL.Description) > 0
	WHERE WOH.[Service Start Date] = @PARM_SOM
		AND WOH.[Service End Date] = @PARM_EOM
		AND WOH.service_type = 'DATASVCS'

--SELECT * FROM #TBL_TEMP

SELECT	B.WO_No
		, COUNT(*) CT
FROM DataPipe_PROD.dbo.BATCH B
	INNER JOIN #TBL_TEMP T ON T.WO_No = B.WO_No
	LEFT OUTER JOIN DataPipe_PROD.dbo.HEARING H ON H.BATCH_ID = B.BATCH_ID
GROUP BY B.WO_No

select woh.[Account Administrator]
		, wol.*
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order line] wol on wol.[Work Order No_] = WOH.No_
												--AND WOL.Type = 'CHARGE'
												--AND WOL.No_ = 'NOTE'
												--AND CHARINDEX('Batch', WOL.Description) > 0
where [Work Order No_] in (select wo_no collate Latin1_General_100_CI_AS from #TBL_TEMP)
order by woh.No_