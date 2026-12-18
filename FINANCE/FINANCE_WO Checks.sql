DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '1/1/2015'
SET @PARM_STOP	= '12/31/2015'

DECLARE @TBL_FINAL TABLE
(
	PK	INT
	, GROUP_TYPE			VARCHAR(100)
	, WO_No					VARCHAR(20)
	, AE					VARCHAR(65)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(30)
	, Service_City			VARCHAR(30)
	, Service_State			VARCHAR(10)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Service_Type			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, COL1					DEC(10,2)
	, COL2					VARCHAR(100)
)

INSERT INTO @TBL_FINAL
	--SELECT Where service type changed from prior work order
	SELECT	1 AS PK
			, 'Service Type Changed From Prior WO' AS GROUP_TYPE
			, WO_2015.WO_No
			, WO_2015.AE
			, WO_2015.Customer_No
			, WO_2015.Customer_Name
			, WO_2015.Service_City
			, WO_2015.Service_State
			, WO_2015.Service_Start_Date
			, WO_2015.Service_End_Date
			, WO_2015.Service_Type + ' / ' + WO_2014.Service_Type AS Service_Type
			, WO_2015.WO_Status
			, NULL	AS COL1
			, NULL	AS COL2
	FROM
	(
		SELECT	WOH.No_							AS WO_No
				, WOH.[Account Administrator]	AS AE
				, WOH.[Customer No_]			AS Customer_No
				, WOH.[Customer Name]			AS Customer_Name
				, WOH.[Service City]			AS Service_City
				, WOH.[Service State]			AS Service_State
				, WOH.[Service Start Date]		AS Service_Start_Date
				, WOH.[Service End Date]		AS Service_End_Date
				, WOH.service_type				AS Service_Type
				, S.WO_Status					AS WO_Status
				, WOH.[Prior Work Order No_] AS Prior_WO_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--WHERE S.Service_Date BETWEEN DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) , 0) AND DATEADD(dd, -1, DATEADD(yy, DATEDIFF(yy, -1, GETDATE()), 0))  -- 1/1/2015 to 12/31/2015
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	) WO_2015 
		INNER JOIN
			(
				SELECT	No_ AS WO_No
						, SERVICE_TYPE	
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				--WHERE S.Service_Date BETWEEN DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) - 1, 0) AND DATEADD(dd, -1, DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0))  -- 1/1/2014 to 12/31/2014
				WHERE S.Service_Date BETWEEN DATEADD(yy, -1, @PARM_START) AND DATEADD(yy, -1, @PARM_STOP)
			) WO_2014 ON WO_2014.WO_No = WO_2015.Prior_WO_No
	WHERE  WO_2015.service_type <> WO_2014.service_type


	----SELECT Work Orders that have been CANCELLED but have no succeeding WO
	UNION ALL
	SELECT	2 AS PK
			, 'WO Cancelled with no succeeding WO' AS GROUP_TYPE
			, WOH.No_						AS WO_No
			, WOH.[Account Administrator]	AS AE
			, WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]			AS Customer_Name
			, WOH.[Service City]			AS Service_City
			, WOH.[Service State]			AS Service_State
			, WOH.[Service Start Date]		AS Service_Start_Date
			, WOH.[Service End Date]		AS Service_End_Date
			, WOH.service_type				AS Service_Type
			, S.WO_Status					AS WO_Status
			, NULL							AS COL1
			, NULL							AS COL2
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN DATEADD(yy, -1, @PARM_START) AND DATEADD(yy, -1, @PARM_STOP)
		AND No_ NOT IN (SELECT [Prior Work Order No_] 
						FROM dbo.[Examinetics$Work Order Header] --('01/01/2014','12/31/2016'))
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						WHERE S.Service_Date BETWEEN DATEADD(yy, -1, @PARM_START) AND DATEADD(yy, 1, @PARM_STOP))  -- 1/1/2014 to 12/31/2016
		AND service_type IN ('AUDIO', 'MMP', 'XRAY', 'NESS')
		AND S.WO_Status = 'CANCELLED'

	--Low Revenue work orders
	UNION ALL
	SELECT	3 AS PK
			, 'Low And High Revenue Work WOs' AS GROUP_TYPE
			, WO_No
			, AE
			, Customer_No
			, Customer_Name
			, Service_City
			, Service_State
			, Service_Start_Date
			, Service_End_Date
			, Service_Type
			, WO_Status
			, RPR_revenue AS COL1
			, NULL AS COL2
	FROM
	(
		SELECT	WOH.No_							AS WO_No
				, WOH.[Account Administrator]	AS AE
				, WOH.[Customer No_]			AS Customer_No
				, WOH.[Customer Name]			AS Customer_Name
				, WOH.[Service City]			AS Service_City
				, WOH.[Service State]			AS Service_State
				, WOH.[Service Start Date]		AS Service_Start_Date
				, WOH.[Service End Date]		AS Service_End_Date
				, WOH.service_type				AS Service_Type
				, S.WO_Status					AS WO_Status
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND service_type IN ('AUDIO', 'MMP', 'XRAY', 'NESS')
			AND S.WO_Status NOT IN ('OPEN', 'CLOSED', 'LOST', 'CANCELLED')
	) T
	WHERE (RPR_revenue < 401 
		OR (RPR_revenue > 25000 AND service_type <> 'MMP'))

	--Work Order Not Rolled forward in 365 days
	UNION ALL
	SELECT	4 AS PK
			, 'WO Not Rolled Forward Within The Months To Reschedule' AS GROUP_TYPE
			, WOH.No_						AS WO_No
			, WOH.[Account Administrator]	AS AE
			, WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]			AS Customer_Name
			, WOH.[Service City]			AS Service_City
			, WOH.[Service State]			AS Service_State
			, WOH.[Service Start Date]		AS Service_Start_Date
			, WOH.[Service End Date]		AS Service_End_Date
			, WOH.service_type				AS Service_Type
			, S.WO_Status					AS WO_Status
			, WOH.[Months to Reschedule]	AS COL1
			, NULL							AS COL2
			--, (SELECT [Service Start Date]	FROM dbo.[Examinetics$Work Order Header] WHERE  [Prior Work Order No_]  = WOH.No_) AS Next_Service_Start_Date
			--, (SELECT [Service End Date]	FROM dbo.[Examinetics$Work Order Header] WHERE  [Prior Work Order No_]  = WOH.No_) AS Next_Service_End_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND No_ NOT IN (SELECT [Prior Work Order No_] 
						FROM [Examinetics$Work Order Header]
						WHERE [Service Start Date] BETWEEN WOH.[Service Start Date] AND DATEADD(m, WOH.[Months to Reschedule], WOH.[Service Start Date]))
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.Invoiced = 1
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'NESS')
		AND WOH.[do_not_copy] = 0
	
	-- Work Orders Scheduled More Than 3 Years Out
	UNION ALL
	SELECT	5 AS PK
			, 'WO Scheduled More Than 3 Years Out' AS GROUP_TYPE
			, WOH.No_						AS WO_No
			, WOH.[Account Administrator]	AS AE
			, WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]			AS Customer_Name
			, WOH.[Service City]			AS Service_City
			, WOH.[Service State]			AS Service_State
			, WOH.[Service Start Date]		AS Service_Start_Date
			, WOH.[Service End Date]		AS Service_End_Date
			, WOH.service_type				AS Service_Type
			, S.WO_Status					AS WO_Status
			, WOH.[Months to Reschedule]	AS COL1
			, NULL							AS COL1
	FROM dbo.[Examinetics$Work Order Header] woh
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE WOH.[Service Start Date] > @PARM_START -- 1/1/2015
		AND WOH.[Months to Reschedule] > 36

	-- Work Orders Lost yet have OPEN work orders later in year or following year
	UNION ALL
	SELECT	6 AS PK
			, 'WOs Lost That Have OPEN WOs Later' AS GROUP_TYPE
			, WOH.No_						AS WO_No
			, WOH.[Account Administrator]	AS AE
			, WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]			AS Customer_Name
			, WOH.[Service City]			AS Service_City
			, WOH.[Service State]			AS Service_State
			, WOH.[Service Start Date]		AS Service_Start_Date
			, WOH.[Service End Date]		AS Service_End_Date
			, WOH.service_type				AS Service_Type
			, S.WO_Status					AS WO_Status
			, NULL							AS COL1
			, NULL							AS COL1
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.Lost = 0
		AND S.WO_Status = 'OPEN'
		and WOH.[service_type] = 'AUDIO'
		AND WOH.[Customer No_] IN (	SELECT W.[Customer No_] 
									FROM [Examinetics$Work Order Header] W
										INNER JOIN dbo.uv_WO_Status S ON S.WO_No = W.No_
									WHERE S.Service_Date BETWEEN DATEADD(yy, -1, @PARM_START) AND DATEADD(yy, -1, @PARM_STOP)
									AND W.[Reason Code] <> 'VARIANCE'
									AND W.[service_type] = 'AUDIO'
									AND W.Lost = 1)

	--Half Day/Full Day reporting SQL from WO Error Check report
	UNION ALL
	SELECT	PK
			, GROUP_TYPE
			, WO_No
			, AE
			, Customer_No
			, Customer_Name
			, Service_City
			, Service_State
			, Service_Start_Date
			, Service_End_Date
			, Service_Type
			, WO_Status
			, NULL AS COL1
			, CONVERT(VARCHAR(5), CONVERT(DEC(10,1), WOL_TotalOHS)) + ' / ' + CONVERT(VARCHAR(5), CONVERT(DEC(10,1), RSE_TotalOHS)) AS COL2
	FROM
	(
		SELECT	7 AS PK
				, 'WOs With WOH vs. RSE Descrepancies' AS GROUP_TYPE
				, WOH.No_						AS WO_No
				, WOH.[Account Administrator]	AS AE
				, WOH.[Customer No_]			AS Customer_No
				, WOH.[Customer Name]			AS Customer_Name
				, WOH.[Service City]			AS Service_City
				, WOH.[Service State]			AS Service_State
				, WOH.[Service Start Date]		AS Service_Start_Date
				, WOH.[Service End Date]		AS Service_End_Date
				, WOH.service_type				AS Service_Type
				, S.WO_Status					AS WO_Status
				, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_), 0)	AS WOL_TotalOHS
				, COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalOHSShifts(WOH.No_), 0)		AS RSE_TotalOHS
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND NULLIF(WOH.checked_date, '1/1/1753') IS NULL
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')

	) T
	WHERE WOL_TotalOHS <> RSE_TotalOHS

INSERT INTO @TBL_FINAL (PK, GROUP_TYPE)
	SELECT	PK, GROUP_TYPE
	FROM
	(
		SELECT	1 AS PK, 'Service Type Changed From Prior WO' AS GROUP_TYPE
		UNION ALL
		SELECT	2 AS PK, 'WO Cancelled with no succeeding WO' AS GROUP_TYPE
		UNION ALL
		SELECT	3 AS PK, 'Low And High Revenue Work WOs' AS GROUP_TYPE
		UNION ALL
		SELECT	4 AS PK, 'WO Not Rolled Forward Within The Months To Reschedule' AS GROUP_TYPE
		UNION ALL
		SELECT	5 AS PK, 'WO Scheduled More Than 3 Years Out' AS GROUP_TYPE
		UNION ALL
		SELECT	6 AS PK, 'WOs Lost That Have OPEN WOs Later' AS GROUP_TYPE
		UNION ALL
		SELECT	7 AS PK, 'WOs With WOH vs. RSE Descrepancies' AS GROUP_TYPE
	) T
	WHERE PK NOT IN (SELECT DISTINCT PK FROM @TBL_FINAL)

SELECT * 
FROM @TBL_FINAL 
--WHERE PK = 7
ORDER BY PK, Service_Start_Date

