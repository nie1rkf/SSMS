
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_UNIT		VARCHAR(20)

SET @PARM_START	= '8/21/2022'
SET @PARM_STOP	= '8/27/2022'
SET @PARM_UNIT	= 'NUT'
SET @PARM_UNIT	= 'UN10004'


SELECT DISTINCT X.Dte
		, X.WO_No
		, X.Unit_No
		, X.Comp_No
		, X.Comp_Name
		, X.Cust_No
		, X.Cust_Name
		, X.SetCode
		, X.Cust_Addr
		, X.Cust_City
		, X.Cust_ST
		, X.Cust_Zip
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, X.Start_Actual), DATEADD(HOUR, DATEPART(HOUR, X.Start_Actual), 0)), 108)) AS Actual_Start
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, X.Stop_Actual), DATEADD(HOUR, DATEPART(HOUR, X.Stop_Actual), 0)), 108)) AS Actual_Stop
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, X.Break_Time), DATEADD(HOUR, DATEPART(HOUR, X.Break_Time), 0)), 108)) AS Break_Time
		, X.Break_Notes
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, Screening_Start), DATEADD(HOUR, DATEPART(HOUR, Screening_Start), 0)), 108)) AS Screening_Start
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, Screening_Stop), DATEADD(HOUR, DATEPART(HOUR, Screening_Stop), 0)), 108)) AS Screening_Stop
		, X.Mileage
		, X.Purpose  AS Task
		, X.OHSs
		, X.Panels + CASE WHEN X.Tests COLLATE Latin1_General_100_CI_AS = '' THEN '' ELSE '; ' + X.Tests COLLATE Latin1_General_100_CI_AS END AS Panels
FROM
(
	SELECT DISTINCT CASE WHEN WOH.NUT_Program = 0 THEN RSE.No_ ELSE 'NUT' END AS Unit_No
					, RSE.[Work Order No_]					AS WO_No
					, C.[Company No_]						AS Comp_No
					, C.[Company Name]						AS Comp_Name
					, WOH.[Customer No_]					AS Cust_No
					, WOH.[Customer Name]					AS Cust_Name
					, CUS.set_code							AS SetCode
					, WOH.[Service Address]					AS Cust_Addr
					, WOH.[Service City]					AS Cust_City
					, WOH.[Service State]					AS Cust_ST
					, WOH.[Service Post Code]				AS Cust_Zip
					, RSE.Date								AS Dte
					, COALESCE(NULLIF(RSE.start_actual, '1/1/1753'), '00:00')	AS Start_Actual
					, COALESCE(NULLIF(RSE.stop_actual, '1/1/1753'), '00:00')	AS Stop_Actual
					, COALESCE(NULLIF(RSE.break_time, '1/1/1753'), '00:00')	AS Break_Time
					, RSE.break_notes						AS Break_Notes
					, COALESCE(NULLIF(RSE.[Screening_Start], '1/1/1753'), '00:00')	AS Screening_Start
					, COALESCE(NULLIF(RSE.[Screening_Stop], '1/1/1753'), '00:00')	AS Screening_Stop
					, RSE.Mileage
					, RSE.Purpose							AS Purpose
					, Nav_Reports.dbo.NAV_WO_OHS(RSE.[Work Order No_], RSE.[Shift Code], 1) AS OHSs
					, LTRIM(RTRIM(Nav_Reports.dbo.NAV_WO_Panels(WOH.No_))) AS Panels
					, LTRIM(RTRIM(Nav_Reports.dbo.NAV_WO_Tests(WOH.No_))) AS Tests
    FROM dbo.[Examinetics$Resource Schedule Entry] RSE 
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
		INNER JOIN dbo.Examinetics$Contact C 
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
				ON C.No_ = WOH.[Customer No_]
    WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED') 
		AND CASE WHEN WOH.NUT_Program = 0 THEN RSE.No_ ELSE 'NUT' END <> ''
		AND ((WOH.NUT_Program = 0 AND RSE.Type = 2 AND RSE.No_ IN (@PARM_UNIT))
			OR (WOH.NUT_Program = 1 AND RSE.Type = 1 AND 'NUT' IN (@PARM_UNIT)))
		AND WOH.No_ <> 'NON-WO TIME'
) X
ORDER BY Unit_No
		, X.Dte
		, CONVERT(VARCHAR(5), CONVERT(TIME, DATEADD(MINUTE, DATEPART(MINUTE, X.Start_Actual), DATEADD(HOUR, DATEPART(HOUR, X.Start_Actual), 0)), 108))

