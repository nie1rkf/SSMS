DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_STATE		VARCHAR(5)
DECLARE @PARM_DegToRad	FLOAT

SET @PARM_START		= '4/5/2020'
SET @PARM_STOP		= '4/11/2020'
SET @PARM_STATE		= 'KS'
SET @PARM_DegToRad	= 57.29577951

SELECT	Customer_No
		, Customer_Name
		, Customer_State
		, Zip_Code
		, WO_LATITUDE
		, WO_LONGITUDE
		, Service_Start_Date
		, WO_No
		, DTE
		, DteName
		, OHS_ID
		, OHS_NAME
		, OHS_ZipCode
		, RZ_LATITUDE
		, RZ_LONGITUDE
		, Date_Sort
		, Start_Actual
		, Stop_Actual
		, OHS_Time_Display
		, LAT_LONG
		, CEILING(3959 * ATAN(SQRT(1 - SQUARE(LAT_LONG)) / LAT_LONG)) AS Miles
FROM
(
	SELECT	WOH.[Customer No_]			AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service State]		AS Customer_State
			, LEFT(WOH.[Service Post Code], 5)	AS Zip_Code
			, CONVERT(FLOAT, WOZ.LATITUDE)	AS WO_LATITUDE
			, CONVERT(FLOAT, WOZ.LONGITUDE)	AS WO_LONGITUDE
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.No_					AS WO_No
			, OHS.DTE
			--, COALESCE(OHS.DteName, 'Sun')	AS DteName
			, COALESCE(OHS.DteName, 'Sun') AS DteName
			, OHS.OHS_ID
			, OHS.OHS_NAME
			, OHS.OHS_ZipCode
			, OHS.RZ_LATITUDE
			, OHS.RZ_LONGITUDE
			, OHS.Date_Sort
			, OHS.Start_Actual	AS Start_Actual
			, OHS.Stop_Actual	AS Stop_Actual
			, COALESCE(CONVERT(VARCHAR(5), OHS.Start_Actual, 8) + '-' + CONVERT(VARCHAR(5), OHS.Stop_Actual	, 8) ,'N/A') AS OHS_Time_Display
			-- SIN(@lat1 / @DegToRad) * SIN(@lat2 / @DegToRad) + COS(@lat1 / @DegToRad ) * COS( @lat2 / @DegToRad ) * COS(ABS(@long2 - @long1 )/@DegToRad)
			, SIN(OHS.RZ_LATITUDE / @PARM_DegToRad) * SIN(CONVERT(FLOAT, WOZ.LATITUDE) / @PARM_DegToRad) + COS(OHS.RZ_LATITUDE / @PARM_DegToRad ) * COS(CONVERT(FLOAT, WOZ.LATITUDE) / @PARM_DegToRad ) * COS(ABS(CONVERT(FLOAT, WOZ.LONGITUDE)- RZ_LONGITUDE )/@PARM_DegToRad) AS LAT_LONG
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode WOZ ON LEFT(WOZ.ZIP_CODE, 5) = LEFT(WOH.[Service Post Code], 5)
		INNER JOIN 
			(
				SELECT DISTINCT [Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
				WHERE Type = 'CHARGE'
					AND No_ LIKE '%COVID%'
			) WOL ON WOL.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	RSE.[Work Order No_] AS WO_No
						, RSE.No_ AS OHS_ID
						, R.Name AS OHS_NAME
						, LEFT(R.[Post Code], 5) AS OHS_ZipCode
						, CONVERT(FLOAT, RZ.LATITUDE)	AS RZ_LATITUDE
						, CONVERT(FLOAT, RZ.LONGITUDE)	AS RZ_LONGITUDE
						, DATEPART(WEEKDAY, RSE.Date) AS Date_Sort
						, RSE.Date AS DTE
						, LEFT(DATENAME(WEEKDAY, RSE.Date), 3) AS DteName
						, NAV_Reports.dbo.NAV_CleanTime(RSE.start_actual)	AS Start_Actual
						, NAV_Reports.dbo.NAV_CleanTime(RSE.stop_actual) 	AS Stop_Actual
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R 
							LEFT OUTER JOIN EXM_NAVISION.dbo.EXM_ZipCode RZ ON LEFT(RZ.ZIP_CODE, 5) = LEFT(R.[Post Code], 5)
						ON R.No_ = RSE.No_
				WHERE RSE.Type = 1
					AND RSE.Purpose = 'SHIFT'
					AND RSE.No_ <> ''
			) OHS ON OHS.WO_No = WOH.No_
	WHERE YEAR([Service Start Date]) = 2020
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND S.Service_Start_Date BETWEEN @PARM_START AND @PARM_STOP
		AND (WOH.[Service State] = @PARM_STATE OR @PARM_STATE = 'ALL')
--		and woh.[Customer No_] = '281160'
) X
ORDER BY Customer_Name
		, DTE
		, OHS_NAME
		, Date_Sort


