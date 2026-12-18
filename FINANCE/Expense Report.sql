DECLARE @PARM_WEEKOF		VARCHAR(31)
SET @PARM_WEEKOF = '7/26/2020'
SET @PARM_WEEKOF = '8/2/2020'
SET @PARM_WEEKOF = '8/9/2020'
SET @PARM_WEEKOF = '8/16/2020'
SET @PARM_WEEKOF = '8/23/2020'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = @PARM_WEEKOF
SET @PARM_STOP	= DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_WEEKOF), @PARM_WEEKOF)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	RSE_No			VARCHAR(20)
	, RSE_Name		VARCHAR(30)
	, RSE_City		VARCHAR(30)
	, RSE_State		VARCHAR(30)
	, WO_No			VARCHAR(20)
	, Service_City	VARCHAR(30)
	, Service_State	VARCHAR(10)
	, DTE			DATETIME
	, DTE_Day		VARCHAR(5)
	, Mileage		INT
	, Comments		VARCHAR(800)
)

INSERT INTO #TBL_TEMP
	SELECT	RSE_No			
			, RSE_Name
			, RSE_City
			, RSE_State
			, WO_No
			, Service_City
			, Service_State
			, DTE
			, LEFT(DATENAME(WEEKDAY, DTE), 3) AS DTE_Day
			, Mileage			
			, Comments		
	FROM
	(
		SELECT DISTINCT RSE.No_		AS RSE_No
				, RSE.Description	AS RSE_Name
				, R.City			AS RSE_City
				, R.County			AS RSE_State
				, RSE.[Work Order No_] AS WO_No
				, WOH.[Service City]	AS Service_City
				, WOH.[Service State]	AS Service_State
				, RSE.[Date]		AS DTE
				, RSE.mileage		AS Mileage
				, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(RSE.break_notes, 'BREAK/', ''), 'BREAK AND', ''), 'BREAK ', ''), ' & SETUP', ''), 'TO STIE', '')	AS Comments
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Resource R ON R.No_ = RSE.No_
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
			AND RSE.Purpose = 'DRIVE'
			AND CHARINDEX('SITE', RSE.break_notes) = 0
			AND CHARINDEX('HOME', RSE.break_notes) = 0
			AND CHARINDEX('FROM HOTEL', RSE.break_notes) = 0
			AND RSE.Type = 1
			AND RSE.No_ <> ''
	) x
	WHERE Comments <> ''

SELECT	DISTINCT RSE_No		
		, RSE_Name
		, RSE_City
		, RSE_State
		, WO_No
		, Service_City
		, Service_State		
		, DTE
		, DTE_Day
		, Mileage		
		, STUFF((SELECT DISTINCT ';' + Comments
					FROM #TBL_TEMP 
					WHERE RSE_No = T.RSE_No
						AND DTE = T.DTE
					FOR XML PATH('')),1,1,''
				) AS Comments

FROM #TBL_TEMP T
WHERE RSE_No = '100428' 
ORDER BY RSE_Name, DTE

