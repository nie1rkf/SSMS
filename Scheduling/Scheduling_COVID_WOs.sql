DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_STATE		VARCHAR(5)
DECLARE @PARM_DegToRad	FLOAT

SET @PARM_START		= '3/29/2020'
SET @PARM_STOP		= '4/4/2020'
SET @PARM_STATE		= 'KS'
SET @PARM_DegToRad	= 57.29577951

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No				VARCHAR(20)
	, Customer_Name			VARCHAR(30)
	, Customer_State		VARCHAR(10)
	, Zip_Code				VARCHAR(20)
	, WO_LATITUDE			FLOAT
	, WO_LONGITUDE			FLOAT
	, Service_Start_Date	DATETIME
	, WO_No					VARCHAR(20)
	, DTE					DATETIME
	, DteName				VARCHAR(5)
	, OHS_ID				VARCHAR(20)
	, OHS_NAME				VARCHAR(100)
	, OHS_ST				VARCHAR(10)
	, OHS_ZipCode			VARCHAR(10)
	, RZ_LATITUDE			FLOAT
	, RZ_LONGITUDE			FLOAT
	, Date_Sort				INT
	, Start_Actual			DATETIME
	, Stop_Actual			DATETIME
	, OHS_Time_Display		VARCHAR(100)
	, LAT_LONG				FLOAT
	, Miles					INT
)

INSERT INTO #TBL_TEMP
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
			, OHS_ST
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
				, COALESCE(OHS.DteName, 'Sun') AS DteName
				, OHS.OHS_ID
				, OHS.OHS_NAME
				, OHS.OHS_ST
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
							, RSE.No_	AS OHS_ID
							, R.Name	AS OHS_NAME
							, R.County	AS OHS_ST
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
			--AND (WOH.[Service State] = @PARM_STATE OR @PARM_STATE = 'ALL')
			--and woh.[Customer No_] = '247956'
			--and OHS_ID = '101527'
	) X

INSERT INTO #TBL_TEMP (Customer_No, Customer_Name, OHS_ID, OHS_NAME, OHS_ST, OHS_ZipCode)
	SELECT	'999999' AS Customer_No
			, 'Unassigned Technician' AS Customer_Name
			, RSE_No
			, RSE_NAME
			, RSE_ST
			, ZipCode
	FROM
	(
		SELECT	DISTINCT COALESCE(NULLIF(E.No_ ,''), R.No_)	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
				, CASE	WHEN NULLIF(E.[First Name], '') IS NULL THEN COALESCE(E.[Last Name], R.Name)
					ELSE COALESCE(NULLIF(E.[Last Name] + ', ' + E.[First Name], ''), R.Name) + CASE WHEN E.Blocked = 1 THEN ' (Term)' ELSE '' END END AS RSE_NAME
				, COALESCE(NULLIF(E.County, ''), R.County) AS RSE_ST
				, LEFT(COALESCE(NULLIF(E.[Post Code], ''), R.[Post Code]), 5) AS ZipCode
				, R.[Resource Group No_] AS Resource_Group
				, COALESCE(NULLIF(E.[Employment Date], '17530101'), '19000101') AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
				, E.blocked AS Blocked
				, R.placeholder AS Placeholder
		FROM EXM_NAVISION.dbo.Examinetics$Employee E
			FULL OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = E.No_
		) T
	WHERE RSE_NAME <> '' 
		AND CHARINDEX('Group', RSE_NAME) = 0
		AND CHARINDEX('Nurse', RSE_NAME) = 0
		AND Blocked = 0
		AND placeholder = 0 
		AND Resource_Group NOT IN ('', 'OHS_EXTRA', 'OHS_TEMP')
		AND (Termination_Date <= @PARM_STOP
			OR NULLIF(Termination_Date, '1/1/1753') IS NULL)
		AND RSE_No NOT IN (SELECT DISTINCT OHS_ID FROM #TBL_TEMP WHERE OHS_ID IS NOT NULL)

SELECT *
FROM #TBL_TEMP
ORDER BY Customer_Name
		, DTE
		, OHS_NAME
		, Date_Sort
