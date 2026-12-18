
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_SORT	INT

SET @PARM_START	= '1/1/2018'
SET @PARM_STOP	= '12/31/2018'
SET @PARM_SORT =  	4			--1.Client_Code;, 2.Date; 3.City; 4.Division

SELECT	C.[Company No_]				AS Company_No
		, C.[Company Name]			AS Company_Name
		, DIV.No_					AS Division_No
		, REPLACE(REPLACE(DIV.Name, 'BNSF ', ''), ' DIVISION', '')	AS Division_Name
		, C.No_						AS Customer_No
		, C.Name					AS Customer_Name
		, C.set_code				AS SetCode
		, CASE WHEN WOH.[Service Address 2]	NOT IN ('Intermodal', 'Yard') THEN 'Terminal' ELSE WOH.[Service Address 2] END AS Terminal_Modal
		, WOH.[Service City]		AS City
		, WOH.[Service State]		AS ST
		, C.Client_Code				AS Client_Code
		, WOH.No_					AS WO_No
		, RSE.DTE					AS DTE
		, DATEADD(minute, DATEPART(minute, RSE.Start_Time), DATEADD(hour, DATEPART(hour, RSE.Start_Time), 0))	AS Clean_Start_Time
		, DATEADD(minute, DATEPART(minute, RSE.Stop_Time), DATEADD(hour, DATEPART(hour, RSE.Stop_Time), 0))		AS Clean_Stop_Time
		, CONVERT(VARCHAR(5), RSE.Start_Time, 24) AS Start_Time
		, CONVERT(VARCHAR(5), RSE.Stop_Time, 24) AS Stop_Time
		, CONVERT(VARCHAR(5), RSE.Start_Time, 24) + '-' + CONVERT(VARCHAR(5), RSE.Stop_Time, 24) AS Time_Schedule
		, RSE.Duration				AS Duration
		, RSE.Unit					AS Unit
		, RSE.MIN_DTE				AS MIN_DTE
		, RSE.CT_Days				AS CT_Days
FROM dbo.Examinetics$Contact C
	LEFT OUTER JOIN dbo.Examinetics$Contact DIV ON DIV.No_ = C.[Facility No_]
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = C.No_
	INNER JOIN
		(
			SELECT	A.WO_No
					, A.DTE
					, A.Start_Time
					, A.Stop_Time
					, A.Duration
					, B.Unit
					, C.MIN_DTE
					, C.CT_Days
			FROM
			(
				SELECT	DISTINCT [Work Order No_]	AS WO_No
						, Date						AS DTE
						, [Start Time]				AS Start_Time
						, [Stop Time]				AS Stop_Time
						, Duration					AS Duration
				FROM dbo.[Examinetics$Resource Schedule Entry] 
				WHERE Type = 1
					AND Purpose = 'SHIFT'
			) A
				INNER JOIN
					(
						SELECT	DISTINCT [Work Order No_]	AS WO_No
								, Date						AS DTE
								, Description				AS Unit
						FROM dbo.[Examinetics$Resource Schedule Entry] 
						WHERE Type = 2
					) B ON B.WO_No = A.WO_No
						AND B.DTE = A.DTE

				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_]		AS WO_No
								, MIN(Date)				AS MIN_DTE
								, COUNT(DISTINCT Date)	AS CT_Days
						FROM dbo.[Examinetics$Resource Schedule Entry] 
						WHERE Type = 1
							AND Purpose = 'SHIFT'
						GROUP BY [Work Order No_]
					) C ON C.WO_No = A.WO_No
						AND C.MIN_DTE = A.DTE
		) RSE ON RSE.WO_No = WOH.No_

WHERE C.[Company No_] = '102457'
	AND C.Inactive = 0
	AND C.Type = 2
	AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
	--AND WOH.No_ = '331117'
ORDER BY CASE @PARM_SORT
			WHEN 1 THEN C.Client_Code
			WHEN 2 THEN CONVERT(VARCHAR(10), RSE.DTE, 101)
			WHEN 3 THEN WOH.[Service City]
			WHEN 4 THEN REPLACE(REPLACE(DIV.Name, 'BNSF ', ''), ' DIVISION', '') END
		, RSE.DTE