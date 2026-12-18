SELECT	X.CSC		AS [2019_CSC]
		, X.WO_no
		, X.service_type AS [2018_service_type]
		, X.service_date AS [2018_service_date]
		, X.Status AS [2018_Status]
		, WOH.[Account Administrator]	AS [2018_CSC]
		, WOH.[Service Start Date] AS [2019_Service_Start_Date]
		, WOH.service_type AS [2019_service_type]
		, S.WO_Status AS [2019_WO_Status]
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT	R.AA AS CSC
					, R.WO_No
					, R.service_type
					, R.service_date
					, R.Status
			FROM MIS_Reports.dbo.RPR_WO_DailyLog R
				INNER JOIN
					(
						SELECT	WO_No
								, MAX(Log_Entry) AS MAX_Log_Entry
						FROM MIS_Reports.dbo.RPR_WO_DailyLog R
						WHERE YEAR(Service_Date) = 2018
							AND Service_Type = 'AUDIO'
						GROUP BY WO_No
					) R1 ON R1.WO_no = R.WO_no
						AND R1.MAX_Log_Entry = R.LOG_ENTRY
		) X ON X.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		
WHERE YEAR(WOH.[Service Start Date]) = 2019
	AND WOH.service_type = 'AUDIO'
